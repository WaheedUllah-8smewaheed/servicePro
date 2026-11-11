from django.urls import path
from apps.workers.views import (
    CategoryListView,
    AreaListView,
    WorkerProfileMeView,
    WorkerPublicDetailView,
)

urlpatterns = [
    path('categories/', CategoryListView.as_view(), name='category-list'),
    path('areas/', AreaListView.as_view(), name='area-list'),
    path('workers/me/profile/', WorkerProfileMeView.as_view(), name='worker-profile-me'),
    path('workers/<int:pk>/', WorkerPublicDetailView.as_view(), name='worker-public-detail'),
]
