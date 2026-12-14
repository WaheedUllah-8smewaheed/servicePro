import re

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
            'business_photo',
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
    Allows editing profile information and uploading a business photo.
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

    def validate_cnic_number(self, value):
        if not re.fullmatch(r'(?:\d{13}|\d{5}-\d{7}-\d)', value):
            raise serializers.ValidationError(
                'Enter a valid 13-digit CNIC (e.g. 37405-1234567-1).'
            )
        digits = value.replace('-', '')
        return f'{digits[:5]}-{digits[5:12]}-{digits[12]}'

    def validate(self, attrs):
        cnic_number = attrs.get(
            'cnic_number',
            getattr(self.instance, 'cnic_number', ''),
        )
        if not re.fullmatch(r'(?:\d{13}|\d{5}-\d{7}-\d)', cnic_number):
            raise serializers.ValidationError({
                'cnic_number': (
                    'Enter a valid 13-digit CNIC '
                    '(e.g. 37405-1234567-1).'
                )
            })
        return attrs

    class Meta:
        model = WorkerProfile
        fields = [
            'id',
            'name',
            'phone',
            'bio',
            'experience_years',
            'profile_photo',
            'business_photo',
            'category_ids',
            'area_ids',
            'categories',
            'areas',
            'cnic_number',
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

        for attr, value in validated_data.items():
            setattr(instance, attr, value)

        cnic_number = validated_data.get('cnic_number', instance.cnic_number)
        digits = cnic_number.replace('-', '')
        if re.fullmatch(r'\d{13}', digits):
            instance.cnic_number = (
                f'{digits[:5]}-{digits[5:12]}-{digits[12]}'
            )
            instance.verification_status = VerificationStatus.VERIFIED
            instance.rejection_reason = ''
            if instance.tier == WorkerTier.NEW:
                instance.tier = WorkerTier.VERIFIED

        instance.save()

        if categories is not None:
            instance.categories.set(categories)
        if areas is not None:
            instance.areas.set(areas)

        return instance
