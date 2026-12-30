import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    this.customLabel,
  });

  final String status;
  final String? customLabel;

  @override
  Widget build(BuildContext context) {
    final statusColors = context.statusColors;

    final (color, tint, label) = switch (status.toLowerCase()) {
      'posted' => (
          statusColors.statusPosted,
          statusColors.statusPostedTint,
          context.l10n.statusPosted,
        ),
      'offers_received' => (
          statusColors.statusOffersReceived,
          statusColors.statusOffersReceivedTint,
          context.l10n.statusOffersReceived,
        ),
      'accepted' => (
          statusColors.statusAccepted,
          statusColors.statusAcceptedTint,
          context.l10n.statusAccepted,
        ),
      'in_progress' => (
          statusColors.statusInProgress,
          statusColors.statusInProgressTint,
          context.l10n.statusInProgress,
        ),
      'completed' => (
          statusColors.statusCompleted,
          statusColors.statusCompletedTint,
          context.l10n.statusCompleted,
        ),
      'cancelled' => (
          statusColors.statusCancelled,
          statusColors.statusCancelledTint,
          context.l10n.statusCancelled,
        ),
      'disputed' => (
          statusColors.statusDisputed,
          statusColors.statusDisputedTint,
          context.l10n.statusDisputed,
        ),
      _ => (
          statusColors.statusCancelled,
          statusColors.statusCancelledTint,
          status,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: AppRadius.roundedFull,
        border: Border.all(
          color: color.withValues(alpha: 0.32),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs + 1),
          Text(
            customLabel ?? label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
