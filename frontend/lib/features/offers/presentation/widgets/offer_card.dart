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
          : context.appColors.border,
      backgroundColor: offer.isAccepted
          ? context.statusColors.statusAcceptedTint.withValues(alpha: 0.35)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: offer.isAccepted
                      ? context.appColors.successGradient
                      : context.appColors.primaryGradient,
                ),
                child: CircleAvatar(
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
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs + 2,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            gradient: context.appColors.accentGradient,
                            borderRadius: AppRadius.roundedFull,
                          ),
                          child: Text(
                            offer.workerTier.toUpperCase(),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: context.colorScheme.onSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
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
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer
                      .withValues(alpha: 0.65),
                  borderRadius: AppRadius.roundedMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.pkr(offer.price),
                      style: AppTextStyles.titleMedium.copyWith(
                        color: context.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      offer.etaText,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (offer.message.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: AppRadius.roundedMd,
              ),
              child: Text(
                offer.message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: AppRadius.roundedFull,
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.3),
                  ),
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
                  width: 155,
                  isLoading: isAcceptLoading,
                  icon: const Icon(Icons.check_rounded, size: AppIconSizes.sm),
                  onPressed: onAccept,
                )
              else if (offer.isAccepted &&
                  offer.workerPhone != null &&
                  offer.workerPhone!.isNotEmpty &&
                  onCallWorker != null)
                AppButton(
                  text: Formatters.phone(offer.workerPhone!),
                  width: 175,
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
