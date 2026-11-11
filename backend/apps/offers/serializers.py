from rest_framework import serializers
from apps.offers.models import Offer, OfferStatus

class OfferCreateSerializer(serializers.ModelSerializer):
    price = serializers.DecimalField(max_digits=10, decimal_places=2, min_value=1)
    eta_text = serializers.CharField(max_length=100)
    message = serializers.CharField(required=False, allow_blank=True)

    class Meta:
        model = Offer
        fields = ['price', 'eta_text', 'message']

class OfferSerializer(serializers.ModelSerializer):
    worker_id = serializers.IntegerField(source='worker.id', read_only=True)
    worker_name = serializers.CharField(source='worker.name', read_only=True)
    worker_phone = serializers.SerializerMethodField()
    worker_tier = serializers.CharField(source='worker.worker_profile.tier', read_only=True, default='new')
    worker_rating_avg = serializers.CharField(source='worker.worker_profile.rating_avg', read_only=True, default='0.00')
    worker_rating_count = serializers.IntegerField(source='worker.worker_profile.rating_count', read_only=True, default=0)
    worker_jobs_completed = serializers.IntegerField(source='worker.worker_profile.jobs_completed', read_only=True, default=0)
    worker_photo = serializers.SerializerMethodField()

    class Meta:
        model = Offer
        fields = [
            'id',
            'job_id',
            'worker_id',
            'worker_name',
            'worker_phone',
            'worker_photo',
            'worker_tier',
            'worker_rating_avg',
            'worker_rating_count',
            'worker_jobs_completed',
            'price',
            'eta_text',
            'message',
            'status',
            'created_at',
        ]

    def get_worker_photo(self, obj):
        profile = getattr(obj.worker, 'worker_profile', None)
        if profile and profile.profile_photo:
            request = self.context.get('request')
            if request:
                return request.build_absolute_uri(profile.profile_photo.url)
            return profile.profile_photo.url
        return None

    def get_worker_phone(self, obj):
        request = self.context.get('request')
        if not request or not request.user.is_authenticated:
            return None

        user = request.user
        # Expose phone only if this offer is accepted, or to the worker themselves or admin
        if user == obj.worker or user.is_staff or getattr(user, 'is_admin', False):
            return obj.worker.phone

        if obj.status == OfferStatus.ACCEPTED and obj.job.customer == user:
            return obj.worker.phone

        return None

class OfferMineSerializer(serializers.ModelSerializer):
    job_title = serializers.CharField(source='job.title', read_only=True)
    job_status = serializers.CharField(source='job.status', read_only=True)
    job_category = serializers.CharField(source='job.category.name', read_only=True)
    job_area = serializers.CharField(source='job.area.name', read_only=True)
    customer_name = serializers.CharField(source='job.customer.name', read_only=True)
    customer_phone = serializers.SerializerMethodField()

    class Meta:
        model = Offer
        fields = [
            'id',
            'job_id',
            'job_title',
            'job_status',
            'job_category',
            'job_area',
            'customer_name',
            'customer_phone',
            'price',
            'eta_text',
            'message',
            'status',
            'created_at',
        ]

    def get_customer_phone(self, obj):
        if obj.status == OfferStatus.ACCEPTED:
            return obj.job.customer.phone
        return None
