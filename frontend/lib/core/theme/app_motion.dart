import 'package:flutter/material.dart';

/// Centralized motion tokens and accessibility reduce-motion helpers.
abstract final class AppMotion {
  // Durations
  static const Duration zero = Duration.zero;
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration hero = Duration(milliseconds: 650);
  static const Duration shimmer = Duration(milliseconds: 1400);
  static const Duration staggerStep = Duration(milliseconds: 55);

  // Curves
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubic;
  static const Curve decelerate = Curves.decelerate;
  static const Curve bouncy = Curves.easeOutBack;
  static const Curve playful = Curves.easeInOutBack;

  /// Returns true when OS / user accessibility requests reduced motion.
  static bool shouldReduceMotion(BuildContext context) {
    final mq = MediaQuery.maybeOf(context);
    return mq?.disableAnimations ?? false;
  }

  /// Returns [normal] unless reduced-motion is enabled, in which case returns
  /// [Duration.zero] (or [instant] when [minimumIfReduced] is provided).
  static Duration duration(
    BuildContext context,
    Duration normal, {
    Duration minimumIfReduced = Duration.zero,
  }) {
    return shouldReduceMotion(context) ? minimumIfReduced : normal;
  }

  /// Computes a bounded staggered delay for list/grid entrance animations.
  static Duration staggerDelay(
    int index, {
    Duration step = staggerStep,
    int maxItems = 8,
  }) {
    final clampedIndex = index.clamp(0, maxItems);
    return Duration(milliseconds: step.inMilliseconds * clampedIndex);
  }
}
