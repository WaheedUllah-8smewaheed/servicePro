from django.urls import path
from apps.offers.views import (
    JobOffersListCreateView,
    OfferAcceptView,
    OfferWithdrawView,
    WorkerMyOffersView,
)

urlpatterns = [
    path('jobs/<int:job_id>/offers/', JobOffersListCreateView.as_view(), name='job-offers'),
    path('offers/<int:pk>/accept/', OfferAcceptView.as_view(), name='offer-accept'),
    path('offers/<int:pk>/withdraw/', OfferWithdrawView.as_view(), name='offer-withdraw'),
    path('offers/mine/', WorkerMyOffersView.as_view(), name='offers-mine'),
]
