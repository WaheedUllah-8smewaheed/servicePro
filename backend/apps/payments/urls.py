from django.urls import path
from apps.payments.views import (
    DevPaymentApproveView,
    DevPaymentFailView,
    JobCashWorkerConfirmView,
    JobPayView,
    MyPaymentsListView,
    PaymentCancelView,
    PaymentDetailView,
    PaymentMethodsView,
    PaymentProofSubmitView,
    PlatformAccountListView,
)

urlpatterns = [
    path('payments/methods/', PaymentMethodsView.as_view(), name='payment-methods'),
    path(
        'payments/platform-accounts/',
        PlatformAccountListView.as_view(),
        name='payment-platform-accounts',
    ),
    path('payments/mine/', MyPaymentsListView.as_view(), name='payment-mine'),
    path('payments/<uuid:pk>/', PaymentDetailView.as_view(), name='payment-detail'),
    path(
        'payments/<uuid:pk>/submit-proof/',
        PaymentProofSubmitView.as_view(),
        name='payment-submit-proof',
    ),
    path(
        'payments/<uuid:pk>/cancel/',
        PaymentCancelView.as_view(),
        name='payment-cancel',
    ),
    path(
        'payments/<uuid:pk>/dev/approve/',
        DevPaymentApproveView.as_view(),
        name='payment-dev-approve',
    ),
    path(
        'payments/<uuid:pk>/dev/fail/',
        DevPaymentFailView.as_view(),
        name='payment-dev-fail',
    ),
    path('jobs/<int:job_id>/pay/', JobPayView.as_view(), name='job-pay'),
    path(
        'jobs/<int:job_id>/cash/worker-confirm/',
        JobCashWorkerConfirmView.as_view(),
        name='job-cash-worker-confirm',
    ),
]
