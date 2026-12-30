import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';

class ImagePickerGrid extends StatelessWidget {
  const ImagePickerGrid({
    super.key,
    required this.images,
    required this.onImagesChanged,
    this.maxImages = AppConfig.maxJobImages,
  });

  final List<XFile> images;
  final ValueChanged<List<XFile>> onImagesChanged;
  final int maxImages;

  Future<void> _pickImages(BuildContext context) async {
    final picker = ImagePicker();
    final remaining = maxImages - images.length;
    if (remaining <= 0) return;

    if (remaining == 1) {
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: AppConfig.maxImageDimension.toDouble(),
        maxHeight: AppConfig.maxImageDimension.toDouble(),
        imageQuality: AppConfig.imageQuality,
      );
      if (file != null) {
        onImagesChanged([...images, file]);
      }
    } else {
      final files = await picker.pickMultiImage(
        maxWidth: AppConfig.maxImageDimension.toDouble(),
        maxHeight: AppConfig.maxImageDimension.toDouble(),
        imageQuality: AppConfig.imageQuality,
        limit: remaining,
      );
      if (files.isNotEmpty) {
        final merged = [...images, ...files].take(maxImages).toList();
        onImagesChanged(merged);
      }
    }
  }

  void _removeImage(int index) {
    final updated = List<XFile>.from(images)..removeAt(index);
    onImagesChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = images.length < maxImages;
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        ...List.generate(images.length, (index) {
          final file = images[index];
          return FadeSlideIn(
            key: ValueKey(file.path),
            index: 0,
            offsetY: 8,
            scaleBegin: 0.9,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.roundedLg,
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                    boxShadow: appColors.cardShadows,
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.roundedLg,
                    child: kIsWeb
                        ? Image.network(file.path, fit: BoxFit.cover)
                        : Image.file(File(file.path), fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: -7,
                  right: -7,
                  child: InteractiveScale(
                    onTap: () => _removeImage(index),
                    hoverScale: 1.12,
                    pressScale: 0.9,
                    hoverOffsetY: 0,
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: appColors.accentGradient,
                          shape: BoxShape.circle,
                          boxShadow: appColors.accentGlow,
                          border: Border.all(
                            color: colorScheme.surface,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: colorScheme.onError,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        if (canAdd)
          InteractiveScale(
            onTap: () => _pickImages(context),
            hoverScale: 1.03,
            pressScale: 0.96,
            hoverOffsetY: -2,
            child: Material(
              color: colorScheme.surface.withValues(alpha: 0),
              borderRadius: AppRadius.roundedLg,
              child: InkWell(
                onTap: () => _pickImages(context),
                borderRadius: AppRadius.roundedLg,
                child: Container(
                  width: images.isEmpty ? 200 : 96,
                  height: 96,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.38),
                      width: 1.5,
                    ),
                    borderRadius: AppRadius.roundedLg,
                    color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                  ),
                  child: images.isEmpty
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const GradientIconBadge(
                              icon: Icons.add_a_photo_rounded,
                              size: 42,
                              iconSize: AppIconSizes.md,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Flexible(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Add Photos',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelLarge.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${images.length}/$maxImages uploaded',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_rounded,
                              size: AppIconSizes.lg,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${images.length}/$maxImages',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
