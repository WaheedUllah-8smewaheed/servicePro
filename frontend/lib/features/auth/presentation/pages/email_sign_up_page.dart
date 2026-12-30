import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_motion.dart';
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
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/providers/auth_providers.dart';

class EmailSignUpPage extends ConsumerStatefulWidget {
  const EmailSignUpPage({super.key});

  @override
  ConsumerState<EmailSignUpPage> createState() => _EmailSignUpPageState();
}

class _EmailSignUpPageState extends ConsumerState<EmailSignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  UserRole _selectedRole = UserRole.customer;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final result =
        await ref.read(authControllerProvider.notifier).signUpWithEmail(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
              role: _selectedRole,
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
      appBar: AppBar(
        leading: IconButton(
          onPressed: isLoading ? null : () => context.go(RouteNames.authLogin),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(context.l10n.authCreateAccountTitle),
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
                          Row(
                            children: [
                              const GradientIconBadge(
                                icon: Icons.person_add_alt_1_rounded,
                                size: 48,
                                iconSize: AppIconSizes.lg,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.authCreateAccountTitle,
                                      style: AppTextStyles.headlineMedium
                                          .copyWith(
                                        color: context.colorScheme.onSurface,
                                      ),
                                    ),
                                    Text(
                                      context.l10n.authCreateAccountSubtitle,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: context
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AppTextField(
                            controller: _nameController,
                            label: context.l10n.authNameLabel,
                            hint: context.l10n.authNameHint,
                            textInputAction: TextInputAction.next,
                            enabled: !isLoading,
                            validator: (value) => Validators.required(
                              value,
                              context.l10n.authNameLabel,
                            ),
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          const SizedBox(height: AppSpacing.lg),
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
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            controller: _passwordController,
                            label: context.l10n.authPasswordLabel,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            enabled: !isLoading,
                            validator: (value) => Validators.password(
                              value,
                              requiredMessage:
                                  context.l10n.authPasswordRequired,
                              tooShortMessage:
                                  context.l10n.authPasswordTooShort,
                            ),
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            controller: _confirmPasswordController,
                            label: context.l10n.authConfirmPasswordLabel,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            enabled: !isLoading,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return context.l10n.authPasswordRequired;
                              }
                              if (value != _passwordController.text) {
                                return context.l10n.authConfirmPasswordMismatch;
                              }
                              return null;
                            },
                            prefixIcon: const Icon(Icons.lock_outline),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            context.l10n.authSelectRole,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: _RoleChipTile(
                                  icon: Icons.person_search_rounded,
                                  label: context.l10n.roleCustomer,
                                  selected: _selectedRole == UserRole.customer,
                                  enabled: !isLoading,
                                  onTap: () => setState(
                                    () => _selectedRole = UserRole.customer,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: _RoleChipTile(
                                  icon: Icons.engineering_rounded,
                                  label: context.l10n.roleWorker,
                                  selected: _selectedRole == UserRole.worker,
                                  enabled: !isLoading,
                                  onTap: () => setState(
                                    () => _selectedRole = UserRole.worker,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AppButton(
                            text: context.l10n.authSignUpButton,
                            isLoading: isLoading,
                            icon: const Icon(Icons.rocket_launch_rounded),
                            onPressed: _submit,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppButton(
                            text: context.l10n.authAlreadyAccountPrompt,
                            variant: AppButtonVariant.text,
                            onPressed: isLoading
                                ? null
                                : () => context.go(RouteNames.authLogin),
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

class _RoleChipTile extends StatelessWidget {
  const _RoleChipTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final duration = AppMotion.duration(context, AppMotion.fast);

    return InteractiveScale(
      onTap: enabled ? onTap : null,
      enabled: enabled,
      hoverScale: 1.02,
      pressScale: 0.97,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: AppRadius.roundedLg,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.standard,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            gradient: selected ? appColors.primaryGradient : null,
            color: selected
                ? null
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: AppRadius.roundedLg,
            border: Border.all(
              color: selected ? colorScheme.primary : appColors.border,
            ),
            boxShadow: selected ? appColors.primaryGlow : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: AppIconSizes.md,
                color: selected ? colorScheme.onPrimary : colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
