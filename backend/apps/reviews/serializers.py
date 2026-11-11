from rest_framework import serializers
from apps.reviews.models import Review

class ReviewCreateSerializer(serializers.ModelSerializer):
    rating = serializers.IntegerField(min_value=1, max_value=5)
    comment = serializers.CharField(required=False, allow_blank=True)

    class Meta:
        model = Review
        fields = ['rating', 'comment']

class ReviewSerializer(serializers.ModelSerializer):
    reviewer_name = serializers.CharField(source='reviewer.name', read_only=True)
    worker_name = serializers.CharField(source='worker.name', read_only=True)

    class Meta:
        model = Review
        fields = [
            'id',
            'job_id',
            'reviewer_name',
            'worker_name',
            'rating',
            'comment',
            'created_at',
        ]
