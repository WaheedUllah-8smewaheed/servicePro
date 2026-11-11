from decimal import Decimal
from django.db import transaction, models
from django.shortcuts import get_object_or_404
from rest_framework import permissions, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.exceptions import ValidationError, PermissionDenied
from drf_spectacular.utils import extend_schema

from apps.reviews.models import Review
from apps.reviews.serializers import ReviewSerializer, ReviewCreateSerializer
from apps.jobs.models import Job, JobStatus
from apps.workers.models import WorkerTier
from apps.accounts.permissions import IsCustomer, IsJobOwner

class JobReviewCreateView(APIView):
    """
    Customer submits a review and 1-5 star rating for a completed job.
    Atomically recalculates the worker's average rating, rating count, and tier.
    """
    permission_classes = [permissions.IsAuthenticated, IsCustomer]

    @extend_schema(
        request=ReviewCreateSerializer,
        responses={201: ReviewSerializer},
        description="Submit a review and rating for a completed job."
    )
    def post(self, request, job_id):
        job = get_object_or_404(
            Job.objects.select_related('customer', 'accepted_offer__worker__worker_profile'),
            pk=job_id
        )

        if job.customer != request.user:
            raise PermissionDenied("Only the job creator can submit a review.")

        if job.status != JobStatus.COMPLETED:
            raise ValidationError(
                f"Reviews can only be submitted after the job is completed. Current status: '{job.status}'."
            )

        if Review.objects.filter(job=job).exists():
            raise ValidationError("A review has already been submitted for this job.")

        if not job.accepted_offer or not job.accepted_offer.worker:
            raise ValidationError("This job does not have an assigned worker to review.")

        serializer = ReviewCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        worker = job.accepted_offer.worker

        with transaction.atomic():
            review = Review.objects.create(
                job=job,
                reviewer=request.user,
                worker=worker,
                rating=serializer.validated_data['rating'],
                comment=serializer.validated_data.get('comment', '')
            )

            # Aggregate ratings and jobs completed for worker
            stats = Review.objects.filter(worker=worker).aggregate(
                avg_rating=models.Avg('rating'),
                count_rating=models.Count('id')
            )

            profile = getattr(worker, 'worker_profile', None)
            if profile:
                profile.rating_avg = round(Decimal(str(stats['avg_rating'] or 0.00)), 2)
                profile.rating_count = stats['count_rating'] or 0

                completed_count = Job.objects.filter(
                    accepted_offer__worker=worker,
                    status=JobStatus.COMPLETED
                ).count()
                profile.jobs_completed = completed_count

                # Tier evaluation logic
                if profile.rating_avg >= Decimal('4.80') and profile.jobs_completed >= 20:
                    profile.tier = WorkerTier.PRO
                elif profile.rating_avg >= Decimal('4.50') and profile.jobs_completed >= 5:
                    profile.tier = WorkerTier.TOP_RATED
                elif profile.verification_status == 'verified' and profile.tier == WorkerTier.NEW:
                    profile.tier = WorkerTier.VERIFIED

                profile.save(update_fields=['rating_avg', 'rating_count', 'jobs_completed', 'tier'])

        return Response({
            "success": True,
            "message": "Thank you! Your review and rating have been recorded.",
            "review": ReviewSerializer(review).data,
            "worker_updated_rating": str(profile.rating_avg) if profile else None,
            "worker_tier": profile.tier if profile else None,
        }, status=status.HTTP_201_CREATED)
