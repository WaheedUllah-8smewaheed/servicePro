import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/core/widgets/section_header.dart';
import 'package:mobile/features/catalog/domain/entities/category_entity.dart';
import 'package:mobile/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/jobs/presentation/widgets/job_card.dart';

class CustomerHomePage extends ConsumerWidget {
  const CustomerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final categoriesAsync = ref.watch(categoriesListProvider);
    final myJobsAsync = ref.watch(myJobsControllerProvider);
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.appName),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(categoriesListProvider);
          await ref.read(myJobsControllerProvider.notifier).refresh();
        },
        child: ResponsivePageContainer(
          maxWidth: AppSpacing.maxWebWidth,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isWide = width >= 720;
              final categoryCols = width >= 1040
                  ? 6
                  : width >= 680
                      ? 4
                      : 3;

              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Text(
                    context.l10n.homeGreeting(authState.name ?? ''),
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Post a Job CTA Banner (horizontal on web/tablet, vertical on mobile)
                  AppCard(
                    borderColor:
                        context.colorScheme.primary.withValues(alpha: 0.3),
                    backgroundColor: context.colorScheme.primaryContainer
                        .withValues(alpha: 0.35),
                    child: isWide
                        ? Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n.homePostJobBannerTitle,
                                      style: AppTextStyles.titleLarge.copyWith(
                                        color: context.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      context.l10n.homePostJobBannerSubtitle,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: context
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xl),
                              AppButton(
                                text: context.l10n.homePostJobBtn,
                                width: 210,
                                variant: AppButtonVariant.secondary,
                                icon: const Icon(Icons.add_circle_outline,
                                    size: AppIconSizes.md),
                                onPressed: () =>
                                    context.push(RouteNames.customerCreateJob),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.homePostJobBannerTitle,
                                style: AppTextStyles.titleLarge.copyWith(
                                  color: context.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                context.l10n.homePostJobBannerSubtitle,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppButton(
                                text: context.l10n.homePostJobBtn,
                                variant: AppButtonVariant.secondary,
                                icon: const Icon(Icons.add_circle_outline,
                                    size: AppIconSizes.md),
                                onPressed: () =>
                                    context.push(RouteNames.customerCreateJob),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Categories Grid
                  SectionHeader(title: context.l10n.homeCategories),
                  const SizedBox(height: AppSpacing.md),
                  categoriesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      child: LoadingView(),
                    ),
                    error: (err, _) => ErrorView(
                      message: err is Failure ? err.message : err.toString(),
                      onRetry: () => ref.invalidate(categoriesListProvider),
                    ),
                    data: (categories) {
                      if (categories.isEmpty) {
                        return EmptyState(title: context.l10n.emptyNoData);
                      }
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: categories.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: categoryCols,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisSpacing: AppSpacing.md,
                          childAspectRatio: isWide ? 1.15 : 1.0,
                        ),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          return _CategoryTile(
                            category: category,
                            langCode: langCode,
                            onTap: () => context.push(
                              RouteNames.customerCreateJob,
                              extra: category.id,
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Recent Jobs
                  SectionHeader(
                    title: context.l10n.homeRecentJobs,
                    actionLabel: context.l10n.homeViewAll,
                    onAction: () => context.go(RouteNames.customerJobs),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  myJobsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      child: LoadingView(),
                    ),
                    error: (err, _) => ErrorView(
                      message: err is Failure ? err.message : err.toString(),
                      onRetry: () =>
                          ref.read(myJobsControllerProvider.notifier).refresh(),
                    ),
                    data: (paginated) {
                      final recent = paginated.jobs.take(3).toList();
                      if (recent.isEmpty) {
                        return AppCard(
                          child: EmptyState(
                            title: context.l10n.myJobsEmptyActive,
                            icon: Icons.work_outline_rounded,
                            actionLabel: context.l10n.homePostJobBtn,
                            onAction: () =>
                                context.push(RouteNames.customerCreateJob),
                          ),
                        );
                      }
                      return ResponsiveRowGrid(
                        maxColumns: 3,
                        items: recent
                            .map(
                              (job) => JobCard(
                                job: job,
                                onTap: () => context.push(
                                  '/customer/jobs/${job.id}',
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.langCode,
    required this.onTap,
  });

  final CategoryEntity category;
  final String langCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color:
                  context.colorScheme.primaryContainer.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _iconForSlug(category.slug),
              size: AppIconSizes.lg,
              color: context.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            category.localizedName(langCode),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelMedium.copyWith(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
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
