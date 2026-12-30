import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/service_hero.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    this.onTap,
  });

  final JobEntity job;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final langCode = Localizations.localeOf(context).languageCode;
    final budgetText = _formatBudget(job.budgetMin, job.budgetMax);
    final isDark = context.isDarkMode;
    final catColor = AppColors.categoryColor(job.category.slug, isDark: isDark);
    final catTint = AppColors.categoryTint(job.category.slug, isDark: isDark);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: AppRadius.roundedMd,
                child: SizedBox.square(
                  dimension: MediaQuery.sizeOf(context).width < 400 ? 42 : 60,
                  child: TradePhoto(
                      slug: job.category.slug,
                      fallback: GradientIconBadge(
                        icon: _iconForSlug(job.category.slug),
                        backgroundColor: catTint,
                        iconColor: catColor,
                      )),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: context.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      job.category.localizedName(langCode),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: catColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusChip(status: job.status.apiValue),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _MetaChip(
                icon: Icons.location_on_outlined,
                label: job.area.displayLabel,
              ),
              if (budgetText != null)
                _MetaChip(
                  icon: Icons.payments_outlined,
                  label: budgetText,
                  highlight: true,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: context.appColors.border),
          const SizedBox(height: AppSpacing.sm + 2),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer
                      .withValues(alpha: 0.65),
                  borderRadius: AppRadius.roundedFull,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_offer_rounded,
                      size: AppIconSizes.sm - 2,
                      color: context.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        context.l10n.jobOffersCount(job.offersCount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: context.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: AppIconSizes.sm - 2,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    Formatters.timeAgo(job.createdAt),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _formatBudget(double? min, double? max) {
    if (min != null && max != null) {
      return '${Formatters.pkr(min)} - ${Formatters.pkr(max)}';
    }
    if (min != null) return Formatters.pkr(min);
    if (max != null) return Formatters.pkr(max);
    return null;
  }

  IconData _iconForSlug(String slug) {
    return switch (slug.toLowerCase()) {
      'plumber' => Icons.plumbing_rounded,
      'electrician' => Icons.electrical_services_rounded,
      'ac-technician' => Icons.ac_unit_rounded,
      'cleaner' => Icons.cleaning_services_rounded,
      'carpenter' => Icons.carpenter_rounded,
      'painter' => Icons.format_paint_rounded,
      _ => Icons.handyman_rounded,
    };
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final color = highlight
        ? context.statusColors.success
        : context.colorScheme.onSurfaceVariant;
    final bg = highlight
        ? context.statusColors.successTint
        : context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.roundedSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppIconSizes.sm - 1, color: color),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(
                color: color,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
