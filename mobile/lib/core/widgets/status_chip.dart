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

    final (color, label) = switch (status.toLowerCase()) {
      'posted' => (statusColors.statusPosted, context.l10n.statusPosted),
      'offers_received' => (
          statusColors.statusOffersReceived,
          context.l10n.statusOffersReceived
        ),
      'accepted' => (statusColors.statusAccepted, context.l10n.statusAccepted),
      'in_progress' => (
          statusColors.statusInProgress,
          context.l10n.statusInProgress
        ),
      'completed' => (
          statusColors.statusCompleted,
          context.l10n.statusCompleted
        ),
      'cancelled' => (
          statusColors.statusCancelled,
          context.l10n.statusCancelled
        ),
      'disputed' => (statusColors.statusDisputed, context.l10n.statusDisputed),
      _ => (statusColors.statusCancelled, status),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.roundedFull,
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1.0,
        ),
      ),
      child: Text(
        customLabel ?? label,
        style: AppTextStyles.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
