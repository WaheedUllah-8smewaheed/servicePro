import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/presentation/providers/offers_providers.dart';

class MyOffersPage extends ConsumerStatefulWidget {
  const MyOffersPage({super.key});

  @override
  ConsumerState<MyOffersPage> createState() => _MyOffersPageState();
}

class _MyOffersPageState extends ConsumerState<MyOffersPage> {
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
      ref.read(myOffersControllerProvider.notifier).loadMore();
    }
  }

  Future<void> _withdraw(MyOfferEntity offer) async {
    final result = await ref
        .read(offerActionsControllerProvider.notifier)
        .withdrawOffer(offerId: offer.id, jobId: offer.jobId);
    if (!mounted) return;
    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.offerWithdrawnSuccess);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final offersAsync = ref.watch(myOffersControllerProvider);
    final isActionLoading = ref.watch(offerActionsControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.local_offer_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.navMyOffers),
          ],
        ),
      ),
      body: AmbientBackdrop(
        child: ResponsivePageContainer(
          maxWidth: AppSpacing.maxWebWidth,
          child: offersAsync.when(
            loading: () => Padding(
              padding: context.pagePadding,
              child: const ShimmerCardSkeleton(count: 4),
            ),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () =>
                  ref.read(myOffersControllerProvider.notifier).refresh(),
            ),
            data: (paginated) => RefreshIndicator(
              onRefresh: () =>
                  ref.read(myOffersControllerProvider.notifier).refresh(),
              child: paginated.offers.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 400,
                          child: EmptyState(
                            title: context.l10n.offerEmptyMine,
                            icon: Icons.local_offer_outlined,
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: context.pagePadding,
                      children: [
                        ResponsiveRowGrid(
                          maxColumns: 3,
                          items: List.generate(
                            paginated.offers.length,
                            (index) {
                              final offer = paginated.offers[index];
                              return FadeSlideIn(
                                index: index,
                                child: _MyOfferTile(
                                  offer: offer,
                                  isActionLoading: isActionLoading,
                                  onTap: () => context
                                      .push('/worker/jobs/${offer.jobId}'),
                                  onWithdraw: offer.canWithdraw
                                      ? () => _withdraw(offer)
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                        if (paginated.isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: LoadingView(),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MyOfferTile extends StatelessWidget {
  const _MyOfferTile({
    required this.offer,
    required this.isActionLoading,
    required this.onTap,
    this.onWithdraw,
  });

  final MyOfferEntity offer;
  final bool isActionLoading;
  final VoidCallback onTap;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final offerColor = switch (offer.status) {
      OfferStatus.accepted => context.statusColors.statusAccepted,
      OfferStatus.rejected => context.colorScheme.error,
      OfferStatus.withdrawn => context.statusColors.statusCancelled,
      OfferStatus.pending => context.statusColors.statusOffersReceived,
    };

    final offerLabel = switch (offer.status) {
      OfferStatus.accepted => context.l10n.offerStatusAccepted,
      OfferStatus.rejected => context.l10n.offerStatusRejected,
      OfferStatus.withdrawn => context.l10n.offerStatusWithdrawn,
      OfferStatus.pending => context.l10n.offerStatusPending,
    };

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  offer.jobTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: context.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusChip(status: offer.jobStatus.apiValue),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${offer.jobCategory} • ${offer.jobArea}',
            style: AppTextStyles.bodySmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: context.appColors.border),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer
                      .withValues(alpha: 0.65),
                  borderRadius: AppRadius.roundedMd,
                ),
                child: Text(
                  '${Formatters.pkr(offer.price)} • ${offer.etaText}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSmall.copyWith(
                    color: context.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: offerColor.withValues(alpha: 0.14),
                  borderRadius: AppRadius.roundedFull,
                  border: Border.all(
                    color: offerColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  offerLabel,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: offerColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (onWithdraw != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              text: context.l10n.offerWithdrawBtn,
              variant: AppButtonVariant.outline,
              isLoading: isActionLoading,
              onPressed: onWithdraw,
            ),
          ],
        ],
      ),
    );
  }
}
