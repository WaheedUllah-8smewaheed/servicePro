import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/service_hero.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';

class JobHeading extends StatelessWidget {
  const JobHeading({super.key, required this.job});
  final JobEntity job;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final category = job.category
        .localizedName(Localizations.localeOf(context).languageCode);
    return LayoutBuilder(builder: (context, bounds) {
      final wide = bounds.maxWidth >= 460;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ClipRRect(
              borderRadius: AppRadius.roundedLg,
              child: SizedBox(
                  width: wide ? 120 : 66,
                  height: wide ? 90 : 66,
                  child: TradePhoto(
                      slug: job.category.slug,
                      fallback: Icon(Icons.handyman_outlined,
                          color: scheme.primary)))),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(category,
                          style: AppTextStyles.labelLarge
                              .copyWith(color: scheme.primary)),
                      StatusChip(status: job.status.apiValue),
                    ]),
                if (wide) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(job.title,
                      style: AppTextStyles.headlineLarge
                          .copyWith(color: scheme.onSurface))
                ],
              ])),
        ]),
        if (!wide) ...[
          const SizedBox(height: AppSpacing.md),
          Text(job.title,
              style: AppTextStyles.headlineMedium
                  .copyWith(color: scheme.onSurface))
        ],
        const SizedBox(height: AppSpacing.lg),
        Divider(height: 1, color: context.appColors.border),
      ]);
    });
  }
}
