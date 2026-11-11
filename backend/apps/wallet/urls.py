from django.urls import path
from apps.wallet.views import WalletView

urlpatterns = [
    path('wallet/', WalletView.as_view(), name='wallet-detail'),
]
