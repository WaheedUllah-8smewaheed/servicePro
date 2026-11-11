from decimal import Decimal
from django.test import TestCase
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APIClient

from apps.accounts.models import User, RoleChoices
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus, WorkerTier
from apps.jobs.models import Job, JobStatus
from apps.offers.models import Offer, OfferStatus
from apps.reviews.models import Review
from apps.wallet.models import Wallet, TransactionType

class ReviewsAndCompletionTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.customer = User.objects.create_user(phone="03001111111", name="Ali", role=RoleChoices.CUSTOMER)
        self.worker = User.objects.create_user(phone="03003333333", name="Tariq", role=RoleChoices.WORKER)

        self.category = Category.objects.create(name="Plumber", slug="plumber")
        self.area = Area.objects.create(city="Islamabad", name="F-7")

        self.profile = WorkerProfile.objects.create(
            user=self.worker,
            verification_status=VerificationStatus.VERIFIED,
            tier=WorkerTier.VERIFIED,
            rating_avg=Decimal('0.00'),
            rating_count=0,
            jobs_completed=0
        )
        self.wallet = Wallet.objects.create(worker=self.worker, balance=Decimal('200.00'))

        self.job = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title="Fix pipeline",
            description="Fix tap pipe leak",
            address_text="House 1, Street 2, F-7",
            status=JobStatus.ACCEPTED
        )
        self.offer = Offer.objects.create(
            job=self.job,
            worker=self.worker,
            price=Decimal('2000.00'),
            eta_text='1 hr',
            status=OfferStatus.ACCEPTED
        )
        self.job.accepted_offer = self.offer
        self.job.save()

    def test_job_start_and_complete_deducts_commission(self):
        # Customer selects Cash on Completion before worker starts
        self.client.force_authenticate(user=self.customer)
        pay_res = self.client.post(
            reverse('job-pay', kwargs={'job_id': self.job.id}),
            {'method': 'cash'},
            format='json',
        )
        self.assertEqual(pay_res.status_code, status.HTTP_201_CREATED)

        # Worker starts job
        self.client.force_authenticate(user=self.worker)
        start_res = self.client.post(reverse('job-start', kwargs={'pk': self.job.id}))
        self.assertEqual(start_res.status_code, status.HTTP_200_OK)

        self.job.refresh_from_db()
        self.assertEqual(self.job.status, JobStatus.IN_PROGRESS)

        # Customer confirms completion
        self.client.force_authenticate(user=self.customer)
        complete_res = self.client.post(reverse('job-complete', kwargs={'pk': self.job.id}))
        self.assertEqual(complete_res.status_code, status.HTTP_200_OK)

        # Worker confirms cash receipt -> deducts 3% commission
        self.client.force_authenticate(user=self.worker)
        confirm_res = self.client.post(
            reverse('job-cash-worker-confirm', kwargs={'job_id': self.job.id})
        )
        self.assertEqual(confirm_res.status_code, status.HTTP_200_OK)

        self.job.refresh_from_db()
        self.assertEqual(self.job.status, JobStatus.COMPLETED)
        self.assertIsNotNone(self.job.completed_at)

        # Check worker completed jobs count incremented
        self.profile.refresh_from_db()
        self.assertEqual(self.profile.jobs_completed, 1)

        # 3% platform fee on Rs. 2000 = Rs. 60. Wallet: 200.00 - 60.00 = 140.00
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('140.00'))

    def test_review_submission_and_rating_math(self):
        # Set job as completed
        self.job.status = JobStatus.COMPLETED
        self.job.save()

        self.client.force_authenticate(user=self.customer)
        url = reverse('job-review-create', kwargs={'job_id': self.job.id})

        # Submit 5 star review
        res = self.client.post(url, {'rating': 5, 'comment': 'Excellent work!'}, format='json')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)

        self.profile.refresh_from_db()
        self.assertEqual(self.profile.rating_avg, Decimal('5.00'))
        self.assertEqual(self.profile.rating_count, 1)

        # Cannot submit second review on same job
        res_dup = self.client.post(url, {'rating': 4, 'comment': 'Trying duplicate'}, format='json')
        self.assertEqual(res_dup.status_code, status.HTTP_400_BAD_REQUEST)

    def test_cannot_review_incomplete_job(self):
        self.job.status = JobStatus.IN_PROGRESS
        self.job.save()

        self.client.force_authenticate(user=self.customer)
        url = reverse('job-review-create', kwargs={'job_id': self.job.id})
        res = self.client.post(url, {'rating': 5, 'comment': 'Too early'}, format='json')
        self.assertEqual(res.status_code, status.HTTP_400_BAD_REQUEST)
