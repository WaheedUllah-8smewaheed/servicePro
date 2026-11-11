import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/storage/prefs.dart';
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
import 'package:mobile/features/home/presentation/pages/theme_demo_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    AuthState authState,
  ) async {
    final controller = TextEditingController(text: authState.name ?? '');
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.authNameLabel),
        content: Form(
          key: formKey,
          child: AppTextField(
            controller: controller,
            label: context.l10n.authNameLabel,
            hint: context.l10n.authNameHint,
            validator: (v) =>
                Validators.required(v, context.l10n.authNameLabel),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(controller.text.trim());
              }
            },
            child: Text(context.l10n.commonSave),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName == null || newName.isEmpty) return;

    final role = UserRole.fromString(authState.role ?? 'customer');
    final result = await ref
        .read(authControllerProvider.notifier)
        .completeProfile(name: newName, role: role);

    if (!context.mounted) return;
    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.commonSave);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.profileLogout),
        content: Text(context.l10n.profileLogoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              context.l10n.profileLogout,
              style: TextStyle(color: context.colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final currentLocale = ref.watch(localeProvider);
    final currentThemeMode = ref.watch(themeModeProvider);

    final roleLabel = authState.isWorker
        ? context.l10n.roleWorker
        : context.l10n.roleCustomer;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navProfile),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxWebWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 860;

              final profileHeaderCard = AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: AppSpacing.xxl,
                      backgroundColor: context.colorScheme.primaryContainer,
                      child: Icon(
                        authState.isWorker
                            ? Icons.engineering_rounded
                            : Icons.person_rounded,
                        size: AppIconSizes.lg,
                        color: context.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  authState.name ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleLarge.copyWith(
                                    color: context.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: AppIconSizes.sm,
                                  color: context.colorScheme.primary,
                                ),
                                tooltip: context.l10n.commonEdit,
                                onPressed: isLoading
                                    ? null
                                    : () => _editName(context, ref, authState),
                              ),
                            ],
                          ),
                          Text(
                            authState.phone ?? '',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: context.colorScheme.secondaryContainer,
                        borderRadius: AppRadius.roundedFull,
                      ),
                      child: Text(
                        roleLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: context.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );

              final workerLinksCard = authState.isWorker
                  ? AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.verified_user_outlined,
                              color: context.colorScheme.primary,
                            ),
                            title: Text(context.l10n.workerProfileTitle),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                context.push(RouteNames.workerVerification),
                          ),
                          if (authState.userId != null) ...[
                            Divider(
                                height: 1,
                                color: context.colorScheme.outlineVariant),
                            ListTile(
                              leading: Icon(
                                Icons.badge_outlined,
                                color: context.colorScheme.primary,
                              ),
                              title: Text(context.l10n.workerBadgeVerified),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () =>
                                  context.push('/workers/${authState.userId}'),
                            ),
                          ],
                        ],
                      ),
                    )
                  : null;

              final preferencesCard = AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.language_rounded,
                        color: context.colorScheme.primary,
                      ),
                      title: Text(context.l10n.profileLanguage),
                      trailing: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment<String>(value: 'en', label: Text('EN')),
                          ButtonSegment<String>(
                              value: 'ur', label: Text('اردو')),
                        ],
                        selected: {currentLocale.languageCode},
                        onSelectionChanged: (selection) {
                          final code = selection.first;
                          final locale = Locale(code);
                          ref
                              .read(preferencesServiceProvider)
                              .setLocale(locale);
                          ref.read(localeProvider.notifier).state = locale;
                        },
                      ),
                    ),
                    Divider(
                        height: 1, color: context.colorScheme.outlineVariant),
                    ListTile(
                      leading: Icon(
                        Icons.brightness_6_outlined,
                        color: context.colorScheme.primary,
                      ),
                      title: Text(context.l10n.profileTheme),
                      trailing: DropdownButton<ThemeMode>(
                        value: currentThemeMode,
                        underline: const SizedBox.shrink(),
                        items: [
                          DropdownMenuItem(
                            value: ThemeMode.system,
                            child: Text(context.l10n.profileThemeSystem),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.light,
                            child: Text(context.l10n.profileThemeLight),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.dark,
                            child: Text(context.l10n.profileThemeDark),
                          ),
                        ],
                        onChanged: (mode) {
                          if (mode == null) return;
                          ref
                              .read(preferencesServiceProvider)
                              .setThemeMode(mode);
                          ref.read(themeModeProvider.notifier).state = mode;
                        },
                      ),
                    ),
                  ],
                ),
              );

              final logoutBtn = AppButton(
                text: context.l10n.profileLogout,
                variant: AppButtonVariant.outline,
                isLoading: isLoading,
                icon: const Icon(Icons.logout_rounded, size: AppIconSizes.md),
                onPressed: () => _confirmLogout(context, ref),
              );

              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: isSplit
                    ? [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  profileHeaderCard,
                                  if (workerLinksCard != null) ...[
                                    const SizedBox(height: AppSpacing.xl),
                                    workerLinksCard,
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xl),
                            Expanded(
                              flex: 7,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  preferencesCard,
                                  const SizedBox(height: AppSpacing.xxl),
                                  logoutBtn,
                                ],
                              ),
                            ),
                          ],
                        ),
                      ]
                    : [
                        profileHeaderCard,
                        const SizedBox(height: AppSpacing.xl),
                        if (workerLinksCard != null) ...[
                          workerLinksCard,
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        preferencesCard,
                        const SizedBox(height: AppSpacing.xxl),
                        logoutBtn,
                      ],
              );
            },
          ),
        ),
      ),
    );
  }
}
