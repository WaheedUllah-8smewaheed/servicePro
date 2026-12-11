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

class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.offer,
    this.canAccept = false,
    this.isAcceptLoading = false,
    this.onTap,
    this.onAccept,
    this.onCallWorker,
  });

  final OfferEntity offer;
  final bool canAccept;
  final bool isAcceptLoading;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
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

    return AppCard(
      onTap: onTap,
      borderColor: offer.isAccepted
          ? context.statusColors.statusAccepted
          : context.colorScheme.outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            offer.workerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: context.colorScheme.secondaryContainer,
                            borderRadius: AppRadius.roundedSm,
                          ),
                          child: Text(
                            offer.workerTier.toUpperCase(),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: context.colorScheme.onSecondaryContainer,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: context.colorScheme.primaryContainer,
                            borderRadius: AppRadius.roundedFull,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: AppIconSizes.xs,
                                color: context.colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Text(
                                context.l10n.workerBadgeVerified,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: context.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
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
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.pkr(offer.price),
                    style: AppTextStyles.titleLarge.copyWith(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    offer.etaText,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (offer.message.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              offer.message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
              if (canAccept && offer.isPending && onAccept != null)
                AppButton(
                  text: context.l10n.offerAcceptBtn,
                  width: 150,
                  isLoading: isAcceptLoading,
                  onPressed: onAccept,
                )
              else if (offer.isAccepted &&
                  offer.workerPhone != null &&
                  offer.workerPhone!.isNotEmpty &&
                  onCallWorker != null)
                AppButton(
                  text: Formatters.phone(offer.workerPhone!),
                  width: 170,
                  variant: AppButtonVariant.secondary,
                  icon: const Icon(Icons.phone_outlined, size: AppIconSizes.sm),
                  onPressed: onCallWorker,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
