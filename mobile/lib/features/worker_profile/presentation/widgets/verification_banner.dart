import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_card.dart';
import 'package:mobile/features/worker_profile/domain/entities/worker_profile_entity.dart';

class VerificationBanner extends StatelessWidget {
  const VerificationBanner({
    super.key,
    required this.profile,
    required this.onUploadPressed,
  });

  final WorkerProfileEntity profile;
  final VoidCallback onUploadPressed;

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
        : (profile.hasUploadedDocuments
            ? context.l10n.workerVerificationPending
            : context.l10n.workerVerificationPrompt);

    return AppCard(
      borderColor: color.withValues(alpha: 0.5),
      backgroundColor: color.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isRejected
                    ? Icons.error_outline_rounded
                    : Icons.verified_user_outlined,
                size: AppIconSizes.lg,
                color: color,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  context.l10n.workerVerificationTitle,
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
          const SizedBox(height: AppSpacing.md),
          AppButton(
            text: context.l10n.workerUploadDocsBtn,
            variant: AppButtonVariant.secondary,
            onPressed: onUploadPressed,
          ),
        ],
      ),
    );
  }
}
