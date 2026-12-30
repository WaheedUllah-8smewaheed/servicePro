import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/animated_widgets.dart';

class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin,
    this.onTap,
    this.borderColor,
    this.backgroundColor,
    this.borderRadius = AppRadius.roundedXl,
    this.gradient,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;
  final BorderRadius borderRadius;
  final Gradient? gradient;
  final bool elevated;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final colorScheme = context.colorScheme;
    final isInteractive = widget.onTap != null;
    final reduce = AppMotion.shouldReduceMotion(context);
    final duration = reduce ? Duration.zero : AppMotion.fast;

    final resolvedBorderColor = widget.borderColor ??
        (_hovered && isInteractive
            ? colorScheme.primary.withValues(alpha: 0.45)
            : appColors.border);

    final shadows = widget.elevated
        ? (_hovered && isInteractive
            ? appColors.primaryGlow
            : appColors.cardShadows)
        : null;

    final cardContent = AnimatedContainer(
      duration: duration,
      curve: AppMotion.standard,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: widget.gradient == null
            ? (widget.backgroundColor ?? colorScheme.surface)
            : null,
        gradient: widget.gradient,
        borderRadius: widget.borderRadius,
        border: Border.all(
          color: resolvedBorderColor,
          width: _hovered && isInteractive ? 1.4 : 1.0,
        ),
        boxShadow: shadows,
      ),
      child: Material(
        color: colorScheme.surface.withValues(alpha: 0),
        borderRadius: widget.borderRadius,
        child: isInteractive
            ? InkWell(
                onTap: widget.onTap,
                borderRadius: widget.borderRadius,
                splashColor: colorScheme.primary.withValues(alpha: 0.08),
                highlightColor: colorScheme.primary.withValues(alpha: 0.04),
                child: Padding(
                  padding: widget.padding,
                  child: widget.child,
                ),
              )
            : Padding(
                padding: widget.padding,
                child: widget.child,
              ),
      ),
    );

    if (!isInteractive) return cardContent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InteractiveScale(
        onTap: widget.onTap,
        hoverScale: 1.01,
        pressScale: 0.985,
        hoverOffsetY: -2.5,
        child: cardContent,
      ),
    );
  }
}
