import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.size = AppIconSizes.sm,
    this.ratingCount,
    this.onRatingChanged,
  });

  final double rating;
  final int maxRating;
  final double size;
  final int? ratingCount;
  final ValueChanged<int>? onRatingChanged;

  @override
  Widget build(BuildContext context) {
    final starColor = context.statusColors.ratingStar;
    final isInteractive = onRatingChanged != null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(maxRating, (index) {
            final starNumber = index + 1;
            final isFilled = rating >= starNumber;
            final isHalf = rating >= (starNumber - 0.5) && !isFilled;

            final icon = Icon(
              isFilled
                  ? Icons.star
                  : (isHalf ? Icons.star_half : Icons.star_border),
              color: starColor,
              size: size,
            );

            if (isInteractive) {
              return GestureDetector(
                onTap: () => onRatingChanged!(starNumber),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                  child: icon,
                ),
              );
            }

            return icon;
          }),
        ),
        if (ratingCount != null) ...[
          const SizedBox(width: AppSpacing.xs),
          Text(
            '(${ratingCount!})',
            style: AppTextStyles.bodySmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
