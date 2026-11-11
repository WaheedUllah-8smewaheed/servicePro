from django.urls import path
from apps.reviews.views import JobReviewCreateView

urlpatterns = [
    path('jobs/<int:job_id>/review/', JobReviewCreateView.as_view(), name='job-review-create'),
]
