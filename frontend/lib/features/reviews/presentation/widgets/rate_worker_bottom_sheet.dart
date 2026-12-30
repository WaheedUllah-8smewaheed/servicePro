import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/result.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/extensions.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/rating_stars.dart';
import 'package:mobile/features/reviews/presentation/providers/reviews_providers.dart';

class RateWorkerBottomSheet extends ConsumerStatefulWidget {
  const RateWorkerBottomSheet({
    super.key,
    required this.jobId,
    this.workerId,
  });

  final int jobId;
  final int? workerId;

  @override
  ConsumerState<RateWorkerBottomSheet> createState() =>
      _RateWorkerBottomSheetState();
}

class _RateWorkerBottomSheetState extends ConsumerState<RateWorkerBottomSheet> {
  final _commentController = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final result =
        await ref.read(reviewControllerProvider.notifier).submitReview(
              jobId: widget.jobId,
              rating: _rating,
              comment: _commentController.text.trim(),
              workerId: widget.workerId,
            );

    if (!mounted) return;
    switch (result) {
      case Success():
        context.showSuccessSnackBar(context.l10n.reviewSubmitSuccess);
        Navigator.of(context).pop(true);
      case Error(:final failure):
        context.showErrorSnackBar(failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(reviewControllerProvider).isLoading;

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
                    Text(
                      context.l10n.reviewTitle,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  context.l10n.reviewRatingPrompt,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: RatingStars(
                    rating: _rating.toDouble(),
                    size: AppIconSizes.xl,
                    onRatingChanged: isSubmitting
                        ? null
                        : (val) => setState(() => _rating = val),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  controller: _commentController,
                  label: context.l10n.reviewCommentLabel,
                  hint: context.l10n.reviewCommentHint,
                  maxLines: 4,
                  minLines: 3,
                  enabled: !isSubmitting,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  text: context.l10n.commonSubmit,
                  variant: AppButtonVariant.secondary,
                  isLoading: isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
