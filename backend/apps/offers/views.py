from decimal import Decimal
from django.db import transaction
from django.conf import settings
from django.shortcuts import get_object_or_404
from rest_framework import permissions, status, generics
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.exceptions import ValidationError, PermissionDenied
from drf_spectacular.utils import extend_schema, OpenApiResponse

from apps.offers.models import Offer, OfferStatus
from apps.offers.serializers import (
    OfferSerializer,
    OfferCreateSerializer,
    OfferMineSerializer,
)
from apps.jobs.models import Job, JobStatus
from apps.workers.models import VerificationStatus
from apps.jobs.services import transition_job_status
from apps.accounts.permissions import IsVerifiedWorker, IsCustomer, IsJobOwner, IsOfferOwner, IsWorker
from apps.wallet.services import create_wallet_transaction
from apps.wallet.models import Wallet, TransactionType

class JobOffersListCreateView(APIView):
    """
    POST: Verified worker submits a price bid/offer for a job (deducts 10 bid credits).
    GET: Job owner views all offers submitted for their job.
    """
    def get_permissions(self):
        if self.request.method == 'POST':
            return [permissions.IsAuthenticated(), IsVerifiedWorker()]
        return [permissions.IsAuthenticated()]

    @extend_schema(
        responses={200: OfferSerializer(many=True)},
        description="Customer retrieves all offers submitted for their job."
    )
    def get(self, request, job_id):
        job = get_object_or_404(Job.objects.select_related('customer'), pk=job_id)

        user = request.user
        is_owner = (job.customer == user)
        is_staff = user.is_staff or getattr(user, 'is_admin', False)

        # A customer should only see bids from workers whose identity has been
        # verified.  This also hides any legacy offer if a worker is later
        # unverified by an administrator.
        offers = Offer.objects.filter(
            job=job,
            worker__worker_profile__verification_status=VerificationStatus.VERIFIED,
        ).select_related(
            'worker', 'worker__worker_profile', 'job', 'job__customer'
        ).order_by('price')

        if not (is_owner or is_staff):
            # If a worker calls this, they can only view their own offer
            offers = offers.filter(worker=user)

        serializer = OfferSerializer(offers, many=True, context={'request': request})
        return Response({
            "success": True,
            "count": offers.count(),
            "offers": serializer.data
        }, status=status.HTTP_200_OK)

    @extend_schema(
        request=OfferCreateSerializer,
        responses={201: OfferSerializer},
        description="Verified worker places an offer. Deducts BID_FEE (10 credits) from wallet."
    )
    def post(self, request, job_id):
        job = get_object_or_404(Job, pk=job_id)
        worker = request.user

        if not job.is_open_for_offers:
            raise ValidationError(
                f"Job #{job.id} is currently '{job.status}' and is not accepting new offers."
            )

        if Offer.objects.filter(job=job, worker=worker).exists():
            raise ValidationError("You have already submitted an offer for this job.")

        max_offers = getattr(settings, 'MAX_OFFERS_PER_JOB', 5)
        current_offers_count = Offer.objects.filter(job=job).exclude(status=OfferStatus.WITHDRAWN).count()
        if current_offers_count >= max_offers:
            raise ValidationError(
                f"This job has reached the maximum limit of {max_offers} offers."
            )

        serializer = OfferCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        enforce_bid_credits = getattr(settings, 'ENFORCE_BID_CREDITS', False)
        bid_fee = getattr(settings, 'BID_FEE', Decimal('10.00'))

        with transaction.atomic():
            if enforce_bid_credits and bid_fee > Decimal('0'):
                wallet, _ = Wallet.objects.get_or_create(worker=worker)

                # Deduct bid fee atomically; raises InsufficientBalanceError if balance too low
                create_wallet_transaction(
                    wallet=wallet,
                    amount=-bid_fee,
                    transaction_type=TransactionType.BID_FEE,
                    reference=f"JOB-{job.id}",
                    note=f"Bid credit fee for placing an offer on Job #{job.id}"
                )

            offer = Offer.objects.create(
                job=job,
                worker=worker,
                price=serializer.validated_data['price'],
                eta_text=serializer.validated_data['eta_text'],
                message=serializer.validated_data.get('message', ''),
                status=OfferStatus.PENDING,
            )

            # Move job status to offers_received if this is the first offer
            if job.status == JobStatus.POSTED:
                transition_job_status(job, JobStatus.OFFERS_RECEIVED)

        message = (
            f"Offer placed successfully! {bid_fee} bid credits deducted from your wallet."
            if enforce_bid_credits and bid_fee > Decimal('0')
            else "Offer placed successfully!"
        )

        return Response({
            "success": True,
            "message": message,
            "offer": OfferSerializer(offer, context={'request': request}).data
        }, status=status.HTTP_201_CREATED)

class OfferAcceptView(APIView):
    """
    Job owner accepts an offer.
    Atomically:
    1. Marks selected offer as 'accepted'.
    2. Marks all other offers for this job as 'rejected'.
    3. Moves job status to 'accepted'.
    4. Sets job.accepted_offer to this offer.
    """
    permission_classes = [permissions.IsAuthenticated, IsCustomer]

    @extend_schema(
        request=None,
        responses={200: OpenApiResponse(description="Offer accepted successfully")},
        description="Customer accepts a worker's offer."
    )
    def post(self, request, pk):
        offer = get_object_or_404(
            Offer.objects.select_related('job', 'job__customer', 'worker'),
            pk=pk
        )
        job = offer.job

        if job.customer != request.user:
            raise PermissionDenied("Only the job owner can accept offers for this job.")

        if offer.status != OfferStatus.PENDING:
            raise ValidationError(f"Cannot accept offer with status '{offer.status}'.")

        if not job.is_open_for_offers:
            raise ValidationError(f"Cannot accept offer because job is already '{job.status}'.")

        with transaction.atomic():
            # 1. Accept chosen offer
            offer.status = OfferStatus.ACCEPTED
            offer.save(update_fields=['status'])

            # 2. Reject all other pending offers
            job.offers.filter(status=OfferStatus.PENDING).exclude(pk=offer.pk).update(status=OfferStatus.REJECTED)

            # 3. Transition job status & set accepted_offer
            transition_job_status(job, JobStatus.ACCEPTED, save=False)
            job.accepted_offer = offer
            job.save(update_fields=['status', 'accepted_offer', 'updated_at'])

        return Response({
            "success": True,
            "message": f"Offer #{offer.id} accepted. You can now contact the worker to coordinate.",
            "job_id": job.id,
            "worker_phone": offer.worker.phone,
            "worker_name": offer.worker.name,
            "agreed_price": str(offer.price),
        }, status=status.HTTP_200_OK)

class OfferWithdrawView(APIView):
    """Worker withdraws their pending offer."""
    permission_classes = [permissions.IsAuthenticated, IsWorker, IsOfferOwner]

    @extend_schema(
        request=None,
        responses={200: OpenApiResponse(description="Offer withdrawn successfully")},
        description="Worker withdraws a pending offer."
    )
    def post(self, request, pk):
        offer = get_object_or_404(Offer.objects.select_related('job'), pk=pk)
        self.check_object_permissions(request, offer)

        if offer.status != OfferStatus.PENDING:
            raise ValidationError(f"Cannot withdraw offer with status '{offer.status}'.")

        if not offer.job.is_open_for_offers:
            raise ValidationError("Cannot withdraw offer after the job has already been awarded.")

        offer.status = OfferStatus.WITHDRAWN
        offer.save(update_fields=['status'])

        return Response({
            "success": True,
            "message": f"Offer #{offer.id} has been withdrawn.",
            "status": offer.status
        }, status=status.HTTP_200_OK)

class WorkerMyOffersView(generics.ListAPIView):
    """List all offers placed by the authenticated worker."""
    permission_classes = [permissions.IsAuthenticated, IsWorker]
    serializer_class = OfferMineSerializer

    def get_queryset(self):
        return Offer.objects.filter(worker=self.request.user).select_related(
            'job', 'job__customer', 'job__category', 'job__area'
        ).order_by('-created_at')
