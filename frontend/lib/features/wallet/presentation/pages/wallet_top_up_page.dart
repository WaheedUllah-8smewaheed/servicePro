import 'dart:io';

import 'package:flutter/foundation.dart';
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
import 'package:mobile/core/widgets/section_header.dart';
import 'package:mobile/features/wallet/domain/entities/wallet_entity.dart';
import 'package:mobile/features/wallet/presentation/providers/wallet_providers.dart';

class WalletTopUpPage extends ConsumerStatefulWidget {
  const WalletTopUpPage({super.key});

  @override
  ConsumerState<WalletTopUpPage> createState() => _WalletTopUpPageState();
}

class _WalletTopUpPageState extends ConsumerState<WalletTopUpPage> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _transactionIdController = TextEditingController();
  WalletTopUpAccountEntity? _selectedAccount;
  XFile? _proofImage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _transactionIdController.dispose();
    super.dispose();
  }

  Future<void> _chooseProofImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      setState(() => _proofImage = image);
    }
  }

  Future<void> _submitTopUp() async {
    final account = _selectedAccount;
    final amount = double.tryParse(_amountController.text.trim());
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (account == null || amount == null || _proofImage == null) {
      context.showErrorSnackBar(context.l10n.walletTopUpProofRequired);
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await ref.read(walletRepositoryProvider).submitTopUp(
          account: account,
          amount: amount,
          transactionId: _transactionIdController.text.trim(),
          proofImage: _proofImage!,
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    switch (result) {
      case Success():
        _amountController.clear();
        _transactionIdController.clear();
        setState(() {
          _formKey = GlobalKey<FormState>();
          _selectedAccount = null;
          _proofImage = null;
        });
        ref.invalidate(walletTopUpRequestsProvider);
        ref.invalidate(walletControllerProvider);
        context.showSuccessSnackBar(context.l10n.walletTopUpSubmitted);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(walletTopUpAccountsProvider);
    final requestsAsync = ref.watch(walletTopUpRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.walletTopUpTitle)),
      body: AmbientBackdrop(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxWebWidth),
            child: ListView(
              padding: context.pagePadding,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.l10n.walletTopUpInstructions,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      accountsAsync.when(
                        loading: () => const LoadingView(),
                        error: (error, _) => ErrorView(
                          message: error is Failure
                              ? error.message
                              : error.toString(),
                          onRetry: () =>
                              ref.invalidate(walletTopUpAccountsProvider),
                        ),
                        data: _buildTopUpForm,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(title: context.l10n.walletTopUpHistory),
                const SizedBox(height: AppSpacing.md),
                requestsAsync.when(
                  loading: () => const LoadingView(),
                  error: (error, _) => ErrorView(
                    message:
                        error is Failure ? error.message : error.toString(),
                    onRetry: () => ref.invalidate(walletTopUpRequestsProvider),
                  ),
                  data: _buildRequestHistory,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopUpForm(List<WalletTopUpAccountEntity> accounts) {
    if (accounts.isEmpty) {
      return Text(
        context.l10n.walletTopUpNoAccounts,
        style: AppTextStyles.bodyMedium.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<WalletTopUpAccountEntity>(
            initialValue: _selectedAccount,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: context.l10n.walletTopUpAccount,
            ),
            items: accounts
                .map(
                  (account) => DropdownMenuItem(
                    value: account,
                    child: Text(
                      '${account.methodDisplay} · ${account.accountTitle}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: _isSubmitting
                ? null
                : (account) => setState(() => _selectedAccount = account),
            validator: (account) =>
                account == null ? context.l10n.commonRequired : null,
          ),
          if (_selectedAccount case final account?) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.walletTopUpAccountInfo,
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
          ],
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _amountController,
            label: context.l10n.walletTopUpAmount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              final amount = double.tryParse(value?.trim() ?? '');
              if (amount == null || amount <= 0) {
                return context.l10n.walletTopUpAmountInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _transactionIdController,
            label: context.l10n.walletTopUpTxnIdLabel,
            validator: (value) => value == null || value.trim().isEmpty
                ? context.l10n.walletTopUpTxnRequired
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : _chooseProofImage,
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(
              _proofImage?.name ?? context.l10n.walletTopUpChooseProof,
            ),
          ),
          if (_proofImage case final image?) ...[
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadius.roundedMd,
              child: SizedBox(
                height: 180,
                child: kIsWeb
                    ? Image.network(image.path, fit: BoxFit.contain)
                    : Image.file(File(image.path), fit: BoxFit.contain),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            text: context.l10n.walletTopUpSubmit,
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submitTopUp,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestHistory(List<WalletTopUpRequestEntity> requests) {
    if (requests.isEmpty) {
      return AppCard(
        child: Text(
          context.l10n.walletTopUpNoRequests,
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      children: requests
          .map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${request.amount.toStringAsFixed(2)} · ${request.methodDisplay}',
                            style: AppTextStyles.titleSmall.copyWith(
                              color: context.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Chip(label: Text(_statusLabel(request.status))),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${request.accountTitle} · ${request.accountIdentifier}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${context.l10n.walletTopUpTxnIdLabel}: ${request.submittedTxnId}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      Formatters.dateTime(request.createdAt),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (request.reviewNote.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${context.l10n.walletTopUpReviewNote}: ${request.reviewNote}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  String _statusLabel(String status) => switch (status) {
        'pending' => context.l10n.walletTopUpPending,
        'approved' => context.l10n.walletTopUpApproved,
        'rejected' => context.l10n.walletTopUpRejected,
        _ => status,
      };
}
