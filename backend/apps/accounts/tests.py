from django.test import TestCase
from django.urls import reverse
from django.conf import settings
from rest_framework import status
from rest_framework.test import APIClient
from apps.accounts.models import User, OTPCode, RoleChoices

class AccountsAuthTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.phone = "03001234567"

    def test_request_otp_success(self):
        url = reverse('request-otp')
        response = self.client.post(url, {'phone': self.phone}, format='json')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data['success'])

        otp = OTPCode.objects.filter(phone=self.phone).first()
        self.assertIsNotNone(otp)
        self.assertEqual(otp.code, str(settings.DEV_OTP))
        self.assertFalse(otp.is_used)

    def test_verify_otp_new_customer(self):
        # Generate OTP
        self.client.post(reverse('request-otp'), {'phone': self.phone}, format='json')

        verify_url = reverse('verify-otp')
        payload = {
            'phone': self.phone,
            'code': str(settings.DEV_OTP),
            'name': 'Test Customer',
            'role': RoleChoices.CUSTOMER
        }
        response = self.client.post(verify_url, payload, format='json')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)
        self.assertIn('refresh', response.data)
        self.assertEqual(response.data['user']['name'], 'Test Customer')
        self.assertEqual(response.data['user']['role'], RoleChoices.CUSTOMER)

        user = User.objects.get(phone=self.phone)
        self.assertEqual(user.name, 'Test Customer')

        # Check OTP marked used
        otp = OTPCode.objects.filter(phone=self.phone).first()
        self.assertTrue(otp.is_used)

    def test_verify_otp_invalid_code(self):
        self.client.post(reverse('request-otp'), {'phone': self.phone}, format='json')

        verify_url = reverse('verify-otp')
        response = self.client.post(verify_url, {'phone': self.phone, 'code': '999999'}, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

        otp = OTPCode.objects.filter(phone=self.phone).first()
        self.assertEqual(otp.attempts, 1)

    def test_current_user_me_endpoint(self):
        user = User.objects.create_user(phone="03007654321", name="Original Name", role=RoleChoices.CUSTOMER)
        self.client.force_authenticate(user=user)

        # GET /api/v1/me/
        get_res = self.client.get(reverse('current-user'))
        self.assertEqual(get_res.status_code, status.HTTP_200_OK)
        self.assertEqual(get_res.data['user']['phone'], "03007654321")

        # PATCH /api/v1/me/
        patch_res = self.client.patch(reverse('current-user'), {'name': 'Updated Name'}, format='json')
        self.assertEqual(patch_res.status_code, status.HTTP_200_OK)
        user.refresh_from_db()
        self.assertEqual(user.name, 'Updated Name')

    def test_email_signup_creates_account_and_returns_tokens(self):
        response = self.client.post(reverse('email-signup'), {
            'name': 'Email Customer',
            'email': 'Customer@Example.com',
            'password': 'kasib-safe-password',
            'role': RoleChoices.CUSTOMER,
        }, format='json')

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertIn('access', response.data)
        self.assertIn('refresh', response.data)
        user = User.objects.get(email='customer@example.com')
        self.assertIsNone(user.phone)
        self.assertTrue(user.check_password('kasib-safe-password'))
        self.assertEqual(response.data['user']['name'], 'Email Customer')

    def test_email_login_accepts_registered_email_and_password(self):
        user = User.objects.create_user(
            email='customer@example.com',
            name='Email Customer',
            password='kasib-safe-password',
        )

        response = self.client.post(reverse('email-login'), {
            'email': 'CUSTOMER@example.com',
            'password': 'kasib-safe-password',
        }, format='json')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)
        self.assertEqual(response.data['user']['id'], user.id)

    def test_email_login_rejects_an_incorrect_password(self):
        User.objects.create_user(
            email='customer@example.com',
            name='Email Customer',
            password='kasib-safe-password',
        )

        response = self.client.post(reverse('email-login'), {
            'email': 'customer@example.com',
            'password': 'incorrect-password',
        }, format='json')

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_email_signup_rejects_duplicate_address(self):
        User.objects.create_user(
            email='customer@example.com',
            name='Email Customer',
            password='kasib-safe-password',
        )

        response = self.client.post(reverse('email-signup'), {
            'name': 'Another Customer',
            'email': 'CUSTOMER@example.com',
            'password': 'kasib-safe-password',
        }, format='json')

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
