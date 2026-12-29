from django.urls import path
from apps.wallet.views import WalletTopUpListCreateView, WalletView

urlpatterns = [
    path('wallet/', WalletView.as_view(), name='wallet-detail'),
    path('wallet/top-ups/', WalletTopUpListCreateView.as_view(), name='wallet-top-ups'),
]
