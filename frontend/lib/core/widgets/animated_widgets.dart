import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:shimmer/shimmer.dart';

/// Staggered fade + slide (+ subtle scale) entrance animation that respects
/// OS reduced-motion preferences and always settles cleanly.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.delay,
    this.duration = AppMotion.normal,
    this.offsetY = 18.0,
    this.scaleBegin = 0.985,
  });

  final Widget child;
  final int index;
  final Duration? delay;
  final Duration duration;
  final double offsetY;
  final double scaleBegin;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.shouldReduceMotion(context)) {
      return child;
    }

    final effectiveDelay = delay ?? AppMotion.staggerDelay(index);
    return child
        .animate(delay: effectiveDelay)
        .fadeIn(
          duration: duration,
          curve: AppMotion.standard,
        )
        .moveY(
          begin: offsetY,
          end: 0,
          duration: duration,
          curve: AppMotion.standard,
        )
        .scale(
          begin: Offset(scaleBegin, scaleBegin),
          end: const Offset(1, 1),
          duration: duration,
          curve: AppMotion.standard,
        );
  }
}

/// Subtle hover lift + press scale micro-interaction for web and mobile.
class InteractiveScale extends StatefulWidget {
  const InteractiveScale({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.hoverScale = 1.015,
    this.pressScale = 0.975,
    this.hoverOffsetY = -2.0,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final double hoverScale;
  final double pressScale;
  final double hoverOffsetY;

  @override
  State<InteractiveScale> createState() => _InteractiveScaleState();
}

class _InteractiveScaleState extends State<InteractiveScale> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    final reduce = AppMotion.shouldReduceMotion(context);
    final duration = reduce ? Duration.zero : AppMotion.fast;

    final scale = !active || reduce
        ? 1.0
        : _pressed
            ? widget.pressScale
            : _hovered
                ? widget.hoverScale
                : 1.0;

    final translateY = !active || reduce
        ? 0.0
        : _pressed
            ? 0.0
            : _hovered
                ? widget.hoverOffsetY
                : 0.0;

    return MouseRegion(
      cursor: active ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: active ? (_) => setState(() => _hovered = true) : null,
      onExit: active
          ? (_) => setState(() {
                _hovered = false;
                _pressed = false;
              })
          : null,
      child: Listener(
        onPointerDown: active ? (_) => setState(() => _pressed = true) : null,
        onPointerUp: active ? (_) => setState(() => _pressed = false) : null,
        onPointerCancel: active ? (_) => setState(() => _pressed = false) : null,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.standard,
          transform: Matrix4.translationValues(0, translateY, 0),
          child: AnimatedScale(
            scale: scale,
            duration: duration,
            curve: AppMotion.standard,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Soft ambient gradient backdrop with subtle decorative glow orbs so pages
/// feel luminous and layered instead of flat blank canvases.
class AmbientBackdrop extends StatelessWidget {
  const AmbientBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final primaryAlpha = isDark ? 0.14 : 0.09;
    final blueAlpha = isDark ? 0.12 : 0.07;
    final accentAlpha = isDark ? 0.08 : 0.05;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Stack(
              children: [
                Positioned(
                  top: -120,
                  right: -90,
                  child: _GlowOrb(
                    size: 360,
                    color: context.colorScheme.primary
                        .withValues(alpha: primaryAlpha),
                  ),
                ),
                Positioned(
                  top: 220,
                  left: -130,
                  child: _GlowOrb(
                    size: 320,
                    color: AppColors.primaryBlue.withValues(alpha: blueAlpha),
                  ),
                ),
                Positioned(
                  bottom: -140,
                  right: 120,
                  child: _GlowOrb(
                    size: 300,
                    color: AppColors.secondaryWarm
                        .withValues(alpha: accentAlpha),
                  ),
                ),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// Branded hero banner card with signature gradient, decorative glass circles,
/// and soft colored glow shadow.
class GradientHeroBanner extends StatelessWidget {
  const GradientHeroBanner({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
    this.borderRadius = AppRadius.roundedXxl,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final LinearGradient? gradient;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final onPrimary = context.colorScheme.onPrimary;

    return Container(
      decoration: BoxDecoration(
        gradient: gradient ?? appColors.heroGradient,
        borderRadius: borderRadius,
        boxShadow: appColors.primaryGlow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned(
              top: -48,
              right: -36,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: onPrimary.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              bottom: -58,
              left: 48,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: onPrimary.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              top: 20,
              right: 110,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: onPrimary.withValues(alpha: 0.25),
                    width: 2,
                  ),
                ),
              ),
            ),
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact rounded gradient or tinted icon badge with soft shadow.
class GradientIconBadge extends StatelessWidget {
  const GradientIconBadge({
    super.key,
    required this.icon,
    this.size = 44,
    this.iconSize = AppIconSizes.md,
    this.gradient,
    this.backgroundColor,
    this.iconColor,
    this.borderRadius = AppRadius.roundedLg,
    this.shadow,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final LinearGradient? gradient;
  final Color? backgroundColor;
  final Color? iconColor;
  final BorderRadius borderRadius;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final useGradient = backgroundColor == null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: useGradient
            ? (gradient ?? context.appColors.primaryGradient)
            : null,
        color: backgroundColor,
        borderRadius: borderRadius,
        boxShadow: shadow ?? (useGradient ? context.appColors.primaryGlow : null),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? context.colorScheme.onPrimary,
      ),
    );
  }
}

/// Translucent pill badge designed for use inside [GradientHeroBanner].
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.colorScheme.onPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: onPrimary.withValues(alpha: 0.16),
        borderRadius: AppRadius.roundedFull,
        border: Border.all(
          color: onPrimary.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppIconSizes.sm, color: onPrimary),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall.copyWith(
                color: onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer placeholder box respecting theme light/dark tokens.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = AppRadius.roundedMd,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: appColors.shimmerBase,
        borderRadius: borderRadius,
      ),
    );

    if (AppMotion.shouldReduceMotion(context)) {
      return box;
    }

    return Shimmer.fromColors(
      baseColor: appColors.shimmerBase,
      highlightColor: appColors.shimmerHighlight,
      period: AppMotion.shimmer,
      child: box,
    );
  }
}

/// Card skeleton list for smoother loading states on feeds and jobs.
class ShimmerCardSkeleton extends StatelessWidget {
  const ShimmerCardSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        count,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            borderRadius: AppRadius.roundedXl,
            border: Border.all(color: context.appColors.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: ShimmerBox(height: 18)),
                  SizedBox(width: AppSpacing.lg),
                  ShimmerBox(width: 72, height: 22, borderRadius: AppRadius.roundedFull),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              ShimmerBox(width: 220, height: 14),
              SizedBox(height: AppSpacing.sm),
              ShimmerBox(width: 140, height: 14),
            ],
          ),
        ),
      ),
    );
  }
}
