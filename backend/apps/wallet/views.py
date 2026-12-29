from django.db import IntegrityError, transaction
from rest_framework.exceptions import ValidationError
from rest_framework import permissions, status
from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView
from drf_spectacular.utils import extend_schema

from apps.wallet.models import Wallet
from apps.wallet.serializers import (
    WalletSerializer,
    WalletTopUpCreateSerializer,
    WalletTopUpRequestSerializer,
)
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


class WalletTopUpListCreateView(APIView):
    """Worker submits and tracks manual transfer proofs for wallet credits."""
    permission_classes = [permissions.IsAuthenticated, IsWorker]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    @extend_schema(
        responses={200: WalletTopUpRequestSerializer(many=True)},
        description='List the authenticated worker’s wallet top-up requests.',
    )
    def get(self, request):
        wallet, _ = Wallet.objects.get_or_create(worker=request.user)
        requests = wallet.top_up_requests.select_related('platform_account')
        serializer = WalletTopUpRequestSerializer(
            requests,
            many=True,
            context={'request': request},
        )
        return Response(
            {'success': True, 'requests': serializer.data},
            status=status.HTTP_200_OK,
        )

    @extend_schema(
        request=WalletTopUpCreateSerializer,
        responses={201: WalletTopUpRequestSerializer},
        description='Submit a custom wallet top-up amount with bank/Raast proof.',
    )
    def post(self, request):
        wallet, _ = Wallet.objects.get_or_create(worker=request.user)
        serializer = WalletTopUpCreateSerializer(
            data=request.data,
            context={'wallet': wallet},
        )
        serializer.is_valid(raise_exception=True)
        try:
            with transaction.atomic():
                topup = serializer.save()
        except IntegrityError as exception:
            cause = exception.__cause__
            constraint_name = getattr(
                getattr(cause, 'diag', None),
                'constraint_name',
                '',
            )
            if constraint_name == 'wallet_topup_account_txn_unique':
                raise ValidationError({
                    'submitted_txn_id': 'This transfer has already been submitted.',
                }) from exception
            raise

        return Response(
            {
                'success': True,
                'message': 'Top-up request submitted for review.',
                'request': WalletTopUpRequestSerializer(
                    topup,
                    context={'request': request},
                ).data,
            },
            status=status.HTTP_201_CREATED,
        )
