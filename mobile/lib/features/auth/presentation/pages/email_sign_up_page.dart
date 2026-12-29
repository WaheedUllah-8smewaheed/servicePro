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
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(context.l10n.authCreateAccountTitle),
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
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.l10n.authCreateAccountTitle,
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        context.l10n.authCreateAccountSubtitle,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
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
                        prefixIcon: Icon(
                          Icons.person_outline,
                          color: context.colorScheme.primary,
                        ),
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
                        textInputAction: TextInputAction.next,
                        enabled: !isLoading,
                        validator: (value) => Validators.password(
                          value,
                          requiredMessage: context.l10n.authPasswordRequired,
                          tooShortMessage: context.l10n.authPasswordTooShort,
                        ),
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: context.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _confirmPasswordController,
                        label: context.l10n.authConfirmPasswordLabel,
                        obscureText: true,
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
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: context.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DropdownButtonFormField<UserRole>(
                        initialValue: _selectedRole,
                        decoration: InputDecoration(
                          labelText: context.l10n.authSelectRole,
                          prefixIcon: Icon(
                            Icons.badge_outlined,
                            color: context.colorScheme.primary,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: UserRole.customer,
                            child: Text(context.l10n.roleCustomer),
                          ),
                          DropdownMenuItem(
                            value: UserRole.worker,
                            child: Text(context.l10n.roleWorker),
                          ),
                        ],
                        onChanged: isLoading
                            ? null
                            : (role) {
                                if (role != null) {
                                  setState(() => _selectedRole = role);
                                }
                              },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppButton(
                        text: context.l10n.authSignUpButton,
                        isLoading: isLoading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => context.go(RouteNames.authLogin),
                        child: Text(context.l10n.authAlreadyAccountPrompt),
                      ),
                    ],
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
