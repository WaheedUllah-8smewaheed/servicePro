import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'package:mobile/features/auth/presentation/providers/auth_providers.dart';

class EmailLoginPage extends ConsumerStatefulWidget {
  const EmailLoginPage({super.key});

  @override
  ConsumerState<EmailLoginPage> createState() => _EmailLoginPageState();
}

class _EmailLoginPageState extends ConsumerState<EmailLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final result =
        await ref.read(authControllerProvider.notifier).loginWithEmail(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
    if (!mounted) return;
    switch (result) {
      case Success():
        break;
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _KasibMark(),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      context.l10n.authEmailSignInTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: context.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.authLoginWithEmailSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxxl),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppTextField(
                            controller: _emailController,
                            label: context.l10n.authEmailLabel,
                            hint: 'name@example.com',
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            enabled: !isLoading,
                            validator: (value) => Validators.email(
                              value,
                              requiredMessage: context.l10n.authEmailRequired,
                              invalidMessage: context.l10n.authEmailInvalid,
                            ),
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              color: context.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            controller: _passwordController,
                            label: context.l10n.authPasswordLabel,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            enabled: !isLoading,
                            validator: (value) => value == null || value.isEmpty
                                ? context.l10n.authPasswordRequired
                                : null,
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: context.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AppButton(
                            text: context.l10n.authSignInButton,
                            isLoading: isLoading,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () => context.go(RouteNames.authSignUp),
                      child: Text(context.l10n.authNoAccountPrompt),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KasibMark extends StatelessWidget {
  const _KasibMark();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          color: context.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(
          Icons.home_repair_service_rounded,
          size: AppIconSizes.xl,
          color: context.colorScheme.primary,
        ),
      ),
    );
  }
}
