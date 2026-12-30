import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/utils/formatters.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/core/widgets/rating_stars.dart';
import 'package:mobile/features/offers/domain/entities/offer_entity.dart';

class OfferDetailBottomSheet extends StatelessWidget {
  const OfferDetailBottomSheet({
    super.key,
    required this.offer,
    this.canAccept = false,
    this.isAcceptLoading = false,
    this.onAccept,
    this.onViewProfile,
    this.onCallWorker,
  });

  final OfferEntity offer;
  final bool canAccept;
  final bool isAcceptLoading;
  final VoidCallback? onAccept;
  final VoidCallback? onViewProfile;
  final VoidCallback? onCallWorker;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (offer.status) {
      OfferStatus.accepted => context.statusColors.statusAccepted,
      OfferStatus.rejected => context.colorScheme.error,
      OfferStatus.withdrawn => context.statusColors.statusCancelled,
      OfferStatus.pending => context.statusColors.statusOffersReceived,
    };

    final statusLabel = switch (offer.status) {
      OfferStatus.accepted => context.l10n.offerStatusAccepted,
      OfferStatus.rejected => context.l10n.offerStatusRejected,
      OfferStatus.withdrawn => context.l10n.offerStatusWithdrawn,
      OfferStatus.pending => context.l10n.offerStatusPending,
    };

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            context.l10n.offerDetailTitle,
                            style: AppTextStyles.titleLarge.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: AppRadius.roundedFull,
                            ),
                            child: Text(
                              statusLabel,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Worker summary header
                AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: AppSpacing.xl,
                        backgroundColor: context.colorScheme.primaryContainer,
                        backgroundImage: offer.workerPhotoUrl != null
                            ? CachedNetworkImageProvider(offer.workerPhotoUrl!)
                            : null,
                        child: offer.workerPhotoUrl == null
                            ? Icon(
                                Icons.engineering_rounded,
                                size: AppIconSizes.md,
                                color: context.colorScheme.primary,
                              )
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xxs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  offer.workerName,
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: context.colorScheme.onSurface,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        context.colorScheme.secondaryContainer,
                                    borderRadius: AppRadius.roundedSm,
                                  ),
                                  child: Text(
                                    offer.workerTier.toUpperCase(),
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: context
                                          .colorScheme.onSecondaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xxs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                RatingStars(
                                  rating: offer.workerRatingAvg,
                                  ratingCount: offer.workerRatingCount,
                                ),
                                Text(
                                  context.l10n.workerJobsCompletedLabel(
                                    offer.workerJobsCompleted,
                                  ),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Full offer details entered by worker
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _OfferDetailField(
                        icon: Icons.payments_outlined,
                        label: context.l10n.offerProposedPriceLabel,
                        value: Formatters.pkr(offer.price),
                        highlight: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _OfferDetailField(
                        icon: Icons.schedule_outlined,
                        label: context.l10n.offerEstimatedArrivalLabel,
                        value: offer.etaText,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _OfferDetailField(
                        icon: Icons.access_time_rounded,
                        label: context.l10n.offerSubmittedAtLabel,
                        value: Formatters.dateTime(offer.createdAt),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Divider(color: context.colorScheme.outlineVariant),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        context.l10n.offerMessageDetailsLabel,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        offer.message.isNotEmpty
                            ? offer.message
                            : context.l10n.offerNoMessage,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: offer.message.isNotEmpty
                              ? context.colorScheme.onSurface
                              : context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                if (canAccept && offer.isPending && onAccept != null) ...[
                  AppButton(
                    text: context.l10n.offerAcceptBtn,
                    isLoading: isAcceptLoading,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onAccept!();
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ] else if (offer.isAccepted &&
                    offer.workerPhone != null &&
                    offer.workerPhone!.isNotEmpty &&
                    onCallWorker != null) ...[
                  AppButton(
                    text: Formatters.phone(offer.workerPhone!),
                    variant: AppButtonVariant.secondary,
                    icon:
                        const Icon(Icons.phone_outlined, size: AppIconSizes.md),
                    onPressed: onCallWorker,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],

                if (onViewProfile != null)
                  AppButton(
                    text: context.l10n.offerViewWorkerProfile,
                    variant: AppButtonVariant.outline,
                    icon: const Icon(Icons.person_outline_rounded,
                        size: AppIconSizes.md),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onViewProfile!();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OfferDetailField extends StatelessWidget {
  const _OfferDetailField({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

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
                style: (highlight
                        ? AppTextStyles.titleLarge
                        : AppTextStyles.bodyLarge)
                    .copyWith(
                  color: highlight
                      ? context.colorScheme.primary
                      : context.colorScheme.onSurface,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
