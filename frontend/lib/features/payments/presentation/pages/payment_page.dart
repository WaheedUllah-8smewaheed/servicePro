import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/payments/domain/entities/payment_entity.dart';
import 'package:mobile/features/payments/presentation/providers/payments_providers.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key, required this.jobId});

  final int jobId;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  final _mobileController = TextEditingController();
  final _transactionController = TextEditingController();
  String? _selectedMethodCode;
  XFile? _proofImage;
  bool _isBusy = false;

  @override
  void dispose() {
    _mobileController.dispose();
    _transactionController.dispose();
    super.dispose();
  }

  Future<void> _startPayment(String method) async {
    final methods = ref.read(paymentMethodsProvider).valueOrNull ?? [];
    final selected = methods.where((item) => item.code == method).firstOrNull;
    final mobile = _mobileController.text.trim();
    if (selected?.type == 'wallet' && mobile.isEmpty) {
      context.showErrorSnackBar(context.l10n.paymentMobileRequired);
      return;
    }

    setState(() => _isBusy = true);
    final result = await ref.read(paymentsRepositoryProvider).initiatePayment(
          jobId: widget.jobId,
          method: method,
          payerMobile: selected?.type == 'wallet' ? mobile : '',
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    switch (result) {
      case Success():
        ref.invalidate(jobPaymentProvider(widget.jobId));
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _refreshPayment(PaymentEntity payment) async {
    setState(() => _isBusy = true);
    final result =
        await ref.read(paymentsRepositoryProvider).refreshPayment(payment.id);
    if (!mounted) return;
    setState(() => _isBusy = false);
    switch (result) {
      case Success():
        ref.invalidate(jobPaymentProvider(widget.jobId));
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _chooseProofImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      setState(() => _proofImage = image);
    }
  }

  Future<void> _submitProof(PaymentEntity payment) async {
    final transactionId = _transactionController.text.trim();
    if (_proofImage == null || transactionId.isEmpty) {
      context.showErrorSnackBar(context.l10n.paymentProofRequired);
      return;
    }

    setState(() => _isBusy = true);
    final result = await ref.read(paymentsRepositoryProvider).submitProof(
          paymentId: payment.id,
          proofImage: _proofImage!,
          transactionId: transactionId,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    switch (result) {
      case Success():
        ref.invalidate(jobPaymentProvider(widget.jobId));
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobAsync = ref.watch(jobDetailProvider(widget.jobId));
    final paymentAsync = ref.watch(jobPaymentProvider(widget.jobId));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.payments_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.paymentTitle),
          ],
        ),
      ),
      body: AmbientBackdrop(
        child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxWebWidth),
          child: jobAsync.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              message: error is Failure ? error.message : error.toString(),
              onRetry: () => ref.invalidate(jobDetailProvider(widget.jobId)),
            ),
            data: (job) => ListView(
              padding: context.pagePadding,
              children: [
                FadeSlideIn(
                  index: 0,
                  child: GradientHeroBanner(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassPill(
                          icon: Icons.shield_rounded,
                          label: context.l10n.paymentTitle,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          job.title,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: context.colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Text(
                              context.l10n.paymentAmount,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: context.colorScheme.onPrimary
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                            Text(
                              job.acceptedWorker == null
                                  ? '-'
                                  : Formatters.pkr(
                                      job.acceptedWorker!.agreedPrice,
                                    ),
                              style: AppTextStyles.headlineLarge.copyWith(
                                color: context.colorScheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        if (job.acceptedWorker != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${context.l10n.roleWorker}: ${job.acceptedWorker!.name}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: context.colorScheme.onPrimary
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FadeSlideIn(
                  index: 1,
                  child: paymentAsync.when(
                    loading: () => const LoadingView(),
                    error: (error, _) => ErrorView(
                      message:
                          error is Failure ? error.message : error.toString(),
                      onRetry: () =>
                          ref.invalidate(jobPaymentProvider(widget.jobId)),
                    ),
                    data: (payment) {
                      if (payment != null && !payment.isFailed) {
                        return _paymentStatusSection(payment);
                      }
                      if (job.status != JobStatus.accepted) {
                        return AppCard(
                          child: Text(context.l10n.paymentUnavailable),
                        );
                      }
                      return _checkoutSection(
                        failureReason: payment?.failureReason ?? '',
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _paymentStatusSection(PaymentEntity payment) {
    final l10n = context.l10n;
    final statusMessage = switch (payment.status) {
      'held' => l10n.paymentSecured,
      'released' => l10n.paymentReleased,
      'cash_pending' => l10n.paymentCashInstructions,
      'cash_collected' => l10n.paymentCashCollected,
      'awaiting_approval' => l10n.paymentAwaitingApproval,
      'awaiting_verification' => l10n.paymentAwaitingVerification,
      'refunded' => l10n.paymentRefunded,
      'initiated' => l10n.paymentWaiting,
      _ => payment.statusDisplay,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.paymentStatusTitle,
                style: AppTextStyles.titleMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                payment.statusDisplay,
                style: AppTextStyles.titleSmall.copyWith(
                  color: context.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                statusMessage,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _PaymentInfoRow(
                label: l10n.paymentReferenceLabel,
                value: payment.referenceCode,
              ),
              const SizedBox(height: AppSpacing.xs),
              _PaymentInfoRow(
                label: l10n.paymentWorkerPayoutLabel,
                value: Formatters.pkr(payment.workerPayout),
              ),
              if (payment.isCash) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  payment.cashCustomerConfirmed
                      ? l10n.paymentCashCustomerConfirmed
                      : l10n.paymentCashPending,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  payment.cashWorkerConfirmed
                      ? l10n.paymentCashWorkerConfirmed
                      : l10n.paymentCashWorkerWaiting,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (payment.method == 'bank_transfer' || payment.method == 'raast')
          _bankAccountSection(payment.method),
        if (payment.status == 'initiated' && payment.method != 'cash') ...[
          const SizedBox(height: AppSpacing.md),
          _proofSubmissionSection(payment),
        ],
        if (payment.needsRefresh) ...[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            text: l10n.paymentRefreshBtn,
            variant: AppButtonVariant.outline,
            isLoading: _isBusy,
            onPressed: () => _refreshPayment(payment),
          ),
        ],
      ],
    );
  }

  Widget _bankAccountSection(String method) {
    final accountsAsync = ref.watch(platformAccountsProvider(method));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: accountsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message: error is Failure ? error.message : error.toString(),
          onRetry: () => ref.invalidate(platformAccountsProvider(method)),
        ),
        data: (accounts) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: accounts
              .map(
                (account) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.paymentBankAccount,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(account.accountTitle),
                      if (account.bankName.isNotEmpty) Text(account.bankName),
                      SelectableText(account.accountIdentifier),
                      if (account.instructions.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(account.instructions),
                      ],
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _proofSubmissionSection(PaymentEntity payment) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.paymentProofHeading,
            style: AppTextStyles.titleSmall.copyWith(
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _transactionController,
            label: context.l10n.paymentTransferTxnIdLabel,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _isBusy ? null : _chooseProofImage,
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(
              _proofImage?.name ?? context.l10n.paymentChooseProofBtn,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            text: context.l10n.paymentSubmitProofBtn,
            isLoading: _isBusy,
            onPressed: () => _submitProof(payment),
          ),
        ],
      ),
    );
  }

  Widget _checkoutSection({required String failureReason}) {
    final methodsAsync = ref.watch(paymentMethodsProvider);
    final selectedCode = selectedCodeFor(methodsAsync);
    final selectedMethod = methodsAsync.valueOrNull
        ?.where((method) => method.code == selectedCode)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failureReason.isNotEmpty) ...[
          AppCard(
            borderColor: context.colorScheme.error,
            child: Text(
              '${context.l10n.paymentFailed}: $failureReason',
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.colorScheme.error,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.paymentSecureNote,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                context.l10n.paymentChooseMethod,
                style: AppTextStyles.titleSmall.copyWith(
                  color: context.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              methodsAsync.when(
                loading: () => const LoadingView(),
                error: (error, _) => ErrorView(
                  message: error is Failure ? error.message : error.toString(),
                  onRetry: () => ref.invalidate(paymentMethodsProvider),
                ),
                data: (methods) {
                  if (methods.isEmpty) {
                    return Text(context.l10n.paymentNoMethods);
                  }
                  final selectedCode = _selectedMethodCode != null &&
                          methods.any(
                            (method) => method.code == _selectedMethodCode,
                          )
                      ? _selectedMethodCode!
                      : methods.first.code;
                  return RadioGroup<String>(
                    groupValue: selectedCode,
                    onChanged: (value) {
                      if (!_isBusy) {
                        setState(() => _selectedMethodCode = value);
                      }
                    },
                    child: Column(
                      children: methods
                          .map(
                            (method) => RadioListTile<String>(
                              value: method.code,
                              contentPadding: EdgeInsets.zero,
                              title: Text(method.name),
                              subtitle: Text(method.helperText),
                            ),
                          )
                          .toList(),
                    ),
                  );
                },
              ),
              if (selectedMethod?.type == 'wallet') ...[
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _mobileController,
                  label: context.l10n.paymentMobileLabel,
                  keyboardType: TextInputType.phone,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                text: context.l10n.paymentInitiateBtn,
                isLoading: _isBusy,
                onPressed: selectedCode.isNotEmpty
                    ? () => _startPayment(selectedCode)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String selectedCodeFor(
    AsyncValue<List<PaymentMethodEntity>> methodsAsync,
  ) {
    final methods = methodsAsync.valueOrNull;
    if (methods == null || methods.isEmpty) return '';
    if (_selectedMethodCode != null &&
        methods.any((method) => method.code == _selectedMethodCode)) {
      return _selectedMethodCode!;
    }
    return methods.first.code;
  }
}

class _PaymentInfoRow extends StatelessWidget {
  const _PaymentInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
