import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/rating_stars.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/presentation/providers/worker_profile_providers.dart';

class WorkerPublicProfilePage extends ConsumerWidget {
  const WorkerPublicProfilePage({
    super.key,
    required this.workerId,
  });

  final int workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(publicWorkerProfileProvider(workerId));
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navProfile),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
          child: profileAsync.when(
            loading: () => const LoadingView(),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () =>
                  ref.invalidate(publicWorkerProfileProvider(workerId)),
            ),
            data: (worker) => ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                AppCard(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: AppSpacing.xxxl,
                        backgroundColor: context.colorScheme.primaryContainer,
                        backgroundImage: worker.profilePhotoUrl != null
                            ? CachedNetworkImageProvider(
                                worker.profilePhotoUrl!,
                              )
                            : null,
                        child: worker.profilePhotoUrl == null
                            ? Icon(
                                Icons.engineering_rounded,
                                size: AppIconSizes.xl,
                                color: context.colorScheme.primary,
                              )
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            worker.name,
                            style: AppTextStyles.headlineMedium.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                          if (worker.isVerified) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              Icons.verified_rounded,
                              size: AppIconSizes.md,
                              color: context.colorScheme.primary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: context.colorScheme.secondaryContainer,
                          borderRadius: AppRadius.roundedFull,
                        ),
                        child: Text(
                          _tierLabel(context, worker.tier),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: context.colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      RatingStars(
                        rating: worker.ratingAvg,
                        size: AppIconSizes.md,
                        ratingCount: worker.ratingCount,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(
                            context.l10n
                                .workerJobsCompletedLabel(worker.jobsCompleted),
                            style: AppTextStyles.labelMedium.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            context.l10n.workerExperienceYearsLabel(
                              worker.experienceYears,
                            ),
                            style: AppTextStyles.labelMedium.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (worker.bio.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.workerBio,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          worker.bio,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (worker.categories.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.workerCategoriesLabel,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: worker.categories
                              .map(
                                (c) => Chip(
                                  label: Text(c.localizedName(langCode)),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
                if (worker.areas.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.workerAreasLabel,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: worker.areas
                              .map((a) => Chip(label: Text(a.displayLabel)))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _tierLabel(BuildContext context, WorkerTier tier) {
    return switch (tier) {
      WorkerTier.newTier => context.l10n.workerTierNew,
      WorkerTier.verified => context.l10n.workerTierVerified,
      WorkerTier.topRated => context.l10n.workerTierTopRated,
      WorkerTier.pro => context.l10n.workerTierPro,
    };
  }
}
