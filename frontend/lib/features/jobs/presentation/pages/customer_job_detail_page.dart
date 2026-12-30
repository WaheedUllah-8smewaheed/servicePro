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
import 'package:mobile/core/widgets/rating_stars.dart';
import 'package:mobile/core/widgets/section_header.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/jobs/presentation/widgets/job_image_gallery.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';
import 'package:mobile/features/offers/presentation/providers/offers_providers.dart';
import 'package:mobile/features/offers/presentation/widgets/offer_card.dart';
import 'package:mobile/features/offers/presentation/widgets/offer_detail_bottom_sheet.dart';
import 'package:mobile/features/payments/presentation/providers/payments_providers.dart';
import 'package:mobile/features/reviews/presentation/widgets/rate_worker_bottom_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

enum _OfferSort { price, rating }

class CustomerJobDetailPage extends ConsumerStatefulWidget {
  const CustomerJobDetailPage({
    super.key,
    required this.jobId,
  });

  final int jobId;

  @override
  ConsumerState<CustomerJobDetailPage> createState() =>
      _CustomerJobDetailPageState();
}

class _CustomerJobDetailPageState extends ConsumerState<CustomerJobDetailPage> {
  _OfferSort _sortBy = _OfferSort.price;

  Future<void> _callPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.jobCancelConfirmTitle),
        content: Text(context.l10n.jobCancelConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonBack),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              context.l10n.commonConfirm,
              style: TextStyle(color: context.colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final result = await ref
        .read(jobActionsControllerProvider.notifier)
        .cancelJob(widget.jobId);

    if (!context.mounted) return;
    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.jobCancelledSuccess);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _confirmComplete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.jobCompleteConfirmTitle),
        content: Text(context.l10n.jobCompleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.commonConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final result = await ref
        .read(jobActionsControllerProvider.notifier)
        .completeJob(widget.jobId);

    if (!context.mounted) return;
    switch (result) {
      case Success():
        ref.invalidate(jobPaymentProvider(widget.jobId));
        context.showSuccessSnackBar(context.l10n.jobCompletedSuccess);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _openRateWorkerSheet(
    BuildContext context,
    int? workerId,
  ) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => RateWorkerBottomSheet(
        jobId: widget.jobId,
        workerId: workerId,
      ),
    );
  }

  Future<void> _openOfferDetailSheet(
    BuildContext context,
    OfferEntity offer, {
    required bool canAccept,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => OfferDetailBottomSheet(
        offer: offer,
        canAccept: canAccept,
        isAcceptLoading: ref.read(offerActionsControllerProvider).isLoading,
        onAccept: () => _confirmAcceptOffer(context, offer),
        onViewProfile: () => context.push('/workers/${offer.workerId}'),
        onCallWorker: offer.workerPhone != null && offer.workerPhone!.isNotEmpty
            ? () => _callPhone(offer.workerPhone!)
            : null,
      ),
    );
  }

  Future<void> _confirmAcceptOffer(
    BuildContext context,
    OfferEntity offer,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.offerAcceptConfirmTitle),
        content: Text(
          context.l10n.offerAcceptConfirmMessage(
            offer.workerName,
            Formatters.pkr(offer.price),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.commonConfirm),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final result = await ref
        .read(offerActionsControllerProvider.notifier)
        .acceptOffer(offerId: offer.id, jobId: widget.jobId);

    if (!context.mounted) return;
    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.offerAcceptedSuccess);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobAsync = ref.watch(jobDetailProvider(widget.jobId));
    final offersAsync = ref.watch(jobOffersProvider(widget.jobId));
    final jobActionsState = ref.watch(jobActionsControllerProvider);
    final offerActionsState = ref.watch(offerActionsControllerProvider);
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GradientIconBadge(
              icon: Icons.assignment_rounded,
              size: 34,
              iconSize: AppIconSizes.sm + 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(context.l10n.jobDetailTitle),
          ],
        ),
      ),
      body: AmbientBackdrop(
        child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxWebWidth),
          child: jobAsync.when(
            loading: () => const LoadingView(),
            error: (err, _) => ErrorView(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () => ref.invalidate(jobDetailProvider(widget.jobId)),
            ),
            data: (job) => RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(jobDetailProvider(widget.jobId));
                ref.invalidate(jobOffersProvider(widget.jobId));
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isSplit = constraints.maxWidth >= 920;

                  final jobDetailsAndActions = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    job.title,
                                    style:
                                        AppTextStyles.headlineMedium.copyWith(
                                      color: context.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                StatusChip(status: job.status.apiValue),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _DetailRow(
                              icon: Icons.handyman_outlined,
                              label: context.l10n.jobCategoryLabel,
                              value: job.category.localizedName(langCode),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _DetailRow(
                              icon: Icons.location_on_outlined,
                              label: context.l10n.jobAreaLabel,
                              value:
                                  '${job.addressText} (${job.area.displayLabel})',
                            ),
                            if (job.preferredTime.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _DetailRow(
                                icon: Icons.schedule_outlined,
                                label: context.l10n.jobPreferredTimeLabel,
                                value: job.preferredTime,
                              ),
                            ],
                            if (job.budgetMin != null ||
                                job.budgetMax != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _DetailRow(
                                icon: Icons.payments_outlined,
                                label: context.l10n.offerPriceLabel,
                                value: [
                                  if (job.budgetMin != null)
                                    Formatters.pkr(job.budgetMin),
                                  if (job.budgetMax != null)
                                    Formatters.pkr(job.budgetMax),
                                ].join(' - '),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            Divider(color: context.colorScheme.outlineVariant),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              context.l10n.jobDescriptionLabel,
                              style: AppTextStyles.labelLarge.copyWith(
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              job.description,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (job.images.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.lg),
                              JobImageGallery(images: job.images),
                            ],
                          ],
                        ),
                      ),
                      if (job.acceptedWorker != null &&
                          job.acceptedWorker!.phone != null &&
                          job.acceptedWorker!.phone!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          text:
                              '${context.l10n.jobContactWorker}: ${job.acceptedWorker!.name} (${Formatters.phone(job.acceptedWorker!.phone!)})',
                          variant: AppButtonVariant.outline,
                          icon: const Icon(Icons.phone_outlined,
                              size: AppIconSizes.md),
                          onPressed: () =>
                              _callPhone(job.acceptedWorker!.phone!),
                        ),
                      ],
                      if (job.acceptedWorker != null &&
                          (job.status == JobStatus.accepted ||
                              job.status == JobStatus.inProgress ||
                              job.status == JobStatus.completed)) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          text: job.status == JobStatus.accepted
                              ? context.l10n.paymentPayWorkerBtn
                              : context.l10n.paymentStatusTitle,
                          variant: AppButtonVariant.secondary,
                          icon: const Icon(Icons.payments_outlined,
                              size: AppIconSizes.md),
                          onPressed: () => context.push(
                            '/customer/jobs/${job.id}/payment',
                          ),
                        ),
                      ],
                      if (job.status == JobStatus.inProgress) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          text: context.l10n.jobCompleteBtn,
                          variant: AppButtonVariant.secondary,
                          isLoading: jobActionsState.isLoading,
                          icon: const Icon(Icons.check_circle_outline,
                              size: AppIconSizes.md),
                          onPressed: () => _confirmComplete(context),
                        ),
                      ],
                      if (job.status == JobStatus.completed) ...[
                        const SizedBox(height: AppSpacing.lg),
                        if (job.review == null)
                          AppButton(
                            text: context.l10n.jobRateWorkerBtn,
                            variant: AppButtonVariant.secondary,
                            icon: const Icon(Icons.star_outline_rounded,
                                size: AppIconSizes.md),
                            onPressed: () => _openRateWorkerSheet(
                              context,
                              job.acceptedWorker?.workerId,
                            ),
                          )
                        else
                          AppCard(
                            borderColor: context.statusColors.ratingStar
                                .withValues(alpha: 0.4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.l10n.jobYourReviewLabel,
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: context.colorScheme.onSurface,
                                      ),
                                    ),
                                    RatingStars(
                                      rating: job.review!.rating.toDouble(),
                                      size: AppIconSizes.md,
                                    ),
                                  ],
                                ),
                                if (job.review!.comment.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    job.review!.comment,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color:
                                          context.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                      if (job.canBeCancelled) ...[
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          text: context.l10n.jobCancelBtn,
                          variant: AppButtonVariant.outline,
                          isLoading: jobActionsState.isLoading,
                          onPressed: () => _confirmCancel(context),
                        ),
                      ],
                    ],
                  );

                  final offersSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: context.l10n.jobOffersCount(job.offersCount),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      offersAsync.when(
                        loading: () => const Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: AppSpacing.lg),
                          child: LoadingView(),
                        ),
                        error: (err, _) => ErrorView(
                          message:
                              err is Failure ? err.message : err.toString(),
                          onRetry: () =>
                              ref.invalidate(jobOffersProvider(widget.jobId)),
                        ),
                        data: (offers) {
                          if (offers.isEmpty) {
                            return AppCard(
                              child: EmptyState(
                                title: context.l10n.jobNoOffersYet,
                                icon: Icons.local_offer_outlined,
                              ),
                            );
                          }

                          final sorted = List<OfferEntity>.from(offers);
                          if (_sortBy == _OfferSort.price) {
                            sorted.sort((a, b) => a.price.compareTo(b.price));
                          } else {
                            sorted.sort(
                              (a, b) => b.workerRatingAvg
                                  .compareTo(a.workerRatingAvg),
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (sorted.length > 1) ...[
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  children: [
                                    ChoiceChip(
                                      label: Text(context.l10n.offerSortPrice),
                                      selected: _sortBy == _OfferSort.price,
                                      onSelected: (_) => setState(
                                        () => _sortBy = _OfferSort.price,
                                      ),
                                    ),
                                    ChoiceChip(
                                      label: Text(context.l10n.offerSortRating),
                                      selected: _sortBy == _OfferSort.rating,
                                      onSelected: (_) => setState(
                                        () => _sortBy = _OfferSort.rating,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              ...sorted.map(
                                (offer) => Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md),
                                  child: OfferCard(
                                    offer: offer,
                                    canAccept: job.isOpenForOffers,
                                    isAcceptLoading:
                                        offerActionsState.isLoading,
                                    onTap: () => _openOfferDetailSheet(
                                      context,
                                      offer,
                                      canAccept: job.isOpenForOffers,
                                    ),
                                    onAccept: () =>
                                        _confirmAcceptOffer(context, offer),
                                    onCallWorker: offer.workerPhone != null
                                        ? () => _callPhone(offer.workerPhone!)
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  );

                  return ListView(
                    padding: context.pagePadding,
                    children: isSplit
                        ? [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: FadeSlideIn(
                                    index: 0,
                                    child: jobDetailsAndActions,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xl),
                                Expanded(
                                  flex: 7,
                                  child: FadeSlideIn(
                                    index: 1,
                                    child: offersSection,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                          ]
                        : [
                            FadeSlideIn(index: 0, child: jobDetailsAndActions),
                            const SizedBox(height: AppSpacing.xl),
                            FadeSlideIn(index: 1, child: offersSection),
                            const SizedBox(height: AppSpacing.xxl),
                          ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: AppIconSizes.md,
          color: context.colorScheme.primary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
