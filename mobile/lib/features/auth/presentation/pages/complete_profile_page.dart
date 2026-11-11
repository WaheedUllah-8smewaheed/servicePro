import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/validators.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/providers/auth_providers.dart';

class CompleteProfilePage extends ConsumerStatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  ConsumerState<CompleteProfilePage> createState() =>
      _CompleteProfilePageState();
}

class _CompleteProfilePageState extends ConsumerState<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  UserRole _selectedRole = UserRole.customer;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final result =
        await ref.read(authControllerProvider.notifier).completeProfile(
              name: _nameController.text.trim(),
              role: _selectedRole,
            );
    if (!mounted) return;

    switch (result) {
      case Success():
        // Router automatically navigates to role home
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
        title: Text(context.l10n.authRegisterTitle),
      ),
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
                    Text(
                      context.l10n.authRegisterTitle,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.authRegisterSubtitle,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      controller: _nameController,
                      label: context.l10n.authNameLabel,
                      hint: context.l10n.authNameHint,
                      enabled: !isLoading,
                      validator: (v) =>
                          Validators.required(v, context.l10n.authNameLabel),
                      prefixIcon: Icon(
                        Icons.person_outline,
                        size: AppIconSizes.md,
                        color: context.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      context.l10n.authSelectRole,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _RoleChoiceCard(
                      title: context.l10n.roleCustomer,
                      description: context.l10n.authRoleCustomerDesc,
                      icon: Icons.person_search_rounded,
                      selected: _selectedRole == UserRole.customer,
                      onTap: isLoading
                          ? null
                          : () =>
                              setState(() => _selectedRole = UserRole.customer),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _RoleChoiceCard(
                      title: context.l10n.roleWorker,
                      description: context.l10n.authRoleWorkerDesc,
                      icon: Icons.engineering_rounded,
                      selected: _selectedRole == UserRole.worker,
                      onTap: isLoading
                          ? null
                          : () =>
                              setState(() => _selectedRole = UserRole.worker),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      text: context.l10n.commonContinue,
                      isLoading: isLoading,
                      onPressed: _submit,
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

class _RoleChoiceCard extends StatelessWidget {
  const _RoleChoiceCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? context.colorScheme.primary : context.colorScheme.outline;
    final bgColor = selected
        ? context.colorScheme.primaryContainer.withValues(alpha: 0.35)
        : context.colorScheme.surface;

    return AppCard(
      onTap: onTap,
      borderColor: borderColor,
      backgroundColor: bgColor,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: selected
                  ? context.colorScheme.primary
                  : context.colorScheme.surfaceContainerHighest,
              borderRadius: AppRadius.roundedMd,
            ),
            child: Icon(
              icon,
              size: AppIconSizes.lg,
              color: selected
                  ? context.colorScheme.onPrimary
                  : context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: selected
                ? context.colorScheme.primary
                : context.colorScheme.onSurfaceVariant,
            size: AppIconSizes.md,
          ),
        ],
      ),
    );
  }
}
