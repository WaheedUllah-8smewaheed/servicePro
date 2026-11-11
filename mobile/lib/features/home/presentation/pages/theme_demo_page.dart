import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/storage/prefs.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/phone_field.dart';
import 'package:mobile/core/widgets/rating_stars.dart';
import 'package:mobile/core/widgets/section_header.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:shimmer/shimmer.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  final prefs = ref.watch(preferencesServiceProvider);
  return prefs.getThemeMode();
});

final localeProvider = StateProvider<Locale>((ref) {
  final prefs = ref.watch(preferencesServiceProvider);
  return prefs.getLocale() ?? const Locale('en');
});

class ThemeDemoPage extends ConsumerStatefulWidget {
  const ThemeDemoPage({super.key});

  @override
  ConsumerState<ThemeDemoPage> createState() => _ThemeDemoPageState();
}

class _ThemeDemoPageState extends ConsumerState<ThemeDemoPage> {
  final _phoneController = TextEditingController(text: '03001234567');
  final _textController = TextEditingController(text: 'Fix bathroom faucet');
  double _interactiveRating = 4.0;
  bool _isLoading = false;
  bool _gradientPressed = false;
  bool _gradientSuccess = false;
  int _activeStep = 2;
  int _motionReplayKey = 0;

  @override
  void dispose() {
    _phoneController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _triggerGradientDemo() async {
    if (_gradientSuccess) return;
    unawaited(HapticFeedback.lightImpact());
    setState(() => _gradientSuccess = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) {
      setState(() => _gradientSuccess = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentThemeMode = ref.watch(themeModeProvider);
    final currentLocale = ref.watch(localeProvider);
    final appColors = context.appColors;
    final reduceMotion = AppMotion.shouldReduceMotion(context);
    final isDark = context.isDarkMode;

    final categoryItems = [
      ('plumber', 'Plumber', Icons.plumbing_rounded),
      ('electrician', 'Electrician', Icons.electrical_services_rounded),
      ('ac-technician', 'AC Tech', Icons.ac_unit_rounded),
      ('cleaner', 'Cleaner', Icons.cleaning_services_rounded),
      ('carpenter', 'Carpenter', Icons.carpenter_rounded),
      ('painter', 'Painter', Icons.format_paint_rounded),
    ];

    final statusSteps = [
      'Posted',
      'Offers',
      'Accepted',
      'In Progress',
      'Completed',
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Curved Gradient Header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: appColors.heroGradient,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.xxxl),
                ),
                boxShadow: appColors.primaryGlow,
              ),
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + AppSpacing.md,
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxWebWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              gradient: appColors.glassGradient,
                              borderRadius: AppRadius.roundedLg,
                              border: Border.all(color: appColors.glassBorder),
                            ),
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              color: context.colorScheme.onPrimary,
                              size: AppIconSizes.lg,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.appName,
                                  style: AppTextStyles.headlineMedium.copyWith(
                                    color: context.colorScheme.onPrimary,
                                  ),
                                ),
                                Text(
                                  'Design System Preview • 2.0',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: context.colorScheme.onPrimary
                                        .withValues(alpha: 0.88),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              currentLocale.languageCode == 'ur'
                                  ? Icons.language_rounded
                                  : Icons.translate_rounded,
                              color: context.colorScheme.onPrimary,
                            ),
                            tooltip: context.l10n.profileLanguage,
                            onPressed: () {
                              final nextLocale =
                                  currentLocale.languageCode == 'en'
                                      ? const Locale('ur')
                                      : const Locale('en');
                              ref
                                  .read(preferencesServiceProvider)
                                  .setLocale(nextLocale);
                              ref.read(localeProvider.notifier).state =
                                  nextLocale;
                            },
                          ),
                          IconButton(
                            icon: Icon(
                              currentThemeMode == ThemeMode.dark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              color: context.colorScheme.onPrimary,
                            ),
                            tooltip: context.l10n.profileTheme,
                            onPressed: () {
                              final nextMode =
                                  currentThemeMode == ThemeMode.dark
                                      ? ThemeMode.light
                                      : ThemeMode.dark;
                              ref
                                  .read(preferencesServiceProvider)
                                  .setThemeMode(nextMode);
                              ref.read(themeModeProvider.notifier).state =
                                  nextMode;
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Glassmorphism Hero Card
                      ClipRRect(
                        borderRadius: AppRadius.roundedXl,
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              gradient: appColors.glassGradient,
                              borderRadius: AppRadius.roundedXl,
                              border: Border.all(
                                color: appColors.glassBorder,
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      color: isDark
                                          ? context.colorScheme.onPrimary
                                          : context.colorScheme.primary,
                                      size: AppIconSizes.md,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      'Glassmorphic Hero Card',
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: isDark
                                            ? context.colorScheme.onPrimary
                                            : context.colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  context.l10n.homePostJobBannerSubtitle,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: isDark
                                        ? context.colorScheme.onPrimary
                                            .withValues(alpha: 0.9)
                                        : context.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main Showcase Body
          SliverToBoxAdapter(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxWebWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Color Palette Swatches
                      const SectionHeader(
                        title: 'Brand & Semantic Colors',
                        actionLabel: 'AppColors',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _ColorSwatchChip(
                            label: 'Primary',
                            color: context.colorScheme.primary,
                            textColor: context.colorScheme.onPrimary,
                          ),
                          _ColorSwatchChip(
                            label: 'Accent',
                            color: context.colorScheme.secondary,
                            textColor: context.colorScheme.onSecondary,
                          ),
                          _ColorSwatchChip(
                            label: 'Success',
                            color: appColors.success,
                            textColor: context.colorScheme.onPrimary,
                          ),
                          _ColorSwatchChip(
                            label: 'Warning',
                            color: appColors.warning,
                            textColor: context.colorScheme.onPrimary,
                          ),
                          _ColorSwatchChip(
                            label: 'Error',
                            color: context.colorScheme.error,
                            textColor: context.colorScheme.onError,
                          ),
                          _ColorSwatchChip(
                            label: 'Info',
                            color: appColors.info,
                            textColor: context.colorScheme.onPrimary,
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 2. Gradient Showcase
                      const SectionHeader(
                        title: 'Signature Gradients & Glows',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount:
                            MediaQuery.sizeOf(context).width >= 880 ? 4 : 2,
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 2.2,
                        children: [
                          _GradientSwatchCard(
                            label: 'Primary Gradient',
                            gradient: appColors.primaryGradient,
                            shadows: appColors.primaryGlow,
                            textColor: context.colorScheme.onPrimary,
                          ),
                          _GradientSwatchCard(
                            label: 'Accent Gradient',
                            gradient: appColors.accentGradient,
                            shadows: appColors.accentGlow,
                            textColor: context.colorScheme.onSecondary,
                          ),
                          _GradientSwatchCard(
                            label: 'Success Gradient',
                            gradient: appColors.successGradient,
                            shadows: AppColors.coloredShadow(appColors.success),
                            textColor: context.colorScheme.onPrimary,
                          ),
                          _GradientSwatchCard(
                            label: 'Hero Gradient',
                            gradient: appColors.heroGradient,
                            shadows: appColors.cardShadows,
                            textColor: context.colorScheme.onPrimary,
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 3. Service Category Palette & Icon Bubbles
                      const SectionHeader(
                        title: 'Service Category Palette',
                        actionLabel: '6 Signatures',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: categoryItems.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              MediaQuery.sizeOf(context).width >= 880 ? 6 : 3,
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          childAspectRatio: 1.05,
                        ),
                        itemBuilder: (context, index) {
                          final (slug, label, icon) = categoryItems[index];
                          final catColor =
                              AppColors.categoryColor(slug, isDark: isDark);
                          final catTint =
                              AppColors.categoryTint(slug, isDark: isDark);

                          Widget tile = Container(
                            decoration: BoxDecoration(
                              color: catTint,
                              borderRadius: AppRadius.roundedXl,
                              border: Border.all(
                                color: catColor.withValues(alpha: 0.3),
                              ),
                              boxShadow: AppColors.coloredShadow(
                                catColor,
                                opacity: isDark ? 0.25 : 0.14,
                              ),
                            ),
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: catColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    icon,
                                    color: context.colorScheme.onPrimary,
                                    size: AppIconSizes.md,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: context.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          );

                          if (!reduceMotion) {
                            tile = tile
                                .animate(key: ValueKey('cat_$_motionReplayKey'))
                                .fadeIn(
                                  duration: AppMotion.normal,
                                  delay: AppMotion.staggerDelay(index),
                                )
                                .slideY(
                                  begin: 0.16,
                                  end: 0,
                                  duration: AppMotion.normal,
                                  delay: AppMotion.staggerDelay(index),
                                  curve: AppMotion.bouncy,
                                );
                          }
                          return tile;
                        },
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 4. Marketplace Lifecycle Statuses & Timeline Stepper
                      SectionHeader(
                        title: 'Marketplace Lifecycle Statuses',
                        actionLabel: '7 States',
                        onAction: () {},
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          StatusChip(status: 'posted'),
                          StatusChip(status: 'offers_received'),
                          StatusChip(status: 'accepted'),
                          StatusChip(status: 'in_progress'),
                          StatusChip(status: 'completed'),
                          StatusChip(status: 'cancelled'),
                          StatusChip(status: 'disputed'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Animated Stepper Preview
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: context.colorScheme.surface,
                          borderRadius: AppRadius.roundedXl,
                          border: Border.all(color: appColors.border),
                          boxShadow: appColors.cardShadows,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Animated Progress Timeline (tap a step)',
                              style: AppTextStyles.titleSmall.copyWith(
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: List.generate(
                                statusSteps.length,
                                (i) {
                                  final completed = i <= _activeStep;
                                  return Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(() => _activeStep = i);
                                      },
                                      child: Column(
                                        children: [
                                          AnimatedContainer(
                                            duration: AppMotion.duration(
                                              context,
                                              AppMotion.normal,
                                            ),
                                            curve: AppMotion.bouncy,
                                            width: completed ? 28 : 22,
                                            height: completed ? 28 : 22,
                                            decoration: BoxDecoration(
                                              gradient: completed
                                                  ? appColors.primaryGradient
                                                  : null,
                                              color: completed
                                                  ? null
                                                  : appColors.surfaceVariant,
                                              shape: BoxShape.circle,
                                              boxShadow: completed
                                                  ? appColors.primaryGlow
                                                  : null,
                                            ),
                                            child: Icon(
                                              completed
                                                  ? Icons.check_rounded
                                                  : Icons.circle,
                                              size: completed ? 16 : 8,
                                              color: completed
                                                  ? context
                                                      .colorScheme.onPrimary
                                                  : appColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(
                                            statusSteps[i],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.labelSmall
                                                .copyWith(
                                              color: completed
                                                  ? context.colorScheme.primary
                                                  : appColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 5. Typography Scale
                      const SectionHeader(title: 'Typography Scale'),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: context.colorScheme.surface,
                          borderRadius: AppRadius.roundedXl,
                          border: Border.all(color: appColors.border),
                          boxShadow: appColors.cardShadows,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Display Large Headline',
                              style: context.textTheme.displayLarge,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Headline Medium Section',
                              style: context.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Title Medium Card Header',
                              style: context.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Body Medium readable marketplace copy for job descriptions and offers.',
                              style: context.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'LABEL SMALL METADATA • PKR 2,500',
                              style: context.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 6. Motion & Shimmer Skeleton Showcase
                      SectionHeader(
                        title: 'Motion & Shimmer Loaders',
                        actionLabel: 'Replay Motion',
                        onAction: () {
                          HapticFeedback.selectionClick();
                          setState(() => _motionReplayKey++);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Shimmer.fromColors(
                        enabled: !reduceMotion,
                        baseColor: appColors.shimmerBase,
                        highlightColor: appColors.shimmerHighlight,
                        period: AppMotion.shimmer,
                        child: Container(
                          height: 86,
                          decoration: BoxDecoration(
                            color: context.colorScheme.surface,
                            borderRadius: AppRadius.roundedXl,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 7. Form Components
                      const SectionHeader(
                          title: 'Form Components & Design Tokens'),
                      const SizedBox(height: AppSpacing.md),
                      PhoneField(
                        controller: _phoneController,
                        label: context.l10n.authPhoneLabel,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _textController,
                        label: context.l10n.jobTitleLabel,
                        hint: context.l10n.jobTitleHint,
                        prefixIcon: Icon(
                          Icons.handyman_rounded,
                          size: AppIconSizes.md,
                          color: context.colorScheme.primary,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 8. Currency Formatting & Ratings
                      const SectionHeader(title: 'Formatters & Star Ratings'),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Estimated Cost',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  Formatters.pkr(2500),
                                  style: AppTextStyles.titleLarge.copyWith(
                                    color: context.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                RatingStars(
                                  rating: _interactiveRating,
                                  size: AppIconSizes.lg,
                                  onRatingChanged: (val) {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _interactiveRating = val.toDouble();
                                    });
                                  },
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  'Interactive Rating: ${_interactiveRating.toInt()} ★',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 9. Buttons & Micro-interactions
                      const SectionHeader(
                          title: 'Buttons & Micro-interactions'),
                      const SizedBox(height: AppSpacing.md),

                      // Animated Gradient CTA Preview
                      GestureDetector(
                        onTapDown: (_) =>
                            setState(() => _gradientPressed = true),
                        onTapUp: (_) {
                          setState(() => _gradientPressed = false);
                          _triggerGradientDemo();
                        },
                        onTapCancel: () =>
                            setState(() => _gradientPressed = false),
                        child: AnimatedScale(
                          scale: _gradientPressed ? 0.97 : 1.0,
                          duration: AppMotion.duration(context, AppMotion.fast),
                          curve: AppMotion.standard,
                          child: AnimatedContainer(
                            duration:
                                AppMotion.duration(context, AppMotion.normal),
                            curve: AppMotion.standard,
                            height: AppSpacing.huge,
                            decoration: BoxDecoration(
                              gradient: _gradientSuccess
                                  ? appColors.successGradient
                                  : appColors.primaryGradient,
                              borderRadius: AppRadius.roundedLg,
                              boxShadow: _gradientSuccess
                                  ? AppColors.successGlow
                                  : appColors.primaryGlow,
                            ),
                            child: Center(
                              child: AnimatedSwitcher(
                                duration: AppMotion.duration(
                                  context,
                                  AppMotion.fast,
                                ),
                                child: _gradientSuccess
                                    ? Row(
                                        key: const ValueKey('done'),
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color:
                                                context.colorScheme.onPrimary,
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Text(
                                            'Confirmed!',
                                            style: AppTextStyles.labelLarge
                                                .copyWith(
                                              color:
                                                  context.colorScheme.onPrimary,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        key: const ValueKey('cta'),
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Gradient CTA (Tap for Morph)',
                                            style: AppTextStyles.labelLarge
                                                .copyWith(
                                              color:
                                                  context.colorScheme.onPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Icon(
                                            Icons.bolt_rounded,
                                            color:
                                                context.colorScheme.onPrimary,
                                            size: AppIconSizes.md,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      AppButton(
                        text: 'Primary Button',
                        icon: const Icon(Icons.arrow_forward_rounded,
                            size: AppIconSizes.md),
                        isLoading: _isLoading,
                        onPressed: () {
                          setState(() => _isLoading = true);
                          Future.delayed(const Duration(seconds: 2), () {
                            if (mounted) setState(() => _isLoading = false);
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        text: 'Secondary (Warm Coral-Orange)',
                        variant: AppButtonVariant.secondary,
                        icon: const Icon(Icons.local_offer_rounded,
                            size: AppIconSizes.md),
                        onPressed: () {
                          context
                              .showSuccessSnackBar('Secondary Action Pressed!');
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        text: 'Outline Button',
                        variant: AppButtonVariant.outline,
                        onPressed: () {
                          context.showSnackBar('Outline Action Pressed');
                        },
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // 10. Empty State Demonstration
                      const SectionHeader(title: 'Empty State Widget'),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: EmptyState(
                          title: context.l10n.jobNoOffersYet,
                          message:
                              'When verified workers send bids, they will show up here.',
                          icon: Icons.local_offer_outlined,
                          actionLabel: 'Refresh Feed',
                          onAction: () {
                            context.showSnackBar('Refreshed feed');
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.huge),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchChip extends StatelessWidget {
  const _ColorSwatchChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.roundedLg,
        boxShadow: AppColors.coloredShadow(color, opacity: 0.28),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMedium.copyWith(color: textColor),
      ),
    );
  }
}

class _GradientSwatchCard extends StatelessWidget {
  const _GradientSwatchCard({
    required this.label,
    required this.gradient,
    required this.shadows,
    required this.textColor,
  });

  final String label;
  final LinearGradient gradient;
  final List<BoxShadow> shadows;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: AppRadius.roundedXl,
        boxShadow: shadows,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      alignment: AlignmentDirectional.bottomStart,
      child: Text(
        label,
        style: AppTextStyles.labelLarge.copyWith(color: textColor),
      ),
    );
  }
}
