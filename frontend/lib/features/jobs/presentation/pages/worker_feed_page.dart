import 'package:flutter/material.dart';
import 'package:mobile/core/widgets/service_hero.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/jobs/presentation/widgets/job_card.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';
import 'package:mobile/features/worker_profile/presentation/providers/worker_profile_providers.dart';
import 'package:mobile/features/worker_profile/presentation/widgets/verification_banner.dart';

class WorkerFeedPage extends ConsumerStatefulWidget {
  const WorkerFeedPage({super.key});

  @override
  ConsumerState<WorkerFeedPage> createState() => _WorkerFeedPageState();
}

class _WorkerFeedPageState extends ConsumerState<WorkerFeedPage> {
  final _scrollController = ScrollController();
  int? _selectedCategoryId;
  int? _selectedAreaId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 200) {
      ref.read(jobFeedControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(myWorkerProfileControllerProvider);
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.work_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.navJobFeed),
          ],
        ),
        actions: [
          IconButton(
            icon:
                const Icon(Icons.verified_user_outlined, size: AppIconSizes.md),
            tooltip: context.l10n.workerProfileTitle,
            onPressed: () => context.push(RouteNames.workerVerification),
          ),
        ],
      ),
      body: AmbientBackdrop(
        child: ResponsivePageContainer(
          maxWidth: AppSpacing.maxWebWidth,
          child: profileAsync.when(
            loading: () => const LoadingView(),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () => ref
                  .read(myWorkerProfileControllerProvider.notifier)
                  .refresh(),
            ),
            data: (profile) {
              if (!profile.isVerified) {
                final isReviewing =
                    profile.isPending && profile.hasVerificationDocuments;
                return RefreshIndicator(
                  onRefresh: () => ref
                      .read(myWorkerProfileControllerProvider.notifier)
                      .refresh(),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      FadeSlideIn(
                        index: 0,
                        child: VerificationBanner(
                          profile: profile,
                          onUploadPressed: () =>
                              context.push(RouteNames.workerVerification),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      EmptyState(
                        title: isReviewing
                            ? context.l10n.workerVerificationInProgressTitle
                            : context.l10n.workerFeedLockedTitle,
                        message: isReviewing
                            ? context.l10n.workerVerificationPending
                            : context.l10n.workerFeedLockedSubtitle,
                        icon: Icons.lock_outline_rounded,
                        actionLabel: isReviewing
                            ? context.l10n.workerViewVerificationStatus
                            : context.l10n.workerCompleteProfileBtn,
                        onAction: () =>
                            context.push(RouteNames.workerVerification),
                      ),
                    ],
                  ),
                );
              }

              return _VerifiedFeedContent(
                profile: profile,
                langCode: langCode,
                scrollController: _scrollController,
                selectedCategoryId: _selectedCategoryId,
                selectedAreaId: _selectedAreaId,
                onCategorySelected: (id) =>
                    setState(() => _selectedCategoryId = id),
                onAreaSelected: (id) => setState(() => _selectedAreaId = id),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _VerifiedFeedContent extends ConsumerWidget {
  const _VerifiedFeedContent({
    required this.profile,
    required this.langCode,
    required this.scrollController,
    required this.selectedCategoryId,
    required this.selectedAreaId,
    required this.onCategorySelected,
    required this.onAreaSelected,
  });

  final WorkerProfileEntity profile;
  final String langCode;
  final ScrollController scrollController;
  final int? selectedCategoryId;
  final int? selectedAreaId;
  final ValueChanged<int?> onCategorySelected;
  final ValueChanged<int?> onAreaSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(jobFeedControllerProvider);
    final categoriesAsync = ref.watch(categoriesListProvider);
    final areasAsync = ref.watch(areasListProvider());
    final categories = categoriesAsync.valueOrNull ?? [];
    final areas = areasAsync.valueOrNull ?? [];
    final service = profile.categories
        .where((c) => selectedCategoryId == null || c.id == selectedCategoryId)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.horizontalPadding,
            AppSpacing.md,
            context.horizontalPadding,
            0,
          ),
          child: FadeSlideIn(
            index: 0,
            child: GradientHeroBanner(
              padding: EdgeInsets.all(
                context.isCompact ? AppSpacing.md : AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassPill(
                          icon: Icons.verified_rounded,
                          label: context.l10n.workerBadgeVerified,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          context.l10n.workerFeedHeading,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: context.colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          [
                            profile.categories
                                .map((c) => c.localizedName(langCode))
                                .join(', '),
                            profile.areas.map((a) => a.name).join(', ')
                          ].where((text) => text.isNotEmpty).join(' • '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: context.colorScheme.onPrimary
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!context.isCompact && service != null) ...[
                    const SizedBox(width: AppSpacing.lg),
                    ClipRRect(
                        borderRadius: AppRadius.roundedLg,
                        child: SizedBox(
                            width: context.isExpanded ? 240 : 136,
                            height: 104,
                            child: TradePhoto(
                                slug: service.slug,
                                fallback: Icon(Icons.handyman_rounded,
                                    color: context.colorScheme.onPrimary,
                                    size: 40)))),
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(context.horizontalPadding),
          child: FadeSlideIn(
            index: 1,
            child: AppCard(
              padding: EdgeInsets.all(
                context.isCompact ? AppSpacing.sm + 2 : AppSpacing.md,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stackFilters =
                      context.isCompact || constraints.maxWidth < 520;

                  final categoryField = DropdownButtonFormField<int?>(
                    initialValue: selectedCategoryId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.jobCategoryLabel,
                      prefixIcon: const Icon(Icons.category_outlined),
                    ),
                    selectedItemBuilder: (context) => [
                      Text(
                        context.l10n.workerFilterAll,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      ...categories.map(
                        (category) => Text(
                          category.localizedName(langCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          context.l10n.workerFilterAll,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ...categories.map(
                        (category) => DropdownMenuItem<int?>(
                          value: category.id,
                          child: Text(
                            category.localizedName(langCode),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged:
                        categoriesAsync.isLoading ? null : onCategorySelected,
                  );

                  final areaField = DropdownButtonFormField<int?>(
                    initialValue: selectedAreaId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.jobAreaLabel,
                      prefixIcon: const Icon(Icons.location_on_outlined),
                    ),
                    selectedItemBuilder: (context) => [
                      Text(
                        context.l10n.workerFilterAll,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      ...areas.map(
                        (area) => Text(
                          area.displayLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          context.l10n.workerFilterAll,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ...areas.map(
                        (area) => DropdownMenuItem<int?>(
                          value: area.id,
                          child: Text(
                            area.displayLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: areasAsync.isLoading ? null : onAreaSelected,
                  );

                  if (stackFilters) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        categoryField,
                        const SizedBox(height: AppSpacing.md),
                        areaField,
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: categoryField),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: areaField),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Expanded(
          child: feedAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ShimmerCardSkeleton(count: 3),
            ),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () =>
                  ref.read(jobFeedControllerProvider.notifier).refresh(),
            ),
            data: (paginated) {
              final filtered = paginated.jobs.where((job) {
                if (selectedCategoryId != null &&
                    job.category.id != selectedCategoryId) {
                  return false;
                }
                if (selectedAreaId != null && job.area.id != selectedAreaId) {
                  return false;
                }
                return true;
              }).toList();

              return RefreshIndicator(
                onRefresh: () =>
                    ref.read(jobFeedControllerProvider.notifier).refresh(),
                child: filtered.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: 400,
                            child: EmptyState(
                              title: context.l10n.workerFeedEmpty,
                              message:
                                  '${profile.categories.map((c) => c.localizedName(langCode)).join(', ')} • ${profile.areas.map((a) => a.name).join(', ')}',
                              icon: Icons.work_off_outlined,
                              actionLabel: context.l10n.workerProfileTitle,
                              onAction: () =>
                                  context.push(RouteNames.workerVerification),
                            ),
                          ),
                        ],
                      )
                    : ListView(
                        controller: scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          context.horizontalPadding,
                          0,
                          context.horizontalPadding,
                          AppSpacing.xxl,
                        ),
                        children: [
                          ResponsiveRowGrid(
                            maxColumns: 3,
                            items: List.generate(
                              filtered.length,
                              (index) => FadeSlideIn(
                                index: index,
                                child: JobCard(
                                  job: filtered[index],
                                  onTap: () => context.push(
                                    '/worker/jobs/${filtered[index].id}',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (paginated.isLoadingMore)
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.md),
                              child: LoadingView(),
                            ),
                        ],
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}
