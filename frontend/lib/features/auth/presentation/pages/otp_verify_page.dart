import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/features/auth/presentation/providers/auth_providers.dart';

class OtpVerifyPage extends ConsumerStatefulWidget {
  const OtpVerifyPage({
    super.key,
    required this.phone,
    this.devOtp,
  });

  final String phone;
  final String? devOtp;

  @override
  ConsumerState<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends ConsumerState<OtpVerifyPage> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.devOtp != null && widget.devOtp!.isNotEmpty) {
      _otpController.text = widget.devOtp!;
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final result = await ref.read(authControllerProvider.notifier).verifyOtp(
          phone: widget.phone,
          code: _otpController.text.trim(),
        );
    if (!mounted) return;

    switch (result) {
      case Success():
        // Router guard automatically redirects based on needsOnboarding & role
        break;
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _resend() async {
    final result = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(widget.phone);
    if (!mounted) return;
    switch (result) {
      case Success(:final data):
        if (data != null && data.isNotEmpty) {
          _otpController.text = data;
        }
        context.showSuccessSnackBar(context.l10n.authSendOtp);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.authVerifyTitle),
      ),
      body: AmbientBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: context.pagePadding,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Form(
                  key: _formKey,
                  child: FadeSlideIn(
                    index: 0,
                    child: AppCard(
                      padding: context.pagePadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(
                            child: GradientIconBadge(
                              icon: Icons.verified_user_rounded,
                              size: 64,
                              iconSize: AppIconSizes.xl,
                              borderRadius: AppRadius.roundedXl,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            context.l10n.authVerifyTitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.headlineMedium.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            context.l10n.authVerifySubtitle(widget.phone),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AppTextField(
                            controller: _otpController,
                            label: context.l10n.authVerifyTitle,
                            hint: context.l10n.authOtpHint,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            validator: Validators.otp,
                            enabled: !isLoading,
                            prefixIcon: const Icon(Icons.lock_outline),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AppButton(
                            text: context.l10n.authVerify,
                            isLoading: isLoading,
                            icon: const Icon(Icons.check_circle_outline),
                            onPressed: _submit,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppButton(
                            text: context.l10n.authResendOtp,
                            variant: AppButtonVariant.text,
                            onPressed: isLoading ? null : _resend,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
