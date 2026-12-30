import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/jobs/presentation/widgets/job_card.dart';

class MyJobsPage extends ConsumerStatefulWidget {
  const MyJobsPage({super.key});

  @override
  ConsumerState<MyJobsPage> createState() => _MyJobsPageState();
}

class _MyJobsPageState extends ConsumerState<MyJobsPage> {
  final _scrollController = ScrollController();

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
      ref.read(myJobsControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final myJobsAsync = ref.watch(myJobsControllerProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const GradientIconBadge(
                icon: Icons.work_rounded,
                size: 34,
                iconSize: AppIconSizes.sm + 2,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(context.l10n.navMyJobs),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
              child: IconButton.filledTonal(
                icon: const Icon(Icons.add_rounded, size: AppIconSizes.lg),
                tooltip: context.l10n.homePostJobBtn,
                onPressed: () => context.push(RouteNames.customerCreateJob),
              ),
            ),
          ],
          bottom: TabBar(
            labelColor: context.colorScheme.primary,
            unselectedLabelColor: context.colorScheme.onSurfaceVariant,
            indicatorColor: context.colorScheme.primary,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: [
              Tab(text: context.l10n.myJobsTabActive),
              Tab(text: context.l10n.myJobsTabCompleted),
              Tab(text: context.l10n.myJobsTabCancelled),
            ],
          ),
        ),
        body: AmbientBackdrop(
          child: ResponsivePageContainer(
            maxWidth: AppSpacing.maxWebWidth,
            child: myJobsAsync.when(
              loading: () => Padding(
                padding: context.pagePadding,
                child: const ShimmerCardSkeleton(count: 4),
              ),
              error: (err, _) => ErrorView(
                message: err is Failure ? err.message : err.toString(),
                onRetry: () =>
                    ref.read(myJobsControllerProvider.notifier).refresh(),
              ),
              data: (paginated) {
                final activeJobs =
                    paginated.jobs.where((j) => j.isActive).toList();
                final completedJobs =
                    paginated.jobs.where((j) => j.isCompleted).toList();
                final cancelledJobs =
                    paginated.jobs.where((j) => j.isCancelled).toList();

                return TabBarView(
                  children: [
                    _JobsTabList(
                      jobs: activeJobs,
                      emptyTitle: context.l10n.myJobsEmptyActive,
                      isLoadingMore: paginated.isLoadingMore,
                      scrollController: _scrollController,
                      onRefresh: () =>
                          ref.read(myJobsControllerProvider.notifier).refresh(),
                      onCreateJob: () =>
                          context.push(RouteNames.customerCreateJob),
                    ),
                    _JobsTabList(
                      jobs: completedJobs,
                      emptyTitle: context.l10n.myJobsEmptyCompleted,
                      isLoadingMore: paginated.isLoadingMore,
                      onRefresh: () =>
                          ref.read(myJobsControllerProvider.notifier).refresh(),
                    ),
                    _JobsTabList(
                      jobs: cancelledJobs,
                      emptyTitle: context.l10n.myJobsEmptyCancelled,
                      isLoadingMore: paginated.isLoadingMore,
                      onRefresh: () =>
                          ref.read(myJobsControllerProvider.notifier).refresh(),
                    ),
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

class _JobsTabList extends StatelessWidget {
  const _JobsTabList({
    required this.jobs,
    required this.emptyTitle,
    required this.isLoadingMore,
    required this.onRefresh,
    this.scrollController,
    this.onCreateJob,
  });

  final List<JobEntity> jobs;
  final String emptyTitle;
  final bool isLoadingMore;
  final Future<void> Function() onRefresh;
  final ScrollController? scrollController;
  final VoidCallback? onCreateJob;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: jobs.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 400,
                  child: EmptyState(
                    title: emptyTitle,
                    icon: Icons.work_outline_rounded,
                    actionLabel: onCreateJob != null
                        ? context.l10n.homePostJobBtn
                        : null,
                    onAction: onCreateJob,
                  ),
                ),
              ],
            )
          : ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: context.pagePadding,
              children: [
                ResponsiveRowGrid(
                  maxColumns: 3,
                  items: List.generate(
                    jobs.length,
                    (index) => FadeSlideIn(
                      index: index,
                      child: JobCard(
                        job: jobs[index],
                        onTap: () =>
                            context.push('/customer/jobs/${jobs[index].id}'),
                      ),
                    ),
                  ),
                ),
                if (isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: LoadingView(),
                  ),
              ],
            ),
    );
  }
}
