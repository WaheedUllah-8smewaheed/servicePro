import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';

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

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        ...List.generate(images.length, (index) {
          final file = images[index];
          return Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: AppRadius.roundedMd,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: context.colorScheme.outline),
                    borderRadius: AppRadius.roundedMd,
                  ),
                  child: kIsWeb
                      ? Image.network(file.path, fit: BoxFit.cover)
                      : Image.file(File(file.path), fit: BoxFit.cover),
                ),
              ),
              Positioned(
                top: -6,
                right: -6,
                child: GestureDetector(
                  onTap: () => _removeImage(index),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xxs),
                    decoration: BoxDecoration(
                      color: context.colorScheme.error,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: AppIconSizes.xs,
                      color: context.colorScheme.onError,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
        if (canAdd)
          InkWell(
            onTap: () => _pickImages(context),
            borderRadius: AppRadius.roundedMd,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                border: Border.all(
                  color: context.colorScheme.outline,
                  style: BorderStyle.solid,
                ),
                borderRadius: AppRadius.roundedMd,
                color: context.colorScheme.surfaceContainerHighest,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: AppIconSizes.lg,
                    color: context.colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${images.length}/$maxImages',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
