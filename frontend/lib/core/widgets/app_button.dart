import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';

enum AppButtonVariant { primary, secondary, outline, text }

class AppButton extends StatefulWidget {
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
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appColors = context.appColors;
    final isEnabled = widget.onPressed != null && !widget.isLoading;
    final reduce = AppMotion.shouldReduceMotion(context);
    final duration = reduce ? Duration.zero : AppMotion.fast;

    final isFilled = widget.variant == AppButtonVariant.primary ||
        widget.variant == AppButtonVariant.secondary;

    final fgColor = isEnabled
        ? switch (widget.variant) {
            AppButtonVariant.primary => colorScheme.onPrimary,
            AppButtonVariant.secondary => colorScheme.onSecondary,
            AppButtonVariant.outline => colorScheme.primary,
            AppButtonVariant.text => colorScheme.primary,
          }
        : colorScheme.onSurfaceVariant;

    final content = AnimatedSwitcher(
      duration: duration,
      child: widget.isLoading
          ? SizedBox(
              key: const ValueKey('loading'),
              height: AppIconSizes.md,
              width: AppIconSizes.md,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isFilled ? colorScheme.onPrimary : colorScheme.primary,
                ),
              ),
            )
          : Row(
              key: const ValueKey('content'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  IconTheme(
                    data: IconThemeData(color: fgColor, size: AppIconSizes.md),
                    child: widget.icon!,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    widget.text,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
    );

    if (isFilled) {
      final gradient = widget.variant == AppButtonVariant.primary
          ? appColors.primaryGradient
          : appColors.accentGradient;
      final glow = widget.variant == AppButtonVariant.primary
          ? appColors.primaryGlow
          : appColors.accentGlow;

      return InteractiveScale(
        onTap: isEnabled ? widget.onPressed : null,
        enabled: isEnabled,
        hoverScale: 1.01,
        pressScale: 0.975,
        hoverOffsetY: -1.5,
        child: MouseRegion(
          onEnter: isEnabled ? (_) => setState(() => _hovered = true) : null,
          onExit: isEnabled ? (_) => setState(() => _hovered = false) : null,
          child: AnimatedContainer(
            duration: duration,
            width: widget.width ?? double.infinity,
            constraints: const BoxConstraints(minHeight: 52),
            decoration: BoxDecoration(
              gradient: isEnabled ? gradient : null,
              color: isEnabled ? null : colorScheme.surfaceContainerHighest,
              borderRadius: AppRadius.roundedFull,
              boxShadow: isEnabled
                  ? [
                      for (final s in glow)
                        s.copyWith(
                          blurRadius:
                              _hovered ? s.blurRadius + 8 : s.blurRadius,
                          offset: Offset(0, _hovered ? 10 : s.offset.dy),
                        ),
                    ]
                  : null,
            ),
            child: Material(
              color: colorScheme.surface.withValues(alpha: 0),
              borderRadius: AppRadius.roundedFull,
              child: InkWell(
                borderRadius: AppRadius.roundedFull,
                onTap: isEnabled ? widget.onPressed : null,
                splashColor: colorScheme.onPrimary.withValues(alpha: 0.22),
                highlightColor: colorScheme.onPrimary.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Center(child: content),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final buttonStyle = switch (widget.variant) {
      AppButtonVariant.outline => OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          backgroundColor: _hovered && isEnabled
              ? colorScheme.primaryContainer.withValues(alpha: 0.45)
              : null,
          side: BorderSide(
            color: isEnabled
                ? (_hovered ? colorScheme.primary : appColors.border)
                : colorScheme.outline,
            width: 1.5,
          ),
          minimumSize: Size(widget.width ?? double.infinity, 52),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedFull),
        ),
      AppButtonVariant.text => TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          backgroundColor: _hovered && isEnabled
              ? colorScheme.primaryContainer.withValues(alpha: 0.35)
              : null,
          minimumSize: Size(widget.width ?? double.infinity, 48),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedFull),
        ),
      _ => const ButtonStyle(),
    };

    return MouseRegion(
      onEnter: isEnabled ? (_) => setState(() => _hovered = true) : null,
      onExit: isEnabled ? (_) => setState(() => _hovered = false) : null,
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.variant == AppButtonVariant.text ? 48 : 52,
        child: widget.variant == AppButtonVariant.outline
            ? OutlinedButton(
                onPressed: isEnabled ? widget.onPressed : null,
                style: buttonStyle,
                child: content,
              )
            : TextButton(
                onPressed: isEnabled ? widget.onPressed : null,
                style: buttonStyle,
                child: content,
              ),
      ),
    );
  }
}
