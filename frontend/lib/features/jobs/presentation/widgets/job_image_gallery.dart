import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/jobs/domain/entities/job_image_entity.dart';

class JobImageGallery extends StatelessWidget {
  const JobImageGallery({
    super.key,
    required this.images,
  });

  final List<JobImageEntity> images;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final img = images[index];
          return GestureDetector(
            onTap: () => _showImageDialog(context, img.imageUrl),
            child: ClipRRect(
              borderRadius: AppRadius.roundedMd,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerHighest,
                  border: Border.all(color: context.colorScheme.outline),
                  borderRadius: AppRadius.roundedMd,
                ),
                child: CachedNetworkImage(
                  imageUrl: img.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.colorScheme.primary,
                      ),
                    ),
                  ),
                  errorWidget: (_, __, ___) => Icon(
                    Icons.broken_image_outlined,
                    size: AppIconSizes.lg,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showImageDialog(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: context.colorScheme.surface,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        child: Stack(
          alignment: AlignmentDirectional.topEnd,
          children: [
            ClipRRect(
              borderRadius: AppRadius.roundedLg,
              child: InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: IconButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                icon: const Icon(Icons.close_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: context.colorScheme.surface,
                  foregroundColor: context.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
