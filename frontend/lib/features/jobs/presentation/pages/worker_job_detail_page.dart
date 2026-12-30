import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/loading_view.dart';
import 'package:mobile/core/widgets/responsive_layout.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/jobs/domain/entities/job_entity.dart';
import 'package:mobile/features/jobs/presentation/providers/jobs_providers.dart';
import 'package:mobile/features/jobs/presentation/widgets/job_image_gallery.dart';
import 'package:mobile/features/offers/presentation/providers/offers_providers.dart';
import 'package:mobile/features/offers/presentation/widgets/offer_card.dart';
import 'package:mobile/features/offers/presentation/widgets/offer_detail_bottom_sheet.dart';
import 'package:mobile/features/offers/presentation/widgets/send_offer_bottom_sheet.dart';
import 'package:mobile/features/payments/presentation/providers/payments_providers.dart';
import 'package:mobile/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class WorkerJobDetailPage extends ConsumerWidget {
  const WorkerJobDetailPage({
    super.key,
    required this.jobId,
  });

  final int jobId;

  Future<void> _callCustomer(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openSendOfferSheet(BuildContext context) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => SendOfferBottomSheet(jobId: jobId),
    );
  }

  Future<void> _withdrawOffer(
    BuildContext context,
    WidgetRef ref,
    int offerId,
  ) async {
    final result = await ref
        .read(offerActionsControllerProvider.notifier)
        .withdrawOffer(offerId: offerId, jobId: jobId);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.offerWithdrawnSuccess);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _startJob(BuildContext context, WidgetRef ref) async {
    final result =
        await ref.read(jobActionsControllerProvider.notifier).startJob(jobId);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.jobStartedSuccess);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  Future<void> _confirmCashReceived(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final result =
        await ref.read(paymentsRepositoryProvider).confirmCashReceived(jobId);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        ref.invalidate(jobPaymentProvider(jobId));
        ref.invalidate(walletControllerProvider);
        context.showSuccessSnackBar(context.l10n.workerCashConfirmed);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final jobAsync = ref.watch(jobDetailProvider(jobId));
    final myOfferAsync = ref.watch(jobOffersProvider(jobId));
    final paymentAsync = ref.watch(jobPaymentProvider(jobId));
    final offerActionsState = ref.watch(offerActionsControllerProvider);
    final jobActionsState = ref.watch(jobActionsControllerProvider);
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
              onRetry: () {
                ref.invalidate(jobDetailProvider(jobId));
                ref.invalidate(jobOffersProvider(jobId));
              },
            ),
            data: (job) {
              final isAcceptedWorker = job.acceptedWorker != null &&
                  job.acceptedWorker!.workerId == authState.userId;

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(jobDetailProvider(jobId));
                  ref.invalidate(jobOffersProvider(jobId));
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isSplit = constraints.maxWidth >= 920;

                    final jobDetailsCard = AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  job.title,
                                  style: AppTextStyles.headlineMedium.copyWith(
                                    color: context.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              StatusChip(status: job.status.apiValue),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _WorkerDetailRow(
                            icon: Icons.person_outline,
                            label: context.l10n.roleCustomer,
                            value: job.customerName,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _WorkerDetailRow(
                            icon: Icons.handyman_outlined,
                            label: context.l10n.jobCategoryLabel,
                            value: job.category.localizedName(langCode),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _WorkerDetailRow(
                            icon: Icons.location_on_outlined,
                            label: context.l10n.jobAreaLabel,
                            value:
                                '${job.addressText} (${job.area.displayLabel})',
                          ),
                          if (job.preferredTime.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _WorkerDetailRow(
                              icon: Icons.schedule_outlined,
                              label: context.l10n.jobPreferredTimeLabel,
                              value: job.preferredTime,
                            ),
                          ],
                          if (job.budgetMin != null ||
                              job.budgetMax != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _WorkerDetailRow(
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
                    );

                    final workerActionsSection = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (job.customerPhone != null &&
                            job.customerPhone!.isNotEmpty) ...[
                          AppButton(
                            text:
                                '${context.l10n.jobContactCustomer} (${Formatters.phone(job.customerPhone!)})',
                            icon: const Icon(Icons.phone_outlined,
                                size: AppIconSizes.md),
                            onPressed: () => _callCustomer(job.customerPhone!),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (isAcceptedWorker &&
                            job.status == JobStatus.accepted) ...[
                          AppButton(
                            text: context.l10n.jobStartBtn,
                            variant: AppButtonVariant.secondary,
                            isLoading: jobActionsState.isLoading,
                            icon: const Icon(Icons.play_arrow_rounded,
                                size: AppIconSizes.md),
                            onPressed: () => _startJob(context, ref),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (isAcceptedWorker &&
                            job.status == JobStatus.completed)
                          paymentAsync.when(
                            loading: () => const LoadingView(),
                            error: (error, _) => ErrorView(
                              message: error is Failure
                                  ? error.message
                                  : error.toString(),
                              onRetry: () =>
                                  ref.invalidate(jobPaymentProvider(jobId)),
                            ),
                            data: (payment) {
                              if (payment == null || !payment.isCash) {
                                return const SizedBox.shrink();
                              }
                              if (payment.cashWorkerConfirmed) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: Text(
                                    payment.status == 'cash_collected'
                                        ? context.l10n.paymentCashCollected
                                        : context.l10n.workerCashConfirmWaiting,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                );
                              }
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: AppButton(
                                  text: context.l10n.workerConfirmCashBtn,
                                  variant: AppButtonVariant.secondary,
                                  onPressed: () =>
                                      _confirmCashReceived(context, ref),
                                ),
                              );
                            },
                          ),
                        myOfferAsync.when(
                          loading: () => const LoadingView(),
                          error: (_, __) => const SizedBox.shrink(),
                          data: (offers) {
                            if (offers.isNotEmpty) {
                              final myOffer = offers.first;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  OfferCard(
                                    offer: myOffer,
                                    onTap: () => showModalBottomSheet<void>(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor:
                                          context.colorScheme.surface,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(AppRadius.xl),
                                        ),
                                      ),
                                      builder: (_) => OfferDetailBottomSheet(
                                        offer: myOffer,
                                      ),
                                    ),
                                  ),
                                  if (myOffer.isPending &&
                                      job.isOpenForOffers) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    AppButton(
                                      text: context.l10n.offerWithdrawBtn,
                                      variant: AppButtonVariant.outline,
                                      isLoading: offerActionsState.isLoading,
                                      onPressed: () => _withdrawOffer(
                                          context, ref, myOffer.id),
                                    ),
                                  ],
                                ],
                              );
                            }

                            if (job.isOpenForOffers) {
                              return AppButton(
                                text: context.l10n.offerSendTitle,
                                variant: AppButtonVariant.secondary,
                                icon: const Icon(Icons.local_offer_outlined,
                                    size: AppIconSizes.md),
                                onPressed: () => _openSendOfferSheet(context),
                              );
                            }
                            return const SizedBox.shrink();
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
                                    flex: 6,
                                    child: FadeSlideIn(
                                      index: 0,
                                      child: jobDetailsCard,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xl),
                                  Expanded(
                                    flex: 6,
                                    child: FadeSlideIn(
                                      index: 1,
                                      child: workerActionsSection,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                            ]
                          : [
                              FadeSlideIn(index: 0, child: jobDetailsCard),
                              const SizedBox(height: AppSpacing.xl),
                              FadeSlideIn(
                                index: 1,
                                child: workerActionsSection,
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                            ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
      ),
    );
  }
}

class _WorkerDetailRow extends StatelessWidget {
  const _WorkerDetailRow({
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
