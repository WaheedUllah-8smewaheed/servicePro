import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/app_card.dart';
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

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  job.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusChip(status: job.status.apiValue),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              _MetaChip(
                icon: Icons.handyman_outlined,
                label: job.category.localizedName(langCode),
              ),
              _MetaChip(
                icon: Icons.location_on_outlined,
                label: job.area.displayLabel,
              ),
              if (budgetText != null)
                _MetaChip(
                  icon: Icons.payments_outlined,
                  label: budgetText,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    size: AppIconSizes.sm,
                    color: context.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    context.l10n.jobOffersCount(job.offersCount),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                ],
              ),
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
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: AppIconSizes.sm,
          color: context.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
