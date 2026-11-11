import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/router/route_names.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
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
        title: Text(context.l10n.navJobFeed),
        actions: [
          IconButton(
            icon:
                const Icon(Icons.verified_user_outlined, size: AppIconSizes.md),
            tooltip: context.l10n.workerProfileTitle,
            onPressed: () => context.push(RouteNames.workerVerification),
          ),
        ],
      ),
      body: ResponsivePageContainer(
        maxWidth: AppSpacing.maxWebWidth,
        child: profileAsync.when(
          loading: () => const LoadingView(),
          error: (err, _) => ErrorView(
            message: err is Failure ? err.message : err.toString(),
            onRetry: () =>
                ref.read(myWorkerProfileControllerProvider.notifier).refresh(),
          ),
          data: (profile) {
            if (!profile.isVerified) {
              return RefreshIndicator(
                onRefresh: () => ref
                    .read(myWorkerProfileControllerProvider.notifier)
                    .refresh(),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    VerificationBanner(
                      profile: profile,
                      onUploadPressed: () =>
                          context.push(RouteNames.workerVerification),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    EmptyState(
                      title: context.l10n.workerFeedLockedTitle,
                      message: context.l10n.workerFeedLockedSubtitle,
                      icon: Icons.lock_outline_rounded,
                      actionLabel: context.l10n.workerUploadDocsBtn,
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
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.mobile;

    final chips = [
      FilterChip(
        label: Text(context.l10n.workerFilterAll),
        selected: selectedCategoryId == null && selectedAreaId == null,
        onSelected: (_) {
          onCategorySelected(null);
          onAreaSelected(null);
        },
      ),
      ...profile.categories.map(
        (cat) => FilterChip(
          label: Text(cat.localizedName(langCode)),
          selected: selectedCategoryId == cat.id,
          onSelected: (val) => onCategorySelected(val ? cat.id : null),
        ),
      ),
      ...profile.areas.map(
        (area) => FilterChip(
          label: Text(area.name),
          selected: selectedAreaId == area.id,
          onSelected: (val) => onAreaSelected(val ? area.id : null),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (profile.categories.isNotEmpty || profile.areas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: isWide
                ? Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: chips,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < chips.length; i++) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.sm),
                          chips[i],
                        ],
                      ],
                    ),
                  ),
          ),
        Expanded(
          child: feedAsync.when(
            loading: () => const LoadingView(),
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
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          ResponsiveRowGrid(
                            maxColumns: 3,
                            items: filtered
                                .map(
                                  (job) => JobCard(
                                    job: job,
                                    onTap: () =>
                                        context.push('/worker/jobs/${job.id}'),
                                  ),
                                )
                                .toList(),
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
