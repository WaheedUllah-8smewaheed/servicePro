from rest_framework import permissions, status
from rest_framework.views import APIView
from rest_framework.response import Response
from drf_spectacular.utils import extend_schema

from apps.wallet.models import Wallet
from apps.wallet.serializers import WalletSerializer
from apps.accounts.permissions import IsWorker

class WalletView(APIView):
    """Worker retrieves their wallet balance and transaction ledger."""
    permission_classes = [permissions.IsAuthenticated, IsWorker]

    @extend_schema(
        responses={200: WalletSerializer},
        description="Retrieve worker wallet balance and transaction history."
    )
    def get(self, request):
        wallet, _ = Wallet.objects.get_or_create(worker=request.user)
        serializer = WalletSerializer(wallet)
        return Response({
            "success": True,
            "wallet": serializer.data
        }, status=status.HTTP_200_OK)
