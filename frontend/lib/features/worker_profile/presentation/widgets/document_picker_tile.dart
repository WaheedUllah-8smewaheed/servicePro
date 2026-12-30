import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';
import 'package:mobile/core/utils/extensions.dart';

class DocumentPickerTile extends StatelessWidget {
  const DocumentPickerTile({
    super.key,
    required this.label,
    this.pickedFile,
    this.existingUrl,
    required this.onPicked,
    this.enabled = true,
  });

  final String label;
  final XFile? pickedFile;
  final String? existingUrl;
  final ValueChanged<XFile> onPicked;
  final bool enabled;

  Future<void> _pickImage() async {
    if (!enabled) return;
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: AppConfig.maxImageDimension.toDouble(),
      maxHeight: AppConfig.maxImageDimension.toDouble(),
      imageQuality: AppConfig.imageQuality,
    );
    if (file != null) {
      onPicked(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage =
        pickedFile != null || (existingUrl != null && existingUrl!.isNotEmpty);

    return InteractiveScale(
      onTap: enabled ? _pickImage : null,
      enabled: enabled,
      hoverScale: 1.01,
      pressScale: 0.985,
      child: InkWell(
        onTap: enabled ? _pickImage : null,
        borderRadius: AppRadius.roundedLg,
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            borderRadius: AppRadius.roundedLg,
            border: Border.all(
              color: hasImage
                  ? context.colorScheme.primary.withValues(alpha: 0.5)
                  : context.appColors.border,
              width: hasImage ? 1.5 : 1.0,
            ),
            boxShadow: context.appColors.cardShadows,
          ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(AppRadius.md),
                bottomStart: Radius.circular(AppRadius.md),
              ),
              child: SizedBox(
                width: 110,
                height: 110,
                child: _buildPreview(context),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.titleSmall.copyWith(
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          hasImage
                              ? Icons.check_circle_outline
                              : Icons.upload_file_outlined,
                          size: AppIconSizes.sm,
                          color: hasImage
                              ? context.statusColors.success
                              : context.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            hasImage
                                ? context.l10n.commonEdit
                                : context.l10n.commonSelect,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    if (pickedFile != null) {
      return kIsWeb
          ? Image.network(pickedFile!.path, fit: BoxFit.cover)
          : Image.file(File(pickedFile!.path), fit: BoxFit.cover);
    }
    if (existingUrl != null && existingUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: existingUrl!,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => Icon(
          Icons.broken_image_outlined,
          size: AppIconSizes.lg,
          color: context.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Container(
      color: context.colorScheme.surface,
      child: Icon(
        Icons.add_a_photo_outlined,
        size: AppIconSizes.lg,
        color: context.colorScheme.primary,
      ),
    );
  }
}
