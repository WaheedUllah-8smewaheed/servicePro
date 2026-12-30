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
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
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
  bool _obscurePassword = true;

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
      body: AmbientBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: context.pagePadding,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 780;

                    final formColumn = Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isWide) ...[
                            const FadeSlideIn(
                              index: 0,
                              child: Center(
                                child: GradientIconBadge(
                                  icon: Icons.home_repair_service_rounded,
                                  size: 76,
                                  iconSize: AppIconSizes.xl,
                                  borderRadius: AppRadius.roundedXxl,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                          FadeSlideIn(
                            index: 1,
                            child: Text(
                              context.l10n.authEmailSignInTitle,
                              textAlign:
                                  isWide ? TextAlign.start : TextAlign.center,
                              style: AppTextStyles.headlineLarge.copyWith(
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          FadeSlideIn(
                            index: 2,
                            child: Text(
                              context.l10n.authLoginWithEmailSubtitle,
                              textAlign:
                                  isWide ? TextAlign.start : TextAlign.center,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          FadeSlideIn(
                            index: 3,
                            child: AppCard(
                              padding: context.pagePadding,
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
                                      requiredMessage:
                                          context.l10n.authEmailRequired,
                                      invalidMessage:
                                          context.l10n.authEmailInvalid,
                                    ),
                                    prefixIcon:
                                        const Icon(Icons.email_outlined),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    controller: _passwordController,
                                    label: context.l10n.authPasswordLabel,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    enabled: !isLoading,
                                    validator: (value) =>
                                        value == null || value.isEmpty
                                            ? context.l10n.authPasswordRequired
                                            : null,
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  AppButton(
                                    text: context.l10n.authSignInButton,
                                    isLoading: isLoading,
                                    icon: const Icon(Icons.login_rounded),
                                    onPressed: _submit,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FadeSlideIn(
                            index: 4,
                            child: AppButton(
                              text: context.l10n.authNoAccountPrompt,
                              variant: AppButtonVariant.text,
                              onPressed: isLoading
                                  ? null
                                  : () => context.go(RouteNames.authSignUp),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (!isWide) {
                      return ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.maxContentWidth,
                        ),
                        child: formColumn,
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 5,
                          child: FadeSlideIn(
                            index: 0,
                            child: _AuthBrandHero(
                              title: context.l10n.appName,
                              subtitle: context.l10n.tagline,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xxxl),
                        Expanded(flex: 6, child: formColumn),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthBrandHero extends StatelessWidget {
  const _AuthBrandHero({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.colorScheme.onPrimary;
    return GradientHeroBanner(
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: onPrimary.withValues(alpha: 0.18),
              borderRadius: AppRadius.roundedXl,
              border: Border.all(color: onPrimary.withValues(alpha: 0.3)),
            ),
            child: Icon(
              Icons.home_repair_service_rounded,
              size: 32,
              color: onPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            title,
            style: AppTextStyles.displayLarge.copyWith(color: onPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
            style: AppTextStyles.bodyLarge.copyWith(
              color: onPrimary.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              GlassPill(
                icon: Icons.verified_user_rounded,
                label: 'Verified Pros',
              ),
              GlassPill(
                icon: Icons.gavel_rounded,
                label: 'Fair Bidding',
              ),
              GlassPill(
                icon: Icons.shield_rounded,
                label: 'Secure Pay',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
