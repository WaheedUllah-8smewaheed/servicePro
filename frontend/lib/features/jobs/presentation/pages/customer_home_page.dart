import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/core/widgets/section_header.dart';
import 'package:mobile/core/widgets/service_hero.dart';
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
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.home_repair_service_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.appName),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: IconButton.filledTonal(
              onPressed: () => context.push(RouteNames.customerCreateJob),
              tooltip: context.l10n.homePostJobBtn,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: AmbientBackdrop(
        child: RefreshIndicator(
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
                final categoryCols = width >= 1060
                    ? 6
                    : width >= 660
                        ? 3
                        : 2;

                return ListView(
                  padding: context.pagePadding,
                  children: [
                    FadeSlideIn(
                      index: 0,
                      child: ServiceHero(
                        label: (authState.name ?? '').trim().isEmpty
                            ? context.l10n.appName
                            : context.l10n.homeGreeting(authState.name!.trim()),
                        title: context.l10n.homePostJobBannerTitle,
                        message: context.l10n.homePostJobBannerSubtitle,
                        action: AppButton(
                            text: context.l10n.homePostJobBtn,
                            variant: AppButtonVariant.secondary,
                            icon: const Icon(Icons.add_rounded),
                            onPressed: () =>
                                context.push(RouteNames.customerCreateJob)),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxxl),
                    // Categories Grid
                    FadeSlideIn(
                      index: 1,
                      child: SectionHeader(title: context.l10n.homeCategories),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    categoriesAsync.when(
                      loading: () => GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: categoryCols,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: categoryCols,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisSpacing: AppSpacing.md,
                          mainAxisExtent: (isWide ? 168 : 148) +
                              MediaQuery.textScalerOf(context).scale(14),
                        ),
                        itemBuilder: (_, __) => const ShimmerBox(
                          height: 110,
                          borderRadius: AppRadius.roundedXl,
                        ),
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
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: categoryCols,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                            mainAxisExtent: (isWide ? 168 : 148) +
                                MediaQuery.textScalerOf(context).scale(14),
                          ),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return FadeSlideIn(
                              index: index,
                              offsetY: 16,
                              child: _CategoryTile(
                                category: category,
                                langCode: langCode,
                                onTap: () => context.push(
                                  RouteNames.customerCreateJob,
                                  extra: category.id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Recent Jobs
                    FadeSlideIn(
                      index: 2,
                      child: SectionHeader(
                        title: context.l10n.homeRecentJobs,
                        actionLabel: context.l10n.homeViewAll,
                        onAction: () => context.go(RouteNames.customerJobs),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    myJobsAsync.when(
                      loading: () => const ShimmerCardSkeleton(count: 2),
                      error: (err, _) => ErrorView(
                        message: err is Failure ? err.message : err.toString(),
                        onRetry: () => ref
                            .read(myJobsControllerProvider.notifier)
                            .refresh(),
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
                          items: List.generate(
                            recent.length,
                            (index) => FadeSlideIn(
                              index: index,
                              child: JobCard(
                                job: recent[index],
                                onTap: () => context.push(
                                  '/customer/jobs/${recent[index].id}',
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                );
              },
            ),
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
    final isDark = context.isDarkMode;
    final catColor = AppColors.categoryColor(category.slug, isDark: isDark);
    final catTint = AppColors.categoryTint(category.slug, isDark: isDark);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
            child: ClipRRect(
          borderRadius: AppRadius.roundedLg,
          child: ColoredBox(
              color: catTint,
              child: TradePhoto(
                  slug: category.slug,
                  fallback: Icon(_iconForSlug(category.slug),
                      color: catColor, size: AppIconSizes.xl))),
        )),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 2, 4),
          child: Row(children: [
            Expanded(
                child: Text(category.localizedName(langCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSmall
                        .copyWith(color: context.colorScheme.onSurface))),
            const SizedBox(width: 4),
            CircleAvatar(
                radius: 14,
                backgroundColor: catTint,
                child: Icon(Icons.arrow_forward_rounded,
                    size: 16, color: catColor)),
          ]),
        ),
      ]),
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
