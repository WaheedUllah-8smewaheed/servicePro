from django.conf import settings
from django.db import transaction
from django.db.models import Q
from django.shortcuts import get_object_or_404
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import generics, permissions, status
from rest_framework.exceptions import PermissionDenied, ValidationError
from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import IsCustomer
from apps.jobs.models import Job, JobStatus
from apps.payments.models import Payment, PaymentMethod, PaymentStatus, PlatformAccount
from apps.payments.providers.registry import get_payment_mode, list_payment_methods
from apps.payments.serializers import (
    DevPaymentFailSerializer,
    PaymentCancelSerializer,
    PaymentInitiateSerializer,
    PaymentMethodSerializer,
    PaymentProofSubmitSerializer,
    PaymentSerializer,
    PlatformAccountSerializer,
)
from apps.payments.services import (
    cancel_payment,
    dev_approve_payment,
    dev_fail_payment,
    initiate_payment_for_job,
    settle_cash_payment,
    submit_manual_proof,
    sync_payment_status,
)


def _is_payment_participant_or_staff(user, payment: Payment) -> bool:
    return bool(
        user == payment.customer
        or user == payment.worker
        or user.is_staff
        or getattr(user, 'is_admin', False)
    )


def _ensure_dev_payment_mode() -> None:
    is_debug = bool(getattr(settings, 'DEBUG', False))
    mode = str(getattr(settings, 'PAYMENT_MODE', '')).lower().strip()
    if not (is_debug or mode == 'dummy'):
        raise PermissionDenied(
            'Dev payment simulation endpoints are only available when DEBUG is True or PAYMENT_MODE=dummy.'
        )


class PaymentMethodsView(APIView):
    """List available payment methods and current payment mode."""

    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        responses={200: PaymentMethodSerializer(many=True)},
        description='List available payment methods for checkout.',
    )
    def get(self, request):
        return Response(
            {
                'success': True,
                'payment_mode': get_payment_mode(),
                'methods': list_payment_methods(),
            },
            status=status.HTTP_200_OK,
        )


class PlatformAccountListView(APIView):
    """List active dummy platform accounts for manual transfer methods."""

    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name='method',
                description='Optional payment method filter (e.g. bank_transfer, raast)',
                required=False,
                type=str,
            )
        ],
        responses={200: PlatformAccountSerializer(many=True)},
        description='Retrieve active platform accounts for manual bank or Raast transfers.',
    )
    def get(self, request):
        queryset = PlatformAccount.objects.filter(is_active=True).order_by('method', 'id')
        method = request.query_params.get('method', '').strip()
        if method:
            queryset = queryset.filter(method=method)
        serializer = PlatformAccountSerializer(queryset, many=True)
        return Response(
            {
                'success': True,
                'accounts': serializer.data,
            },
            status=status.HTTP_200_OK,
        )


class JobPayView(APIView):
    """Customer initiates payment (digital or cash) for an accepted job."""

    permission_classes = [permissions.IsAuthenticated, IsCustomer]

    @extend_schema(
        request=PaymentInitiateSerializer,
        responses={201: PaymentSerializer},
        description='Initiate payment for an accepted job.',
    )
    def post(self, request, job_id):
        job = get_object_or_404(
            Job.objects.select_related('customer', 'accepted_offer__worker'),
            pk=job_id,
        )
        if job.customer != request.user:
            raise PermissionDenied('Only the job owner can initiate payment for this job.')

        if job.status != JobStatus.ACCEPTED:
            raise ValidationError(
                f"Payment can only be initiated when job status is 'accepted' "
                f"(current status: '{job.status}')."
            )

        serializer = PaymentInitiateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        payment, next_action = initiate_payment_for_job(
            job=job,
            method=serializer.validated_data['method'],
            payer_mobile=serializer.validated_data.get('payer_mobile', ''),
            actor=f"customer:{request.user.id}",
        )
        payment = Payment.objects.select_related('customer', 'worker').prefetch_related('events').get(pk=payment.pk)

        return Response(
            {
                'success': True,
                'message': f"Payment {payment.reference_code} initiated.",
                'next_action': next_action,
                'payment': PaymentSerializer(payment, context={'request': request}).data,
            },
            status=status.HTTP_201_CREATED,
        )


class PaymentProofSubmitView(APIView):
    """Customer uploads manual bank/Raast transfer proof image and TXN ID."""

    permission_classes = [permissions.IsAuthenticated, IsCustomer]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    @extend_schema(
        request=PaymentProofSubmitSerializer,
        responses={200: PaymentSerializer},
        description='Upload manual bank/Raast transfer receipt image and transaction ID.',
    )
    def post(self, request, pk):
        payment = get_object_or_404(
            Payment.objects.select_related('customer', 'worker', 'job'),
            pk=pk,
        )
        if payment.customer != request.user:
            raise PermissionDenied('Only the paying customer can submit transfer proof.')

        serializer = PaymentProofSubmitSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        updated = submit_manual_proof(
            payment=payment,
            proof_image=serializer.validated_data['proof_image'],
            submitted_txn_id=serializer.validated_data['submitted_txn_id'],
            actor=f"customer:{request.user.id}",
        )
        updated = Payment.objects.select_related('customer', 'worker').prefetch_related('events').get(pk=updated.pk)

        return Response(
            {
                'success': True,
                'message': 'Transfer proof submitted for verification.',
                'payment': PaymentSerializer(updated, context={'request': request}).data,
            },
            status=status.HTTP_200_OK,
        )


class PaymentDetailView(APIView):
    """Retrieve payment status (lazily advancing async dummy simulation if ready)."""

    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        responses={200: PaymentSerializer},
        description='Retrieve payment details and poll simulated provider status.',
    )
    def get(self, request, pk):
        payment = get_object_or_404(
            Payment.objects.select_related('customer', 'worker', 'job', 'offer').prefetch_related('events'),
            pk=pk,
        )
        if not _is_payment_participant_or_staff(request.user, payment):
            raise PermissionDenied('You do not have permission to view this payment.')

        payment = sync_payment_status(payment)
        payment = Payment.objects.select_related('customer', 'worker').prefetch_related('events').get(pk=payment.pk)

        return Response(
            {
                'success': True,
                'payment': PaymentSerializer(payment, context={'request': request}).data,
            },
            status=status.HTTP_200_OK,
        )


class MyPaymentsListView(generics.ListAPIView):
    """List payments belonging to the authenticated customer or worker."""

    permission_classes = [permissions.IsAuthenticated]
    serializer_class = PaymentSerializer

    @extend_schema(
        parameters=[
            OpenApiParameter(name='job_id', description='Filter by job ID', required=False, type=int),
            OpenApiParameter(name='status', description='Filter by payment status', required=False, type=str),
        ],
        description='List payments where the authenticated user is customer or worker.',
    )
    def get_queryset(self):
        user = self.request.user
        queryset = (
            Payment.objects.filter(Q(customer=user) | Q(worker=user))
            .select_related('customer', 'worker', 'job', 'offer')
            .prefetch_related('events')
            .order_by('-created_at')
        )
        job_id = self.request.query_params.get('job_id')
        if job_id:
            queryset = queryset.filter(job_id=job_id)
        payment_status = self.request.query_params.get('status')
        if payment_status:
            queryset = queryset.filter(status=payment_status)
        return queryset

    def list(self, request, *args, **kwargs):
        queryset = self.filter_queryset(self.get_queryset())
        page = self.paginate_queryset(queryset)
        items = page if page is not None else list(queryset)

        synced_ids = []
        for item in items:
            if item.status in {
                PaymentStatus.AWAITING_APPROVAL,
                PaymentStatus.AWAITING_VERIFICATION,
            }:
                sync_payment_status(item)
            synced_ids.append(item.pk)

        if synced_ids:
            refreshed = {
                p.pk: p
                for p in Payment.objects.filter(pk__in=synced_ids)
                .select_related('customer', 'worker', 'job', 'offer')
                .prefetch_related('events')
            }
            items = [refreshed[pk] for pk in synced_ids if pk in refreshed]

        serializer = self.get_serializer(items, many=True)
        if page is not None:
            return self.get_paginated_response(serializer.data)
        return Response(serializer.data)


class PaymentCancelView(APIView):
    """Customer cancels a payment (refunds if HELD, marks FAILED if pending)."""

    permission_classes = [permissions.IsAuthenticated, IsCustomer]

    @extend_schema(
        request=PaymentCancelSerializer,
        responses={200: PaymentSerializer},
        description='Cancel a payment before work starts (refunds held digital payments).',
    )
    def post(self, request, pk):
        payment = get_object_or_404(
            Payment.objects.select_related('customer', 'worker', 'job'),
            pk=pk,
        )
        if payment.customer != request.user:
            raise PermissionDenied('Only the paying customer can cancel this payment.')

        serializer = PaymentCancelSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        updated = cancel_payment(
            payment,
            actor=f"customer:{request.user.id}",
            reason=serializer.validated_data.get('reason', ''),
        )
        updated = Payment.objects.select_related('customer', 'worker').prefetch_related('events').get(pk=updated.pk)

        return Response(
            {
                'success': True,
                'message': f"Payment {updated.reference_code} status is now '{updated.status}'.",
                'payment': PaymentSerializer(updated, context={'request': request}).data,
            },
            status=status.HTTP_200_OK,
        )


class JobCashWorkerConfirmView(APIView):
    """Accepted worker confirms cash receipt for a Cash on Completion job."""

    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        request=None,
        responses={200: PaymentSerializer},
        description='Accepted worker confirms cash receipt for a Cash on Completion job.',
    )
    def post(self, request, job_id):
        job = get_object_or_404(
            Job.objects.select_related('accepted_offer__worker'),
            pk=job_id,
        )
        if not job.accepted_offer or job.accepted_offer.worker != request.user:
            raise PermissionDenied('Only the accepted worker can confirm cash receipt.')

        if job.status not in {JobStatus.IN_PROGRESS, JobStatus.COMPLETED}:
            raise ValidationError(
                f"Cannot confirm cash receipt when job status is '{job.status}'."
            )

        with transaction.atomic():
            payment = (
                Payment.objects.select_for_update()
                .filter(job=job, method=PaymentMethod.CASH)
                .exclude(status=PaymentStatus.FAILED)
                .order_by('-created_at')
                .first()
            )
            if payment is None:
                raise ValidationError(
                    'No active Cash on Completion payment found for this job.'
                )

            updated = settle_cash_payment(
                payment,
                by_worker=True,
                actor=f"worker:{request.user.id}",
            )

        updated = Payment.objects.select_related('customer', 'worker').prefetch_related('events').get(pk=updated.pk)
        return Response(
            {
                'success': True,
                'message': (
                    'Cash collection confirmed and platform commission settled.'
                    if updated.status == PaymentStatus.CASH_COLLECTED
                    else 'Worker cash receipt recorded; awaiting customer completion confirmation.'
                ),
                'payment': PaymentSerializer(updated, context={'request': request}).data,
            },
            status=status.HTTP_200_OK,
        )


class DevPaymentApproveView(APIView):
    """Dev/dummy-only endpoint to approve a pending payment into HELD status."""

    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        request=None,
        responses={200: PaymentSerializer},
        description='Dev-only endpoint to simulate approval of a pending payment.',
    )
    def post(self, request, pk):
        _ensure_dev_payment_mode()
        payment = get_object_or_404(
            Payment.objects.select_related('customer', 'worker', 'job'),
            pk=pk,
        )
        if not _is_payment_participant_or_staff(request.user, payment):
            raise PermissionDenied('You do not have permission to modify this payment.')

        updated = dev_approve_payment(payment, actor=f"dev:{request.user.id}")
        updated = Payment.objects.select_related('customer', 'worker').prefetch_related('events').get(pk=updated.pk)
        return Response(
            {
                'success': True,
                'message': f"Payment {updated.reference_code} approved (HELD).",
                'payment': PaymentSerializer(updated, context={'request': request}).data,
            },
            status=status.HTTP_200_OK,
        )


class DevPaymentFailView(APIView):
    """Dev/dummy-only endpoint to force a pending payment into FAILED status."""

    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        request=DevPaymentFailSerializer,
        responses={200: PaymentSerializer},
        description='Dev-only endpoint to simulate failure of a pending payment.',
    )
    def post(self, request, pk):
        _ensure_dev_payment_mode()
        payment = get_object_or_404(
            Payment.objects.select_related('customer', 'worker', 'job'),
            pk=pk,
        )
        if not _is_payment_participant_or_staff(request.user, payment):
            raise PermissionDenied('You do not have permission to modify this payment.')

        serializer = DevPaymentFailSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        updated = dev_fail_payment(
            payment,
            actor=f"dev:{request.user.id}",
            reason=serializer.validated_data.get('reason', ''),
        )
        updated = Payment.objects.select_related('customer', 'worker').prefetch_related('events').get(pk=updated.pk)
        return Response(
            {
                'success': True,
                'message': f"Payment {updated.reference_code} marked as FAILED.",
                'payment': PaymentSerializer(updated, context={'request': request}).data,
            },
            status=status.HTTP_200_OK,
        )
