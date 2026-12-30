import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/rating_stars.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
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
    final onPrimary = context.colorScheme.onPrimary;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.badge_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.navProfile),
          ],
        ),
      ),
      body: AmbientBackdrop(
        child: Align(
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
                padding: context.pagePadding,
                children: [
                  FadeSlideIn(
                    index: 0,
                    child: GradientHeroBanner(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: onPrimary.withValues(alpha: 0.28),
                            ),
                            child: CircleAvatar(
                              radius: AppSpacing.xxxl,
                              backgroundColor:
                                  context.colorScheme.primaryContainer,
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
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  worker.name,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.headlineMedium.copyWith(
                                    color: onPrimary,
                                  ),
                                ),
                              ),
                              if (worker.isVerified) ...[
                                const SizedBox(width: AppSpacing.xs),
                                Icon(
                                  Icons.verified_rounded,
                                  size: AppIconSizes.md,
                                  color: onPrimary,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          GlassPill(
                            icon: Icons.workspace_premium_rounded,
                            label: _tierLabel(context, worker.tier),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: onPrimary.withValues(alpha: 0.16),
                              borderRadius: AppRadius.roundedFull,
                            ),
                            child: RatingStars(
                              rating: worker.ratingAvg,
                              size: AppIconSizes.md,
                              ratingCount: worker.ratingCount,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpacing.lg,
                            runSpacing: AppSpacing.xs,
                            children: [
                              Text(
                                context.l10n.workerJobsCompletedLabel(
                                  worker.jobsCompleted,
                                ),
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: onPrimary.withValues(alpha: 0.9),
                                ),
                              ),
                              Text(
                                context.l10n.workerExperienceYearsLabel(
                                  worker.experienceYears,
                                ),
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: onPrimary.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (worker.businessPhotoUrl != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    FadeSlideIn(
                      index: 1,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.workerBusinessPhoto,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: context.colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ClipRRect(
                              borderRadius: AppRadius.roundedLg,
                              child: CachedNetworkImage(
                                imageUrl: worker.businessPhotoUrl!,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (worker.bio.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    FadeSlideIn(
                      index: 2,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.workerBio,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: context.colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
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
                    ),
                  ],
                  if (worker.categories.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    FadeSlideIn(
                      index: 3,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.workerCategoriesLabel,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: context.colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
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
                    ),
                  ],
                  if (worker.areas.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    FadeSlideIn(
                      index: 4,
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.workerAreasLabel,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: context.colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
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
                    ),
                  ],
                ],
              ),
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
