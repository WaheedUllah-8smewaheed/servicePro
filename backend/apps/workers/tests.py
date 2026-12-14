from io import BytesIO
from tempfile import TemporaryDirectory
from unittest.mock import Mock

from PIL import Image
from django.test import RequestFactory
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import TestCase
from django.test import override_settings
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APIClient
from apps.accounts.models import User, RoleChoices
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus, WorkerTier
from apps.workers.admin import verify_selected_workers


def create_test_image(name):
    image_buffer = BytesIO()
    Image.new('RGB', (32, 32), color='blue').save(image_buffer, 'jpeg')
    return SimpleUploadedFile(
        name,
        image_buffer.getvalue(),
        content_type='image/jpeg',
    )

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

    def test_profile_submission_waits_for_admin_verification(self):
        self.worker_profile.cnic_number = ''
        self.worker_profile.verification_status = VerificationStatus.PENDING
        self.worker_profile.tier = WorkerTier.NEW
        self.worker_profile.save()
        self.client.force_authenticate(user=self.worker_user)

        with TemporaryDirectory() as media_root, override_settings(
            MEDIA_ROOT=media_root,
        ):
            response = self.client.patch(
                reverse('worker-profile-me'),
                {
                    'cnic_number': '3740512345671',
                    'cnic_front': create_test_image('front.jpg'),
                    'cnic_back': create_test_image('back.jpg'),
                    'business_photo': create_test_image('business.jpg'),
                },
                format='multipart',
            )

            self.assertEqual(response.status_code, status.HTTP_200_OK)
            self.worker_profile.refresh_from_db()
            self.assertEqual(
                self.worker_profile.verification_status,
                VerificationStatus.PENDING,
            )
            self.assertEqual(self.worker_profile.tier, WorkerTier.NEW)
            self.assertEqual(
                self.worker_profile.cnic_number,
                '37405-1234567-1',
            )
            self.assertEqual(
                self.client.get(reverse('job-feed')).status_code,
                status.HTTP_403_FORBIDDEN,
            )

            admin_site = Mock()
            verify_selected_workers(
                admin_site,
                RequestFactory().post('/admin/'),
                WorkerProfile.objects.filter(pk=self.worker_profile.pk),
            )

            self.worker_profile.refresh_from_db()
            self.assertEqual(
                self.worker_profile.verification_status,
                VerificationStatus.VERIFIED,
            )
            self.assertEqual(self.worker_profile.tier, WorkerTier.VERIFIED)
            self.assertEqual(
                self.client.get(reverse('job-feed')).status_code,
                status.HTTP_200_OK,
            )

    def test_invalid_cnic_is_rejected_without_changing_verification(self):
        self.client.force_authenticate(user=self.worker_user)

        response = self.client.patch(
            reverse('worker-profile-me'),
            {'cnic_number': '37405-123-4567-1'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.worker_profile.refresh_from_db()
        self.assertEqual(
            self.worker_profile.verification_status,
            VerificationStatus.VERIFIED,
        )

    def test_profile_cannot_be_saved_without_a_valid_cnic(self):
        self.worker_profile.cnic_number = ''
        self.worker_profile.verification_status = VerificationStatus.PENDING
        self.worker_profile.save()
        self.client.force_authenticate(user=self.worker_user)

        response = self.client.patch(
            reverse('worker-profile-me'),
            {'bio': 'Updated bio'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('cnic_number', response.data['error']['details'])

    def test_profile_submission_requires_cnic_sides_and_business_photo(self):
        self.worker_profile.cnic_number = ''
        self.worker_profile.verification_status = VerificationStatus.PENDING
        self.worker_profile.save()
        self.client.force_authenticate(user=self.worker_user)

        response = self.client.patch(
            reverse('worker-profile-me'),
            {'cnic_number': '37405-1234567-1'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        details = response.data['error']['details']
        self.assertIn('cnic_front', details)
        self.assertIn('cnic_back', details)
        self.assertIn('business_photo', details)

    def test_business_photo_upload_is_returned_on_owner_and_public_profiles(self):
        self.client.force_authenticate(user=self.worker_user)

        with TemporaryDirectory() as media_root, override_settings(
            MEDIA_ROOT=media_root,
        ):
            response = self.client.patch(
                reverse('worker-profile-me'),
                {
                    'cnic_number': '37405-1234567-1',
                    'cnic_front': create_test_image('front.jpg'),
                    'cnic_back': create_test_image('back.jpg'),
                    'business_photo': create_test_image('business.jpg'),
                },
                format='multipart',
            )

            self.assertEqual(response.status_code, status.HTTP_200_OK)
            self.assertTrue(response.data['profile']['cnic_front'])
            self.assertTrue(response.data['profile']['cnic_back'])
            self.assertTrue(response.data['profile']['business_photo'])

            public_response = self.client.get(
                reverse('worker-public-detail', kwargs={'pk': self.worker_user.id}),
            )
            self.assertTrue(public_response.data['worker']['business_photo'])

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
