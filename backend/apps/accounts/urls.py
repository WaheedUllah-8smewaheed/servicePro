from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from apps.accounts.views import (
    EmailLoginView,
    EmailSignUpView,
    RequestOTPView,
    VerifyOTPView,
)

urlpatterns = [
    path('auth/signup/', EmailSignUpView.as_view(), name='email-signup'),
    path('auth/login/', EmailLoginView.as_view(), name='email-login'),
    path('auth/request-otp/', RequestOTPView.as_view(), name='request-otp'),
    path('auth/verify-otp/', VerifyOTPView.as_view(), name='verify-otp'),
    path('auth/refresh/', TokenRefreshView.as_view(), name='token-refresh'),
]
