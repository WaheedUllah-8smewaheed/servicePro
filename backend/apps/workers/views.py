from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema, OpenApiParameter

from apps.workers.models import Category, Area, WorkerProfile
from apps.workers.serializers import (
    CategorySerializer,
    AreaSerializer,
    WorkerProfileOwnerSerializer,
    WorkerPublicProfileSerializer,
)
from apps.accounts.permissions import IsWorker

class CategoryListView(generics.ListAPIView):
    """List active service categories."""
    permission_classes = [permissions.AllowAny]
    serializer_class = CategorySerializer
    pagination_class = None
    queryset = Category.objects.filter(is_active=True).order_by('name')

class AreaListView(generics.ListAPIView):
    """List operational areas, optionally filtered by city."""
    permission_classes = [permissions.AllowAny]
    serializer_class = AreaSerializer
    pagination_class = None

    @extend_schema(
        parameters=[
            OpenApiParameter(name='city', description='Filter by city name (e.g. Islamabad, Rawalpindi)', required=False, type=str)
        ]
    )
    def get_queryset(self):
        queryset = Area.objects.filter(is_active=True).order_by('city', 'name')
        city = self.request.query_params.get('city')
        if city:
            queryset = queryset.filter(city__iexact=city.strip())
        return queryset

class WorkerProfileMeView(APIView):
    """Worker retrieves or updates their own operational and verification profile."""
    permission_classes = [permissions.IsAuthenticated, IsWorker]

    @extend_schema(
        responses={200: WorkerProfileOwnerSerializer},
        description="Retrieve current worker's profile."
    )
    def get(self, request):
        profile, _ = WorkerProfile.objects.get_or_create(user=request.user)
        serializer = WorkerProfileOwnerSerializer(profile)
        return Response({
            "success": True,
            "profile": serializer.data
        }, status=status.HTTP_200_OK)

    @extend_schema(
        request=WorkerProfileOwnerSerializer,
        responses={200: WorkerProfileOwnerSerializer},
        description="Update the worker profile and submit CNIC/business photos for verification."
    )
    def patch(self, request):
        profile, _ = WorkerProfile.objects.get_or_create(user=request.user)
        serializer = WorkerProfileOwnerSerializer(profile, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response({
            "success": True,
            "message": "Profile updated successfully.",
            "profile": serializer.data
        }, status=status.HTTP_200_OK)

class WorkerPublicDetailView(APIView):
    """
    Public worker profile view.
    Exposes rating, reviews count, tier, categories, areas. Excludes CNIC and phone.
    """
    permission_classes = [permissions.AllowAny]

    @extend_schema(
        responses={200: WorkerPublicProfileSerializer},
        description="Get public profile of a worker by user ID."
    )
    def get(self, request, pk):
        # Allow lookup either by worker's user.id or profile.id
        profile = WorkerProfile.objects.select_related('user').prefetch_related('categories', 'areas').filter(
            user_id=pk
        ).first()

        if not profile:
            profile = get_object_or_404(
                WorkerProfile.objects.select_related('user').prefetch_related('categories', 'areas'),
                pk=pk
            )

        serializer = WorkerPublicProfileSerializer(profile)
        return Response({
            "success": True,
            "worker": serializer.data
        }, status=status.HTTP_200_OK)
