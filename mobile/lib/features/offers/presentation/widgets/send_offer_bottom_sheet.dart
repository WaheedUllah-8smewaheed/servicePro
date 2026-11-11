import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/offers/presentation/providers/offers_providers.dart';

class SendOfferBottomSheet extends ConsumerStatefulWidget {
  const SendOfferBottomSheet({
    super.key,
    required this.jobId,
  });

  final int jobId;

  @override
  ConsumerState<SendOfferBottomSheet> createState() =>
      _SendOfferBottomSheetState();
}

class _SendOfferBottomSheetState extends ConsumerState<SendOfferBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _etaController = TextEditingController();
  final _messageController = TextEditingController();

  String? _inlineError;
  bool _insufficientCredits = false;

  @override
  void dispose() {
    _priceController.dispose();
    _etaController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _inlineError = null;
      _insufficientCredits = false;
    });

    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final result =
        await ref.read(offerActionsControllerProvider.notifier).submitOffer(
              jobId: widget.jobId,
              price: price,
              etaText: _etaController.text.trim(),
              message: _messageController.text.trim(),
            );

    if (!mounted) return;

    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.offerSubmittedSuccess);
        Navigator.of(context).pop(true);
      case Error(:final failure):
        setState(() {
          _inlineError = failure.message;
          _insufficientCredits = failure is InsufficientCreditsFailure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(offerActionsControllerProvider).isLoading;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.offerSendTitle,
                        style: AppTextStyles.titleLarge.copyWith(
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  if (_inlineError != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      borderColor: context.colorScheme.error,
                      backgroundColor:
                          context.colorScheme.error.withValues(alpha: 0.08),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _inlineError!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: context.colorScheme.error,
                            ),
                          ),
                          if (_insufficientCredits) ...[
                            const SizedBox(height: AppSpacing.sm),
                            AppButton(
                              text: context.l10n.navWallet,
                              variant: AppButtonVariant.outline,
                              onPressed: () {
                                Navigator.of(context).pop();
                                context.go(RouteNames.workerWallet);
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _priceController,
                    label: context.l10n.offerPriceLabel,
                    hint: context.l10n.offerPriceHint,
                    keyboardType: TextInputType.number,
                    enabled: !isSubmitting,
                    validator: (v) =>
                        Validators.price(v, context.l10n.offerPriceLabel),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _etaController,
                    label: context.l10n.offerEtaLabel,
                    hint: context.l10n.offerEtaHint,
                    enabled: !isSubmitting,
                    validator: (v) =>
                        Validators.required(v, context.l10n.offerEtaLabel),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _messageController,
                    label:
                        '${context.l10n.offerMessageLabel} (${context.l10n.commonOptional})',
                    hint: context.l10n.offerMessageHint,
                    maxLines: 3,
                    minLines: 2,
                    enabled: !isSubmitting,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    text: context.l10n.offerSubmitBtn,
                    variant: AppButtonVariant.secondary,
                    isLoading: isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
