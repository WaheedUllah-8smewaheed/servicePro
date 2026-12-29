import random
from django.conf import settings
from django.db import IntegrityError, transaction
from django.utils import timezone
from rest_framework import status, views, permissions
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from drf_spectacular.utils import extend_schema, OpenApiResponse

from apps.accounts.models import User, OTPCode, RoleChoices
from apps.accounts.serializers import (
    RequestOTPSerializer,
    VerifyOTPSerializer,
    EmailSignUpSerializer,
    EmailLoginSerializer,
    UserSerializer,
    UserUpdateSerializer,
)

def _authentication_response(user, is_new_user=False):
    refresh = RefreshToken.for_user(user)
    return Response({
        "success": True,
        "access": str(refresh.access_token),
        "refresh": str(refresh),
        "user": UserSerializer(user).data,
        "is_new_user": is_new_user,
    }, status=status.HTTP_201_CREATED if is_new_user else status.HTTP_200_OK)

def _ensure_worker_account(user):
    if user.role == RoleChoices.WORKER:
        from apps.workers.models import WorkerProfile
        from apps.wallet.models import Wallet
        WorkerProfile.objects.get_or_create(user=user)
        Wallet.objects.get_or_create(worker=user)

class EmailSignUpView(views.APIView):
    permission_classes = [permissions.AllowAny]

    @extend_schema(
        request=EmailSignUpSerializer,
        responses={201: OpenApiResponse(description="Account created with JWT tokens")},
        description="Create an account with an email address and password.",
    )
    def post(self, request):
        serializer = EmailSignUpSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        if User.objects.filter(email__iexact=data['email']).exists():
            return Response({
                "success": False,
                "error": {
                    "type": "ValidationError",
                    "message": "An account with this email address already exists.",
                },
            }, status=status.HTTP_400_BAD_REQUEST)

        try:
            with transaction.atomic():
                user = User.objects.create_user(
                    email=data['email'],
                    name=data['name'].strip(),
                    role=data['role'],
                    password=data['password'],
                )
        except IntegrityError:
            return Response({
                "success": False,
                "error": {
                    "type": "ValidationError",
                    "message": "An account with this email address already exists.",
                },
            }, status=status.HTTP_400_BAD_REQUEST)

        _ensure_worker_account(user)
        return _authentication_response(user, is_new_user=True)

class EmailLoginView(views.APIView):
    permission_classes = [permissions.AllowAny]

    @extend_schema(
        request=EmailLoginSerializer,
        responses={200: OpenApiResponse(description="User authenticated with JWT tokens")},
        description="Authenticate with a registered email address and password.",
    )
    def post(self, request):
        serializer = EmailLoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        user = User.objects.filter(email__iexact=data['email']).first()
        if user is None or not user.is_active or not user.check_password(data['password']):
            return Response({
                "success": False,
                "error": {
                    "type": "ValidationError",
                    "message": "Email or password is incorrect.",
                },
            }, status=status.HTTP_400_BAD_REQUEST)
        return _authentication_response(user)

class RequestOTPView(views.APIView):
    permission_classes = [permissions.AllowAny]

    @extend_schema(
        request=RequestOTPSerializer,
        responses={200: OpenApiResponse(description="OTP requested successfully")},
        description="Request an OTP for phone number authentication."
    )
    def post(self, request):
        serializer = RequestOTPSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        phone = serializer.validated_data['phone']

        # Determine OTP code: in dev use settings.DEV_OTP, otherwise random 6 digits
        if getattr(settings, 'DEV_OTP', None):
            code = str(settings.DEV_OTP)
        else:
            code = f"{random.randint(100000, 999999)}"

        # Invalidate previous unused OTPs for this phone
        OTPCode.objects.filter(phone=phone, is_used=False).update(is_used=True)

        # Create new OTP code
        otp_record = OTPCode.generate_otp(phone=phone, code=code, validity_minutes=5)

        # Print to console for development verification
        print(f"\n==========================================")
        print(f" [AUTH OTP] Phone: {phone} | Code: {code}")
        print(f"==========================================\n")

        return Response({
            "success": True,
            "message": "OTP generated and sent successfully.",
            "phone": phone,
            "dev_otp": code if settings.DEBUG else None,
        }, status=status.HTTP_200_OK)

class VerifyOTPView(views.APIView):
    permission_classes = [permissions.AllowAny]

    @extend_schema(
        request=VerifyOTPSerializer,
        responses={200: OpenApiResponse(description="User authenticated with JWT tokens")},
        description="Verify OTP code and receive JWT authentication tokens."
    )
    def post(self, request):
        serializer = VerifyOTPSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        phone = serializer.validated_data['phone']
        code = serializer.validated_data['code']
        name = serializer.validated_data.get('name', '').strip()
        role = serializer.validated_data.get('role', RoleChoices.CUSTOMER)

        # Find latest unused OTP for this phone
        otp_record = OTPCode.objects.filter(phone=phone, is_used=False).order_by('-created_at').first()

        if not otp_record or otp_record.is_expired:
            return Response({
                "success": False,
                "error": {
                    "type": "ValidationError",
                    "message": "OTP code has expired or is invalid. Please request a new one."
                }
            }, status=status.HTTP_400_BAD_REQUEST)

        if otp_record.attempts >= 5:
            otp_record.is_used = True
            otp_record.save(update_fields=['is_used'])
            return Response({
                "success": False,
                "error": {
                    "type": "ValidationError",
                    "message": "Maximum verification attempts exceeded. Please request a new OTP."
                }
            }, status=status.HTTP_400_BAD_REQUEST)

        if otp_record.code != code:
            otp_record.attempts += 1
            otp_record.save(update_fields=['attempts'])
            return Response({
                "success": False,
                "error": {
                    "type": "ValidationError",
                    "message": f"Incorrect OTP code. {5 - otp_record.attempts} attempts remaining."
                }
            }, status=status.HTTP_400_BAD_REQUEST)

        # OTP is valid!
        otp_record.is_used = True
        otp_record.save(update_fields=['is_used'])

        # Fetch or create User
        user, created = User.objects.get_or_create(
            phone=phone,
            defaults={'name': name, 'role': role}
        )

        if not created:
            if name and not user.name:
                user.name = name
                user.save(update_fields=['name'])

        _ensure_worker_account(user)

        # Generate JWT tokens
        refresh = RefreshToken.for_user(user)

        return Response({
            "success": True,
            "access": str(refresh.access_token),
            "refresh": str(refresh),
            "user": UserSerializer(user).data,
            "is_new_user": created,
        }, status=status.HTTP_200_OK)

class CurrentUserView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        responses={200: UserSerializer},
        description="Retrieve the current authenticated user's profile."
    )
    def get(self, request):
        serializer = UserSerializer(request.user)
        return Response({
            "success": True,
            "user": serializer.data
        }, status=status.HTTP_200_OK)

    @extend_schema(
        request=UserUpdateSerializer,
        responses={200: UserSerializer},
        description="Update current user information (e.g. name)."
    )
    def patch(self, request):
        serializer = UserUpdateSerializer(request.user, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        if user.role == RoleChoices.WORKER:
            from apps.workers.models import WorkerProfile
            from apps.wallet.models import Wallet
            WorkerProfile.objects.get_or_create(user=user)
            Wallet.objects.get_or_create(worker=user)
        return Response({
            "success": True,
            "user": UserSerializer(user).data
        }, status=status.HTTP_200_OK)
