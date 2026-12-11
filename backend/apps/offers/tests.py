from decimal import Decimal
from django.test import TestCase, override_settings
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APIClient

from apps.accounts.models import User, RoleChoices
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus
from apps.jobs.models import Job, JobStatus
from apps.jobs.serializers import JobSerializer
from apps.offers.models import Offer, OfferStatus
from apps.wallet.models import Wallet, TransactionType
from apps.wallet.services import create_wallet_transaction

class OffersTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.customer = User.objects.create_user(
            phone="03001111111",
            name="Ali Customer",
            role=RoleChoices.CUSTOMER
        )
        self.category = Category.objects.create(name="Plumber", slug="plumber")
        self.area = Area.objects.create(city="Islamabad", name="F-7")

        self.job = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title="Leak in bathroom",
            description="Fix tap pipe leak",
            address_text="House 1, Street 2, F-7",
            status=JobStatus.POSTED
        )

        # Worker 1
        self.worker1 = User.objects.create_user(phone="03003333333", name="Worker One", role=RoleChoices.WORKER)
        WorkerProfile.objects.create(user=self.worker1, verification_status=VerificationStatus.VERIFIED)
        self.wallet1 = Wallet.objects.create(worker=self.worker1, balance=Decimal('50.00'))

        # Worker 2
        self.worker2 = User.objects.create_user(phone="03004444444", name="Worker Two", role=RoleChoices.WORKER)
        WorkerProfile.objects.create(user=self.worker2, verification_status=VerificationStatus.VERIFIED)
        self.wallet2 = Wallet.objects.create(worker=self.worker2, balance=Decimal('50.00'))

    def test_place_offer_succeeds_without_credits_when_disabled(self):
        # Zero wallet balance should succeed when ENFORCE_BID_CREDITS is False (default)
        self.wallet1.balance = Decimal('0.00')
        self.wallet1.save()

        self.client.force_authenticate(user=self.worker1)
        url = reverse('job-offers', kwargs={'job_id': self.job.id})

        data = {
            'price': '1500.00',
            'eta_text': '45 minutes',
            'message': 'I have all replacement tools ready.'
        }
        res = self.client.post(url, data, format='json')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)

        self.wallet1.refresh_from_db()
        self.assertEqual(self.wallet1.balance, Decimal('0.00'))

        self.job.refresh_from_db()
        self.assertEqual(self.job.status, JobStatus.OFFERS_RECEIVED)

    def test_customer_only_sees_offers_from_verified_workers(self):
        unverified_worker = User.objects.create_user(
            phone="03005555555",
            name="Unverified Worker",
            role=RoleChoices.WORKER,
        )
        WorkerProfile.objects.create(
            user=unverified_worker,
            verification_status=VerificationStatus.PENDING,
        )
        verified_offer = Offer.objects.create(
            job=self.job,
            worker=self.worker1,
            price=Decimal('1500.00'),
            eta_text='45 minutes',
        )
        Offer.objects.create(
            job=self.job,
            worker=unverified_worker,
            price=Decimal('1200.00'),
            eta_text='30 minutes',
        )

        self.client.force_authenticate(user=self.customer)
        response = self.client.get(
            reverse('job-offers', kwargs={'job_id': self.job.id}),
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['count'], 1)
        self.assertEqual(response.data['offers'][0]['id'], verified_offer.id)
        self.assertEqual(
            JobSerializer(self.job, context={'request': response.wsgi_request}).data[
                'offers_count'
            ],
            1,
        )

    @override_settings(ENFORCE_BID_CREDITS=True)
    def test_place_offer_deducts_bid_fee(self):
        self.client.force_authenticate(user=self.worker1)
        url = reverse('job-offers', kwargs={'job_id': self.job.id})

        data = {
            'price': '1500.00',
            'eta_text': '45 minutes',
            'message': 'I have all replacement tools ready.'
        }
        res = self.client.post(url, data, format='json')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)

        # Check wallet deduction (50.00 - 10.00 = 40.00)
        self.wallet1.refresh_from_db()
        self.assertEqual(self.wallet1.balance, Decimal('40.00'))

        # Check job transitioned to offers_received
        self.job.refresh_from_db()
        self.assertEqual(self.job.status, JobStatus.OFFERS_RECEIVED)

    @override_settings(ENFORCE_BID_CREDITS=True)
    def test_insufficient_balance_rejects_offer(self):
        # Set balance lower than 10 credits
        self.wallet1.balance = Decimal('5.00')
        self.wallet1.save()

        self.client.force_authenticate(user=self.worker1)
        url = reverse('job-offers', kwargs={'job_id': self.job.id})

        data = {'price': '1500.00', 'eta_text': '1 hour'}
        res = self.client.post(url, data, format='json')
        self.assertEqual(res.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('Insufficient wallet credits', str(res.data))

    def test_maximum_offers_limit(self):
        # Create 5 offers
        for i in range(5):
            w = User.objects.create_user(phone=f"0300999990{i}", role=RoleChoices.WORKER)
            WorkerProfile.objects.create(user=w, verification_status=VerificationStatus.VERIFIED)
            Wallet.objects.create(worker=w, balance=Decimal('100.00'))
            Offer.objects.create(job=self.job, worker=w, price=Decimal('1000.00'), eta_text='1 hr')

        # 6th offer must be rejected
        self.client.force_authenticate(user=self.worker1)
        url = reverse('job-offers', kwargs={'job_id': self.job.id})
        res = self.client.post(url, {'price': '1200.00', 'eta_text': '30m'}, format='json')
        self.assertEqual(res.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('maximum limit', str(res.data))

    def test_accept_offer_atomicity_and_phone_disclosure(self):
        # Worker 1 and Worker 2 submit offers
        offer1 = Offer.objects.create(job=self.job, worker=self.worker1, price=Decimal('1500.00'), eta_text='30m')
        offer2 = Offer.objects.create(job=self.job, worker=self.worker2, price=Decimal('1800.00'), eta_text='45m')

        # Customer accepts offer1
        self.client.force_authenticate(user=self.customer)
        accept_url = reverse('offer-accept', kwargs={'pk': offer1.id})
        res = self.client.post(accept_url)
        self.assertEqual(res.status_code, status.HTTP_200_OK)

        offer1.refresh_from_db()
        offer2.refresh_from_db()
        self.job.refresh_from_db()

        self.assertEqual(offer1.status, OfferStatus.ACCEPTED)
        self.assertEqual(offer2.status, OfferStatus.REJECTED)
        self.assertEqual(self.job.status, JobStatus.ACCEPTED)
        self.assertEqual(self.job.accepted_offer_id, offer1.id)

        # Verify phone number disclosure:
        # Worker 1 now sees customer phone
        self.client.force_authenticate(user=self.worker1)
        job_res = self.client.get(reverse('job-detail', kwargs={'pk': self.job.id}))
        self.assertEqual(job_res.data['job']['customer_phone'], self.customer.phone)

        # Worker 2 does NOT see customer phone
        self.client.force_authenticate(user=self.worker2)
        job_res2 = self.client.get(reverse('job-detail', kwargs={'pk': self.job.id}))
        self.assertIsNone(job_res2.data['job']['customer_phone'])

    def test_worker_withdraw_offer(self):
        offer = Offer.objects.create(job=self.job, worker=self.worker1, price=Decimal('1500.00'), eta_text='30m')
        self.client.force_authenticate(user=self.worker1)

        res = self.client.post(reverse('offer-withdraw', kwargs={'pk': offer.id}))
        self.assertEqual(res.status_code, status.HTTP_200_OK)

        offer.refresh_from_db()
        self.assertEqual(offer.status, OfferStatus.WITHDRAWN)
