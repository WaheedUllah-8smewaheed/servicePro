from django.urls import path
from apps.jobs.views import (
    JobCreateView,
    CustomerJobsView,
    WorkerJobFeedView,
    JobDetailView,
    JobCancelView,
    JobStartView,
    JobCompleteView,
)

urlpatterns = [
    path('jobs/', JobCreateView.as_view(), name='job-create'),
    path('jobs/mine/', CustomerJobsView.as_view(), name='job-mine'),
    path('jobs/feed/', WorkerJobFeedView.as_view(), name='job-feed'),
    path('jobs/<int:pk>/', JobDetailView.as_view(), name='job-detail'),
    path('jobs/<int:pk>/cancel/', JobCancelView.as_view(), name='job-cancel'),
    path('jobs/<int:pk>/start/', JobStartView.as_view(), name='job-start'),
    path('jobs/<int:pk>/complete/', JobCompleteView.as_view(), name='job-complete'),
]
