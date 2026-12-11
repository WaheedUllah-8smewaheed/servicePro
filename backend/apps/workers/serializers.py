from rest_framework import serializers
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus, WorkerTier

class CategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Category
        fields = ['id', 'name', 'name_ur', 'slug', 'icon', 'is_active']

class AreaSerializer(serializers.ModelSerializer):
    class Meta:
        model = Area
        fields = ['id', 'city', 'name', 'is_active']

class WorkerPublicProfileSerializer(serializers.ModelSerializer):
    """
    Public profile visible to customers and other users.
    CNIC details, CNIC images, and phone numbers are strictly excluded.
    """
    worker_id = serializers.IntegerField(source='user.id', read_only=True)
    name = serializers.CharField(source='user.name', read_only=True)
    categories = CategorySerializer(many=True, read_only=True)
    areas = AreaSerializer(many=True, read_only=True)
    is_verified = serializers.BooleanField(read_only=True)

    class Meta:
        model = WorkerProfile
        fields = [
            'id',
            'worker_id',
            'name',
            'profile_photo',
            'bio',
            'experience_years',
            'tier',
            'rating_avg',
            'rating_count',
            'jobs_completed',
            'is_available',
            'is_verified',
            'categories',
            'areas',
        ]

class WorkerProfileOwnerSerializer(serializers.ModelSerializer):
    """
    Private profile accessible only by the worker owner.
    Allows editing profile information, uploading verification documents.
    """
    name = serializers.CharField(source='user.name', read_only=True)
    phone = serializers.CharField(source='user.phone', read_only=True)
    category_ids = serializers.PrimaryKeyRelatedField(
        many=True,
        queryset=Category.objects.filter(is_active=True),
        source='categories',
        required=False
    )
    area_ids = serializers.PrimaryKeyRelatedField(
        many=True,
        queryset=Area.objects.filter(is_active=True),
        source='areas',
        required=False
    )
    categories = CategorySerializer(many=True, read_only=True)
    areas = AreaSerializer(many=True, read_only=True)

    class Meta:
        model = WorkerProfile
        fields = [
            'id',
            'name',
            'phone',
            'bio',
            'experience_years',
            'profile_photo',
            'category_ids',
            'area_ids',
            'categories',
            'areas',
            'cnic_number',
            'cnic_front',
            'cnic_back',
            'selfie',
            'verification_status',
            'rejection_reason',
            'tier',
            'rating_avg',
            'rating_count',
            'jobs_completed',
            'is_available',
        ]
        read_only_fields = [
            'id',
            'name',
            'phone',
            'verification_status',
            'rejection_reason',
            'tier',
            'rating_avg',
            'rating_count',
            'jobs_completed',
        ]

    def update(self, instance, validated_data):
        categories = validated_data.pop('categories', None)
        areas = validated_data.pop('areas', None)
        verification_documents_changed = any(
            field in validated_data
            for field in ('cnic_number', 'cnic_front', 'cnic_back', 'selfie')
        )

        for attr, value in validated_data.items():
            setattr(instance, attr, value)

        # Any identity-document change requires a fresh admin review.
        if verification_documents_changed:
            instance.verification_status = VerificationStatus.PENDING
            instance.rejection_reason = ''

        instance.save()

        if categories is not None:
            instance.categories.set(categories)
        if areas is not None:
            instance.areas.set(areas)

        return instance
