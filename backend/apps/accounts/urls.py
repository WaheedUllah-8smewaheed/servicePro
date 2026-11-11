from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from apps.accounts.views import RequestOTPView, VerifyOTPView

urlpatterns = [
    path('auth/request-otp/', RequestOTPView.as_view(), name='request-otp'),
    path('auth/verify-otp/', VerifyOTPView.as_view(), name='verify-otp'),
    path('auth/refresh/', TokenRefreshView.as_view(), name='token-refresh'),
]
