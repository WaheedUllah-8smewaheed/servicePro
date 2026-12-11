from io import BytesIO
from PIL import Image
from django.test import TestCase
from django.urls import reverse
from django.core.files.uploadedfile import SimpleUploadedFile
from rest_framework import status
from rest_framework.test import APIClient
from rest_framework.exceptions import ValidationError

from apps.accounts.models import User, RoleChoices
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus
from apps.jobs.models import Job, JobStatus
from apps.jobs.services import transition_job_status

def create_test_image(name='test.jpg'):
    file_obj = BytesIO()
    image = Image.new('RGB', (100, 100), color='blue')
    image.save(file_obj, 'jpeg')
    file_obj.seek(0)
    return SimpleUploadedFile(name, file_obj.read(), content_type='image/jpeg')

class JobsTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.customer = User.objects.create_user(
            phone="03001111111",
            name="Ali Customer",
            role=RoleChoices.CUSTOMER
        )
        self.worker_user = User.objects.create_user(
            phone="03003333333",
            name="Tariq Worker",
            role=RoleChoices.WORKER
        )
        self.category = Category.objects.create(name="Plumber", slug="plumber")
        self.area = Area.objects.create(city="Islamabad", name="F-7")

        self.worker_profile = WorkerProfile.objects.create(
            user=self.worker_user,
            verification_status=VerificationStatus.VERIFIED
        )
        self.worker_profile.categories.add(self.category)
        self.worker_profile.areas.add(self.area)

    def test_customer_creates_job_with_images(self):
        self.client.force_authenticate(user=self.customer)
        url = reverse('job-create')

        img1 = create_test_image('img1.jpg')
        img2 = create_test_image('img2.jpg')

        data = {
            'category': self.category.id,
            'area': self.area.id,
            'title': 'Fix kitchen water tap',
            'description': 'Water tap is dripping continuously.',
            'address_text': 'House 12, Street 5, F-7/2',
            'preferred_time': 'Tomorrow 10 AM',
            'budget_min': '1000.00',
            'budget_max': '2000.00',
            'images': [img1, img2]
        }
        res = self.client.post(url, data, format='multipart')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        self.assertEqual(res.data['job']['title'], 'Fix kitchen water tap')
        self.assertEqual(len(res.data['job']['images']), 2)

    def test_job_images_limit_exceeded(self):
        self.client.force_authenticate(user=self.customer)
        url = reverse('job-create')

        images = [create_test_image(f'img{i}.jpg') for i in range(6)]
        data = {
            'category': self.category.id,
            'area': self.area.id,
            'title': 'Job with too many images',
            'description': 'Testing 5 image limit',
            'address_text': 'Street 1, F-7',
            'images': images
        }
        res = self.client.post(url, data, format='multipart')
        self.assertEqual(res.status_code, status.HTTP_400_BAD_REQUEST)

    def test_verified_worker_feed_returns_all_active_jobs(self):
        # Create 2 jobs
        matching_job = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title='Matching Job',
            description='In worker category and area',
            address_text='F-7'
        )
        other_cat = Category.objects.create(name="Painter", slug="painter")
        different_category_job = Job.objects.create(
            customer=self.customer,
            category=other_cat,
            area=self.area,
            title='Different Category Job',
            description='Different category',
            address_text='F-7'
        )

        self.client.force_authenticate(user=self.worker_user)
        res = self.client.get(reverse('job-feed'))
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        # Verified workers can browse all active jobs, including those outside
        # their selected categories and areas.
        results = res.data['results']
        self.assertEqual(len(results), 2)
        self.assertEqual({job['id'] for job in results}, {
            matching_job.id,
            different_category_job.id,
        })

    def test_unverified_worker_cannot_access_job_feed(self):
        self.worker_profile.verification_status = VerificationStatus.PENDING
        self.worker_profile.save()

        self.client.force_authenticate(user=self.worker_user)
        res = self.client.get(reverse('job-feed'))
        self.assertEqual(res.status_code, status.HTTP_403_FORBIDDEN)

    def test_privacy_worker_cannot_see_customer_phone_before_accept(self):
        job = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title='Privacy test job',
            description='Worker should not see phone yet',
            address_text='F-7',
            status=JobStatus.POSTED
        )
        self.client.force_authenticate(user=self.worker_user)
        res = self.client.get(reverse('job-detail', kwargs={'pk': job.id}))
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertIsNone(res.data['job']['customer_phone'])

    def test_job_status_transition_validations(self):
        job = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title='Status test job',
            description='Test state machine',
            address_text='F-7',
            status=JobStatus.POSTED
        )

        # Transition posted -> offers_received is valid
        transition_job_status(job, JobStatus.OFFERS_RECEIVED)
        self.assertEqual(job.status, JobStatus.OFFERS_RECEIVED)

        # Transition offers_received -> accepted is valid
        transition_job_status(job, JobStatus.ACCEPTED)
        self.assertEqual(job.status, JobStatus.ACCEPTED)

        # Transition accepted -> in_progress is valid
        transition_job_status(job, JobStatus.IN_PROGRESS)
        self.assertEqual(job.status, JobStatus.IN_PROGRESS)

        # Cannot cancel job when in_progress!
        with self.assertRaises(ValidationError):
            transition_job_status(job, JobStatus.CANCELLED)

        # Transition in_progress -> completed is valid
        transition_job_status(job, JobStatus.COMPLETED)
        self.assertEqual(job.status, JobStatus.COMPLETED)
        self.assertIsNotNone(job.completed_at)

        # Cannot transition completed to anything else
        with self.assertRaises(ValidationError):
            transition_job_status(job, JobStatus.IN_PROGRESS)
