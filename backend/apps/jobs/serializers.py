from rest_framework import serializers
from apps.jobs.models import Job, JobImage, JobStatus
from apps.workers.serializers import CategorySerializer, AreaSerializer
from apps.workers.models import VerificationStatus
from apps.core.validators import validate_image_file

class JobImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = JobImage
        fields = ['id', 'image', 'uploaded_at']

class JobCreateSerializer(serializers.ModelSerializer):
    images = serializers.ListField(
        child=serializers.ImageField(validators=[validate_image_file]),
        write_only=True,
        required=False,
        max_length=5
    )

    class Meta:
        model = Job
        fields = [
            'id',
            'category',
            'area',
            'title',
            'description',
            'address_text',
            'preferred_time',
            'budget_min',
            'budget_max',
            'images',
        ]

    def validate_images(self, value):
        if len(value) > 5:
            raise serializers.ValidationError("A maximum of 5 images can be uploaded per job.")
        return value

    def create(self, validated_data):
        images_data = validated_data.pop('images', [])
        customer = self.context['request'].user
        job = Job.objects.create(customer=customer, **validated_data)

        for img in images_data:
            JobImage.objects.create(job=job, image=img)

        return job

class JobSerializer(serializers.ModelSerializer):
    """
    Job representation serializer with privacy-safe phone disclosure.
    Workers only see customer phone after their offer is accepted.
    """
    category = CategorySerializer(read_only=True)
    area = AreaSerializer(read_only=True)
    images = JobImageSerializer(many=True, read_only=True)
    offers_count = serializers.SerializerMethodField()
    customer_name = serializers.CharField(source='customer.name', read_only=True)
    customer_phone = serializers.SerializerMethodField()
    accepted_worker = serializers.SerializerMethodField()
    review = serializers.SerializerMethodField()

    class Meta:
        model = Job
        fields = [
            'id',
            'customer_name',
            'customer_phone',
            'category',
            'area',
            'title',
            'description',
            'address_text',
            'preferred_time',
            'budget_min',
            'budget_max',
            'status',
            'offers_count',
            'accepted_offer_id',
            'accepted_worker',
            'review',
            'images',
            'created_at',
            'updated_at',
            'completed_at',
        ]

    def get_review(self, obj):
        from apps.reviews.models import Review
        rev = Review.objects.filter(job_id=obj.id).first()
        if not rev:
            return None
        return {
            'id': rev.id,
            'rating': rev.rating,
            'comment': rev.comment,
            'created_at': rev.created_at,
        }

    def get_offers_count(self, obj):
        return obj.offers.filter(
            worker__worker_profile__verification_status=VerificationStatus.VERIFIED,
        ).count()

    def get_customer_phone(self, obj):
        request = self.context.get('request')
        if not request or not request.user.is_authenticated:
            return None

        user = request.user
        # Customer owner or admin can always see
        if user == obj.customer or user.is_staff or getattr(user, 'is_admin', False):
            return obj.customer.phone

        # Worker can only see if job has accepted offer and this worker is the accepted worker
        if obj.accepted_offer_id and obj.accepted_offer and obj.accepted_offer.worker_id == user.id:
            return obj.customer.phone

        return None

    def get_accepted_worker(self, obj):
        if not obj.accepted_offer_id or not obj.accepted_offer:
            return None

        offer = obj.accepted_offer
        worker_user = offer.worker
        request = self.context.get('request')
        user = request.user if request else None

        # Expose phone only to job owner, the accepted worker, or admin
        can_see_phone = False
        if user and user.is_authenticated:
            if user == obj.customer or user == worker_user or user.is_staff or getattr(user, 'is_admin', False):
                can_see_phone = True

        profile = getattr(worker_user, 'worker_profile', None)

        return {
            'worker_id': worker_user.id,
            'name': worker_user.name,
            'phone': worker_user.phone if can_see_phone else None,
            'tier': profile.tier if profile else 'new',
            'rating_avg': str(profile.rating_avg) if profile else '0.00',
            'rating_count': profile.rating_count if profile else 0,
            'agreed_price': str(offer.price),
            'eta_text': offer.eta_text,
        }
