import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';

enum AppButtonVariant { primary, secondary, outline, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.width,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final Widget? icon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isEnabled = onPressed != null && !isLoading;

    final child = isLoading
        ? SizedBox(
            height: AppIconSizes.md,
            width: AppIconSizes.md,
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == AppButtonVariant.outline ||
                        variant == AppButtonVariant.text
                    ? colorScheme.primary
                    : colorScheme.onPrimary,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isEnabled
                        ? switch (variant) {
                            AppButtonVariant.primary => colorScheme.onPrimary,
                            AppButtonVariant.secondary =>
                              colorScheme.onSecondary,
                            AppButtonVariant.outline => colorScheme.primary,
                            AppButtonVariant.text => colorScheme.primary,
                          }
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );

    final buttonStyle = switch (variant) {
      AppButtonVariant.primary => ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: Size(width ?? double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedMd),
          elevation: AppElevation.none,
        ),
      AppButtonVariant.secondary => ElevatedButton.styleFrom(
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
          minimumSize: Size(width ?? double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedMd),
          elevation: AppElevation.none,
        ),
      AppButtonVariant.outline => OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(
              color: isEnabled ? colorScheme.primary : colorScheme.outline),
          minimumSize: Size(width ?? double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedMd),
        ),
      AppButtonVariant.text => TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: Size(width ?? double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedMd),
        ),
    };

    return SizedBox(
      width: width ?? double.infinity,
      height: AppSpacing.huge,
      child: switch (variant) {
        AppButtonVariant.primary ||
        AppButtonVariant.secondary =>
          ElevatedButton(
            onPressed: isEnabled ? onPressed : null,
            style: buttonStyle,
            child: child,
          ),
        AppButtonVariant.outline => OutlinedButton(
            onPressed: isEnabled ? onPressed : null,
            style: buttonStyle,
            child: child,
          ),
        AppButtonVariant.text => TextButton(
            onPressed: isEnabled ? onPressed : null,
            style: buttonStyle,
            child: child,
          ),
      },
    );
  }
}
