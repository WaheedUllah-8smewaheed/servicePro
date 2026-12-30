import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';

class VerificationBanner extends StatelessWidget {
  const VerificationBanner({
    super.key,
    required this.profile,
    this.onUploadPressed,
  });

  final WorkerProfileEntity profile;
  final VoidCallback? onUploadPressed;

  @override
  Widget build(BuildContext context) {
    if (profile.isVerified) return const SizedBox.shrink();

    final statusColors = context.statusColors;
    final isRejected = profile.isRejected;
    final color = isRejected ? context.colorScheme.error : statusColors.warning;

    final message = isRejected
        ? context.l10n.workerVerificationRejected(
            profile.rejectionReason.isNotEmpty
                ? profile.rejectionReason
                : context.l10n.errorGeneric,
          )
        : profile.hasVerificationDocuments
            ? context.l10n.workerVerificationPending
            : context.l10n.workerVerificationPrompt;
    final title = profile.isPending && profile.hasVerificationDocuments
        ? context.l10n.workerVerificationInProgressTitle
        : context.l10n.workerVerificationTitle;
    final actionLabel = isRejected
        ? context.l10n.workerUpdateDocumentsBtn
        : profile.hasVerificationDocuments
            ? context.l10n.workerViewVerificationStatus
            : context.l10n.workerCompleteProfileBtn;

    return AppCard(
      borderColor: color.withValues(alpha: 0.5),
      backgroundColor: color.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GradientIconBadge(
                icon: isRejected
                    ? Icons.error_outline_rounded
                    : Icons.verified_user_outlined,
                size: 42,
                iconSize: AppIconSizes.md,
                backgroundColor: color.withValues(alpha: 0.16),
                iconColor: color,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          if (onUploadPressed != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              text: actionLabel,
              variant: AppButtonVariant.secondary,
              onPressed: onUploadPressed,
            ),
          ],
        ],
      ),
    );
  }
}
