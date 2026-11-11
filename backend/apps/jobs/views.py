from django.db import transaction
from django.shortcuts import get_object_or_404
from rest_framework import generics, permissions, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser
from rest_framework.exceptions import ValidationError, PermissionDenied
from drf_spectacular.utils import extend_schema, OpenApiResponse

from apps.jobs.models import Job, JobStatus
from apps.jobs.serializers import JobSerializer, JobCreateSerializer
from apps.jobs.services import transition_job_status
from apps.accounts.permissions import IsCustomer, IsVerifiedWorker, IsJobOwner
from apps.payments.services import (
    ensure_job_can_start,
    handle_job_cancellation_payment,
    handle_job_completion_payment,
)

class JobCreateView(APIView):
    """Create a new job posting with optional images (up to 5)."""
    permission_classes = [permissions.IsAuthenticated, IsCustomer]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    @extend_schema(
        request=JobCreateSerializer,
        responses={201: JobSerializer},
        description="Customer posts a new job request."
    )
    def post(self, request):
        serializer = JobCreateSerializer(data=request.data, context={'request': request})
        serializer.is_valid(raise_exception=True)
        job = serializer.save()
        return Response({
            "success": True,
            "message": "Job posted successfully.",
            "job": JobSerializer(job, context={'request': request}).data
        }, status=status.HTTP_201_CREATED)

class CustomerJobsView(generics.ListAPIView):
    """List all jobs posted by the currently authenticated customer."""
    permission_classes = [permissions.IsAuthenticated, IsCustomer]
    serializer_class = JobSerializer

    def get_queryset(self):
        return Job.objects.filter(customer=self.request.user).select_related(
            'customer', 'category', 'area', 'accepted_offer__worker'
        ).prefetch_related('images', 'offers').order_by('-created_at')

class WorkerJobFeedView(generics.ListAPIView):
    """
    Feed for verified workers.
    Returns open jobs (posted, offers_received) matching worker's categories and areas,
    newest first, paginated.
    """
    permission_classes = [permissions.IsAuthenticated, IsVerifiedWorker]
    serializer_class = JobSerializer

    def get_queryset(self):
        worker = self.request.user
        profile = getattr(worker, 'worker_profile', None)

        if not profile:
            return Job.objects.none()

        categories = profile.categories.all()
        areas = profile.areas.all()

        queryset = Job.objects.filter(
            status__in=[JobStatus.POSTED, JobStatus.OFFERS_RECEIVED]
        ).select_related('customer', 'category', 'area', 'accepted_offer').prefetch_related('images', 'offers')

        # Filter by worker's configured categories and areas if configured
        if categories.exists():
            queryset = queryset.filter(category__in=categories)
        if areas.exists():
            queryset = queryset.filter(area__in=areas)

        return queryset.distinct().order_by('-created_at')

class JobDetailView(APIView):
    """Retrieve detailed information about a specific job."""
    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        responses={200: JobSerializer},
        description="Retrieve job details by ID."
    )
    def get(self, request, pk):
        job = get_object_or_404(
            Job.objects.select_related(
                'customer', 'category', 'area', 'accepted_offer__worker'
            ).prefetch_related('images', 'offers'),
            pk=pk
        )

        user = request.user
        # Customer owner, staff, or worker eligible
        is_owner = (job.customer == user)
        is_worker = (user.role == 'worker')
        is_staff = user.is_staff or getattr(user, 'is_admin', False)

        if not (is_owner or is_worker or is_staff):
            raise PermissionDenied("You do not have permission to view this job.")

        serializer = JobSerializer(job, context={'request': request})
        return Response({
            "success": True,
            "job": serializer.data
        }, status=status.HTTP_200_OK)

class JobCancelView(APIView):
    """Customer cancels a job posting before it is in progress."""
    permission_classes = [permissions.IsAuthenticated, IsCustomer, IsJobOwner]

    @extend_schema(
        request=None,
        responses={200: OpenApiResponse(description="Job cancelled successfully")},
        description="Cancel a job before work starts."
    )
    def post(self, request, pk):
        job = get_object_or_404(Job, pk=pk)
        self.check_object_permissions(request, job)

        with transaction.atomic():
            # Validate transition using centralized state machine
            transition_job_status(job, JobStatus.CANCELLED)
            cancelled_payment = handle_job_cancellation_payment(
                job,
                actor=f"customer:{request.user.id}",
            )

        payload = {
            "success": True,
            "message": f"Job #{job.id} has been cancelled successfully.",
            "status": job.status,
        }
        if cancelled_payment is not None:
            payload["payment_status"] = cancelled_payment.status

        return Response(payload, status=status.HTTP_200_OK)

class JobStartView(APIView):
    """Accepted worker marks job as started / in progress."""
    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        request=None,
        responses={200: OpenApiResponse(description="Job started successfully")},
        description="Start work on an accepted job (requires held digital payment or cash selected)."
    )
    def post(self, request, pk):
        job = get_object_or_404(Job.objects.select_related('accepted_offer__worker'), pk=pk)

        if not job.accepted_offer or job.accepted_offer.worker != request.user:
            raise PermissionDenied("Only the accepted worker can start this job.")

        with transaction.atomic():
            if job.status != JobStatus.ACCEPTED:
                transition_job_status(job, JobStatus.IN_PROGRESS)
            payment = ensure_job_can_start(job)
            transition_job_status(job, JobStatus.IN_PROGRESS)

        return Response({
            "success": True,
            "message": f"Job #{job.id} is now in progress.",
            "status": job.status,
            "payment_status": payment.status,
        }, status=status.HTTP_200_OK)

class JobCompleteView(APIView):
    """
    Customer confirms completion of the job.
    Atomically transitions status to completed, increments worker's jobs_completed count,
    and settles payment (releases escrow payout + fee, or confirms customer cash payment).
    """
    permission_classes = [permissions.IsAuthenticated, IsCustomer, IsJobOwner]

    @extend_schema(
        request=None,
        responses={200: OpenApiResponse(description="Job marked as completed")},
        description="Confirm job completion and settle escrow or cash payment."
    )
    def post(self, request, pk):
        job = get_object_or_404(
            Job.objects.select_related('customer', 'accepted_offer__worker__worker_profile', 'accepted_offer__worker__wallet'),
            pk=pk
        )
        self.check_object_permissions(request, job)

        if not job.accepted_offer:
            raise ValidationError("Cannot complete a job that has no accepted offer.")

        with transaction.atomic():
            transition_job_status(job, JobStatus.COMPLETED)

            worker_user = job.accepted_offer.worker
            profile = getattr(worker_user, 'worker_profile', None)
            if profile:
                profile.jobs_completed += 1
                profile.save(update_fields=['jobs_completed'])

            payment, platform_fee_amount = handle_job_completion_payment(
                job,
                actor=f"customer:{request.user.id}",
            )

        return Response({
            "success": True,
            "message": f"Job #{job.id} marked as completed successfully.",
            "status": job.status,
            "payment_status": payment.status,
            "worker_payout": str(payment.worker_payout),
            "platform_fee_deducted": str(platform_fee_amount),
            "commission_deducted": str(platform_fee_amount),
        }, status=status.HTTP_200_OK)
