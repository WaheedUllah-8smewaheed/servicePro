from django.test import TestCase
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APIClient
from apps.accounts.models import User, RoleChoices
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus, WorkerTier

class WorkersCatalogTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.category = Category.objects.create(name="Plumber", name_ur="پلمبر", slug="plumber")
        self.area_isb = Area.objects.create(city="Islamabad", name="F-7")
        self.area_rwp = Area.objects.create(city="Rawalpindi", name="Saddar")

        self.worker_user = User.objects.create_user(
            phone="03003333333",
            name="Tariq Plumber",
            role=RoleChoices.WORKER
        )
        self.worker_profile = WorkerProfile.objects.create(
            user=self.worker_user,
            bio="Plumbing expert",
            cnic_number="37405-1234567-1",
            verification_status=VerificationStatus.VERIFIED,
            tier=WorkerTier.VERIFIED
        )
        self.worker_profile.categories.add(self.category)
        self.worker_profile.areas.add(self.area_isb)

    def test_categories_and_areas_list(self):
        # Categories
        cat_res = self.client.get(reverse('category-list'))
        self.assertEqual(cat_res.status_code, status.HTTP_200_OK)
        self.assertEqual(len(cat_res.data), 1)

        # Areas without filter
        area_res = self.client.get(reverse('area-list'))
        self.assertEqual(area_res.status_code, status.HTTP_200_OK)
        self.assertEqual(len(area_res.data), 2)

        # Areas filtered by city
        isb_res = self.client.get(reverse('area-list') + '?city=Islamabad')
        self.assertEqual(len(isb_res.data), 1)
        self.assertEqual(isb_res.data[0]['name'], 'F-7')

    def test_worker_profile_me_get_and_patch(self):
        self.client.force_authenticate(user=self.worker_user)
        res = self.client.get(reverse('worker-profile-me'))
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(res.data['profile']['cnic_number'], "37405-1234567-1")

        # Worker edits profile
        patch_res = self.client.patch(
            reverse('worker-profile-me'),
            {'bio': 'Updated professional plumber bio', 'experience_years': 9},
            format='json'
        )
        self.assertEqual(patch_res.status_code, status.HTTP_200_OK)
        self.worker_profile.refresh_from_db()
        self.assertEqual(self.worker_profile.experience_years, 9)

    def test_identity_document_change_requires_fresh_verification(self):
        self.client.force_authenticate(user=self.worker_user)

        patch_res = self.client.patch(
            reverse('worker-profile-me'),
            {'cnic_number': '37405-7654321-9'},
            format='json'
        )

        self.assertEqual(patch_res.status_code, status.HTTP_200_OK)
        self.worker_profile.refresh_from_db()
        self.assertEqual(
            self.worker_profile.verification_status,
            VerificationStatus.PENDING,
        )

    def test_worker_public_profile_excludes_cnic(self):
        url = reverse('worker-public-detail', kwargs={'pk': self.worker_user.id})
        res = self.client.get(url)
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        worker_data = res.data['worker']

        self.assertNotIn('cnic_number', worker_data)
        self.assertNotIn('cnic_front', worker_data)
        self.assertNotIn('cnic_back', worker_data)
        self.assertNotIn('selfie', worker_data)
        self.assertNotIn('phone', worker_data)
        self.assertEqual(worker_data['name'], "Tariq Plumber")
        self.assertTrue(worker_data['is_verified'])
