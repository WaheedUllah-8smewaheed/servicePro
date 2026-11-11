import 'package:flutter/material.dart';

/// THE ONLY place colors, gradients, and color-tinted shadows are defined in the entire codebase.
/// All hex codes, Color(...) instances, gradients, and shadow tokens reside here.
abstract final class AppColors {
  // Brand Primary Palette (Electric Indigo -> Vivid Blue)
  static const Color primary = Color(0xFF6C4DFF);
  static const Color primaryBlue = Color(0xFF3D8BFF);
  static const Color primaryDark = Color(0xFF4B2ED5);
  static const Color primaryLight = Color(0xFFEDE9FF);
  static const Color primaryLightDarkMode = Color(0xFF28205C);

  // Brand Warm Accent Palette (Vibrant Orange -> Coral Pink)
  static const Color secondary = Color(0xFFFF6B4A);
  static const Color secondaryWarm = Color(0xFFFF8A3D);
  static const Color secondaryCoral = Color(0xFFFF4D6D);
  static const Color secondaryDark = Color(0xFFD93B58);
  static const Color secondaryLight = Color(0xFFFFEAE4);
  static const Color secondaryLightDarkMode = Color(0xFF3A1D24);

  // Light Theme Surfaces (Soft Lavender / Pearl — never flat grey)
  static const Color backgroundLight = Color(0xFFF6F4FF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFEEEAFE);
  static const Color textPrimaryLight = Color(0xFF14112B);
  static const Color textSecondaryLight = Color(0xFF605B7D);
  static const Color borderLight = Color(0xFFE1DAFC);
  static const Color dividerLight = Color(0xFFEBE7FA);

  // Dark Theme Surfaces (Deep Indigo-Navy with luminous accents)
  static const Color backgroundDark = Color(0xFF090B1A);
  static const Color surfaceDark = Color(0xFF12152E);
  static const Color surfaceVariantDark = Color(0xFF1B2042);
  static const Color textPrimaryDark = Color(0xFFF7F7FF);
  static const Color textSecondaryDark = Color(0xFFA4A8C9);
  static const Color borderDark = Color(0xFF2B315C);
  static const Color dividerDark = Color(0xFF1F2447);

  // Text on Saturated / Brand Colors
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // Supporting Semantic Colors (Teal/Mint, Amber, Coral, Sky)
  static const Color success = Color(0xFF10B981);
  static const Color successMint = Color(0xFF2DD4BF);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color successDarkTint = Color(0xFF0D2E29);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningDarkTint = Color(0xFF2E230B);

  static const Color error = Color(0xFFFF4D6D);
  static const Color errorLight = Color(0xFFFFE4E9);
  static const Color errorDarkTint = Color(0xFF31121B);

  static const Color info = Color(0xFF0EA5E9);
  static const Color infoLight = Color(0xFFE0F2FE);
  static const Color infoDarkTint = Color(0xFF0E2538);

  // Job Status Colors & Soft Tints (Light Mode)
  static const Color statusPosted = Color(0xFF0EA5E9);
  static const Color statusPostedTint = Color(0xFFE0F2FE);

  static const Color statusOffersReceived = Color(0xFF7C3AED);
  static const Color statusOffersReceivedTint = Color(0xFFEDE9FE);

  static const Color statusAccepted = Color(0xFF0D9488);
  static const Color statusAcceptedTint = Color(0xFFCCFBF1);

  static const Color statusInProgress = Color(0xFFF59E0B);
  static const Color statusInProgressTint = Color(0xFFFEF3C7);

  static const Color statusCompleted = Color(0xFF10B981);
  static const Color statusCompletedTint = Color(0xFFD1FAE5);

  static const Color statusCancelled = Color(0xFF64748B);
  static const Color statusCancelledTint = Color(0xFFF1F5F9);

  static const Color statusDisputed = Color(0xFFF43F5E);
  static const Color statusDisputedTint = Color(0xFFFFE4E6);

  // Job Status Colors & Soft Tints (Dark Mode)
  static const Color statusPostedDark = Color(0xFF38BDF8);
  static const Color statusPostedDarkTint = Color(0xFF0F2940);

  static const Color statusOffersReceivedDark = Color(0xFFA78BFA);
  static const Color statusOffersReceivedDarkTint = Color(0xFF241B44);

  static const Color statusAcceptedDark = Color(0xFF2DD4BF);
  static const Color statusAcceptedDarkTint = Color(0xFF0D2E2C);

  static const Color statusInProgressDark = Color(0xFFFBBF24);
  static const Color statusInProgressDarkTint = Color(0xFF2F230C);

  static const Color statusCompletedDark = Color(0xFF34D399);
  static const Color statusCompletedDarkTint = Color(0xFF0D2F24);

  static const Color statusCancelledDark = Color(0xFF94A3B8);
  static const Color statusCancelledDarkTint = Color(0xFF1E2438);

  static const Color statusDisputedDark = Color(0xFFFB7185);
  static const Color statusDisputedDarkTint = Color(0xFF331420);

  // Service Category Colors + Tints (Light & Dark)
  static const Color categoryPlumber = Color(0xFF2563EB);
  static const Color categoryPlumberDark = Color(0xFF60A5FA);
  static const Color categoryPlumberTint = Color(0xFFDBEAFE);
  static const Color categoryPlumberDarkTint = Color(0xFF152544);

  static const Color categoryElectrician = Color(0xFFF59E0B);
  static const Color categoryElectricianDark = Color(0xFFFBBF24);
  static const Color categoryElectricianTint = Color(0xFFFEF3C7);
  static const Color categoryElectricianDarkTint = Color(0xFF2E220D);

  static const Color categoryAc = Color(0xFF06B6D4);
  static const Color categoryAcDark = Color(0xFF22D3EE);
  static const Color categoryAcTint = Color(0xFFCFFAFE);
  static const Color categoryAcDarkTint = Color(0xFF0D2B36);

  static const Color categoryCleaner = Color(0xFF10B981);
  static const Color categoryCleanerDark = Color(0xFF34D399);
  static const Color categoryCleanerTint = Color(0xFFD1FAE5);
  static const Color categoryCleanerDarkTint = Color(0xFF0E2C23);

  static const Color categoryCarpenter = Color(0xFFEA580C);
  static const Color categoryCarpenterDark = Color(0xFFFB923C);
  static const Color categoryCarpenterTint = Color(0xFFFFEDD5);
  static const Color categoryCarpenterDarkTint = Color(0xFF301E11);

  static const Color categoryPainter = Color(0xFFEC4899);
  static const Color categoryPainterDark = Color(0xFFF472B6);
  static const Color categoryPainterTint = Color(0xFFFCE7F3);
  static const Color categoryPainterDarkTint = Color(0xFF311528);

  // Glassmorphism / Overlays / Shimmer / Star
  static const Color transparent = Color(0x00000000);
  static const Color glassLight = Color(0xB8FFFFFF);
  static const Color glassLightSecondary = Color(0x52FFFFFF);
  static const Color glassBorderLight = Color(0x80FFFFFF);
  static const Color glassDark = Color(0x9E191E3D);
  static const Color glassDarkSecondary = Color(0x4D252C57);
  static const Color glassBorderDark = Color(0x40FFFFFF);

  static const Color shimmerBaseLight = Color(0xFFE7E2FA);
  static const Color shimmerHighlightLight = Color(0xFFFBF9FF);
  static const Color shimmerBaseDark = Color(0xFF191E3B);
  static const Color shimmerHighlightDark = Color(0xFF2A315D);

  static const Color ratingStar = Color(0xFFFFB020);

  // Hero Gradient Dark Mode Stops
  static const Color heroDarkStart = Color(0xFF4326C9);
  static const Color heroDarkMid = Color(0xFF5D3FFF);
  static const Color heroDarkEnd = Color(0xFF2563EB);

  // Colored Shadow Tokens
  static const Color shadowIndigoLight = Color(0x266C4DFF);
  static const Color shadowIndigoDark = Color(0x47000000);
  static const Color shadowAccent = Color(0x38FF4D6D);
  static const Color shadowSuccess = Color(0x3310B981);

  // Signature Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryBlue],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryWarm, secondaryCoral],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [success, successMint],
  );

  static const LinearGradient heroGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, primaryBlue],
  );

  static const LinearGradient heroGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroDarkStart, heroDarkMid, heroDarkEnd],
  );

  static const LinearGradient glassGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [glassLight, glassLightSecondary],
  );

  static const LinearGradient glassGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [glassDark, glassDarkSecondary],
  );

  // Soft Colored Shadows
  static List<BoxShadow> get primaryGlow => const [
        BoxShadow(
          color: shadowIndigoLight,
          blurRadius: 20,
          offset: Offset(0, 8),
          spreadRadius: -2,
        ),
      ];

  static List<BoxShadow> get accentGlow => const [
        BoxShadow(
          color: shadowAccent,
          blurRadius: 20,
          offset: Offset(0, 8),
          spreadRadius: -2,
        ),
      ];

  static List<BoxShadow> get successGlow => const [
        BoxShadow(
          color: shadowSuccess,
          blurRadius: 18,
          offset: Offset(0, 6),
          spreadRadius: -2,
        ),
      ];

  static List<BoxShadow> get cardShadowLight => const [
        BoxShadow(
          color: shadowIndigoLight,
          blurRadius: 18,
          offset: Offset(0, 8),
          spreadRadius: -6,
        ),
      ];

  static List<BoxShadow> get cardShadowDark => const [
        BoxShadow(
          color: shadowIndigoDark,
          blurRadius: 22,
          offset: Offset(0, 10),
          spreadRadius: -4,
        ),
      ];

  static List<BoxShadow> coloredShadow(Color color, {double opacity = 0.22}) =>
      [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: 18,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
      ];

  static Color categoryColor(String slug, {bool isDark = false}) {
    final normalized = slug.toLowerCase().trim();
    if (normalized.contains('plumb')) {
      return isDark ? categoryPlumberDark : categoryPlumber;
    }
    if (normalized.contains('electr')) {
      return isDark ? categoryElectricianDark : categoryElectrician;
    }
    if (normalized.contains('ac') || normalized.contains('cool')) {
      return isDark ? categoryAcDark : categoryAc;
    }
    if (normalized.contains('clean')) {
      return isDark ? categoryCleanerDark : categoryCleaner;
    }
    if (normalized.contains('carpent') || normalized.contains('wood')) {
      return isDark ? categoryCarpenterDark : categoryCarpenter;
    }
    if (normalized.contains('paint')) {
      return isDark ? categoryPainterDark : categoryPainter;
    }

    final palette = isDark
        ? const [
            categoryPlumberDark,
            categoryElectricianDark,
            categoryAcDark,
            categoryCleanerDark,
            categoryCarpenterDark,
            categoryPainterDark,
          ]
        : const [
            categoryPlumber,
            categoryElectrician,
            categoryAc,
            categoryCleaner,
            categoryCarpenter,
            categoryPainter,
          ];
    final idx =
        normalized.codeUnits.fold<int>(0, (a, b) => a + b) % palette.length;
    return palette[idx];
  }

  static Color categoryTint(String slug, {bool isDark = false}) {
    final normalized = slug.toLowerCase().trim();
    if (normalized.contains('plumb')) {
      return isDark ? categoryPlumberDarkTint : categoryPlumberTint;
    }
    if (normalized.contains('electr')) {
      return isDark ? categoryElectricianDarkTint : categoryElectricianTint;
    }
    if (normalized.contains('ac') || normalized.contains('cool')) {
      return isDark ? categoryAcDarkTint : categoryAcTint;
    }
    if (normalized.contains('clean')) {
      return isDark ? categoryCleanerDarkTint : categoryCleanerTint;
    }
    if (normalized.contains('carpent') || normalized.contains('wood')) {
      return isDark ? categoryCarpenterDarkTint : categoryCarpenterTint;
    }
    if (normalized.contains('paint')) {
      return isDark ? categoryPainterDarkTint : categoryPainterTint;
    }

    final tints = isDark
        ? const [
            categoryPlumberDarkTint,
            categoryElectricianDarkTint,
            categoryAcDarkTint,
            categoryCleanerDarkTint,
            categoryCarpenterDarkTint,
            categoryPainterDarkTint,
          ]
        : const [
            categoryPlumberTint,
            categoryElectricianTint,
            categoryAcTint,
            categoryCleanerTint,
            categoryCarpenterTint,
            categoryPainterTint,
          ];
    final idx =
        normalized.codeUnits.fold<int>(0, (a, b) => a + b) % tints.length;
    return tints[idx];
  }
}

/// ThemeExtension exposing semantic status colors, tints, gradients, shimmer,
/// glassmorphism, and colored shadow tokens without violating the centralized color rule.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.statusPosted,
    required this.statusPostedTint,
    required this.statusOffersReceived,
    required this.statusOffersReceivedTint,
    required this.statusAccepted,
    required this.statusAcceptedTint,
    required this.statusInProgress,
    required this.statusInProgressTint,
    required this.statusCompleted,
    required this.statusCompletedTint,
    required this.statusCancelled,
    required this.statusCancelledTint,
    required this.statusDisputed,
    required this.statusDisputedTint,
    required this.success,
    required this.successTint,
    required this.warning,
    required this.warningTint,
    required this.info,
    required this.infoTint,
    required this.errorTint,
    required this.ratingStar,
    required this.surfaceVariant,
    required this.border,
    required this.textSecondary,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.glassBorder,
    required this.primaryGradient,
    required this.accentGradient,
    required this.successGradient,
    required this.heroGradient,
    required this.glassGradient,
    required this.cardShadows,
    required this.primaryGlow,
    required this.accentGlow,
  });

  final Color statusPosted;
  final Color statusPostedTint;
  final Color statusOffersReceived;
  final Color statusOffersReceivedTint;
  final Color statusAccepted;
  final Color statusAcceptedTint;
  final Color statusInProgress;
  final Color statusInProgressTint;
  final Color statusCompleted;
  final Color statusCompletedTint;
  final Color statusCancelled;
  final Color statusCancelledTint;
  final Color statusDisputed;
  final Color statusDisputedTint;
  final Color success;
  final Color successTint;
  final Color warning;
  final Color warningTint;
  final Color info;
  final Color infoTint;
  final Color errorTint;
  final Color ratingStar;
  final Color surfaceVariant;
  final Color border;
  final Color textSecondary;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final Color glassBorder;
  final LinearGradient primaryGradient;
  final LinearGradient accentGradient;
  final LinearGradient successGradient;
  final LinearGradient heroGradient;
  final LinearGradient glassGradient;
  final List<BoxShadow> cardShadows;
  final List<BoxShadow> primaryGlow;
  final List<BoxShadow> accentGlow;

  static final light = AppColorsExtension(
    statusPosted: AppColors.statusPosted,
    statusPostedTint: AppColors.statusPostedTint,
    statusOffersReceived: AppColors.statusOffersReceived,
    statusOffersReceivedTint: AppColors.statusOffersReceivedTint,
    statusAccepted: AppColors.statusAccepted,
    statusAcceptedTint: AppColors.statusAcceptedTint,
    statusInProgress: AppColors.statusInProgress,
    statusInProgressTint: AppColors.statusInProgressTint,
    statusCompleted: AppColors.statusCompleted,
    statusCompletedTint: AppColors.statusCompletedTint,
    statusCancelled: AppColors.statusCancelled,
    statusCancelledTint: AppColors.statusCancelledTint,
    statusDisputed: AppColors.statusDisputed,
    statusDisputedTint: AppColors.statusDisputedTint,
    success: AppColors.success,
    successTint: AppColors.successLight,
    warning: AppColors.warning,
    warningTint: AppColors.warningLight,
    info: AppColors.info,
    infoTint: AppColors.infoLight,
    errorTint: AppColors.errorLight,
    ratingStar: AppColors.ratingStar,
    surfaceVariant: AppColors.surfaceVariantLight,
    border: AppColors.borderLight,
    textSecondary: AppColors.textSecondaryLight,
    shimmerBase: AppColors.shimmerBaseLight,
    shimmerHighlight: AppColors.shimmerHighlightLight,
    glassBorder: AppColors.glassBorderLight,
    primaryGradient: AppColors.primaryGradient,
    accentGradient: AppColors.accentGradient,
    successGradient: AppColors.successGradient,
    heroGradient: AppColors.heroGradientLight,
    glassGradient: AppColors.glassGradientLight,
    cardShadows: AppColors.cardShadowLight,
    primaryGlow: AppColors.primaryGlow,
    accentGlow: AppColors.accentGlow,
  );

  static final dark = AppColorsExtension(
    statusPosted: AppColors.statusPostedDark,
    statusPostedTint: AppColors.statusPostedDarkTint,
    statusOffersReceived: AppColors.statusOffersReceivedDark,
    statusOffersReceivedTint: AppColors.statusOffersReceivedDarkTint,
    statusAccepted: AppColors.statusAcceptedDark,
    statusAcceptedTint: AppColors.statusAcceptedDarkTint,
    statusInProgress: AppColors.statusInProgressDark,
    statusInProgressTint: AppColors.statusInProgressDarkTint,
    statusCompleted: AppColors.statusCompletedDark,
    statusCompletedTint: AppColors.statusCompletedDarkTint,
    statusCancelled: AppColors.statusCancelledDark,
    statusCancelledTint: AppColors.statusCancelledDarkTint,
    statusDisputed: AppColors.statusDisputedDark,
    statusDisputedTint: AppColors.statusDisputedDarkTint,
    success: AppColors.successMint,
    successTint: AppColors.successDarkTint,
    warning: AppColors.statusInProgressDark,
    warningTint: AppColors.warningDarkTint,
    info: AppColors.statusPostedDark,
    infoTint: AppColors.infoDarkTint,
    errorTint: AppColors.errorDarkTint,
    ratingStar: AppColors.ratingStar,
    surfaceVariant: AppColors.surfaceVariantDark,
    border: AppColors.borderDark,
    textSecondary: AppColors.textSecondaryDark,
    shimmerBase: AppColors.shimmerBaseDark,
    shimmerHighlight: AppColors.shimmerHighlightDark,
    glassBorder: AppColors.glassBorderDark,
    primaryGradient: AppColors.primaryGradient,
    accentGradient: AppColors.accentGradient,
    successGradient: AppColors.successGradient,
    heroGradient: AppColors.heroGradientDark,
    glassGradient: AppColors.glassGradientDark,
    cardShadows: AppColors.cardShadowDark,
    primaryGlow: AppColors.primaryGlow,
    accentGlow: AppColors.accentGlow,
  );

  @override
  AppColorsExtension copyWith({
    Color? statusPosted,
    Color? statusPostedTint,
    Color? statusOffersReceived,
    Color? statusOffersReceivedTint,
    Color? statusAccepted,
    Color? statusAcceptedTint,
    Color? statusInProgress,
    Color? statusInProgressTint,
    Color? statusCompleted,
    Color? statusCompletedTint,
    Color? statusCancelled,
    Color? statusCancelledTint,
    Color? statusDisputed,
    Color? statusDisputedTint,
    Color? success,
    Color? successTint,
    Color? warning,
    Color? warningTint,
    Color? info,
    Color? infoTint,
    Color? errorTint,
    Color? ratingStar,
    Color? surfaceVariant,
    Color? border,
    Color? textSecondary,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? glassBorder,
    LinearGradient? primaryGradient,
    LinearGradient? accentGradient,
    LinearGradient? successGradient,
    LinearGradient? heroGradient,
    LinearGradient? glassGradient,
    List<BoxShadow>? cardShadows,
    List<BoxShadow>? primaryGlow,
    List<BoxShadow>? accentGlow,
  }) {
    return AppColorsExtension(
      statusPosted: statusPosted ?? this.statusPosted,
      statusPostedTint: statusPostedTint ?? this.statusPostedTint,
      statusOffersReceived: statusOffersReceived ?? this.statusOffersReceived,
      statusOffersReceivedTint:
          statusOffersReceivedTint ?? this.statusOffersReceivedTint,
      statusAccepted: statusAccepted ?? this.statusAccepted,
      statusAcceptedTint: statusAcceptedTint ?? this.statusAcceptedTint,
      statusInProgress: statusInProgress ?? this.statusInProgress,
      statusInProgressTint: statusInProgressTint ?? this.statusInProgressTint,
      statusCompleted: statusCompleted ?? this.statusCompleted,
      statusCompletedTint: statusCompletedTint ?? this.statusCompletedTint,
      statusCancelled: statusCancelled ?? this.statusCancelled,
      statusCancelledTint: statusCancelledTint ?? this.statusCancelledTint,
      statusDisputed: statusDisputed ?? this.statusDisputed,
      statusDisputedTint: statusDisputedTint ?? this.statusDisputedTint,
      success: success ?? this.success,
      successTint: successTint ?? this.successTint,
      warning: warning ?? this.warning,
      warningTint: warningTint ?? this.warningTint,
      info: info ?? this.info,
      infoTint: infoTint ?? this.infoTint,
      errorTint: errorTint ?? this.errorTint,
      ratingStar: ratingStar ?? this.ratingStar,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      border: border ?? this.border,
      textSecondary: textSecondary ?? this.textSecondary,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      glassBorder: glassBorder ?? this.glassBorder,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      accentGradient: accentGradient ?? this.accentGradient,
      successGradient: successGradient ?? this.successGradient,
      heroGradient: heroGradient ?? this.heroGradient,
      glassGradient: glassGradient ?? this.glassGradient,
      cardShadows: cardShadows ?? this.cardShadows,
      primaryGlow: primaryGlow ?? this.primaryGlow,
      accentGlow: accentGlow ?? this.accentGlow,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      statusPosted: Color.lerp(statusPosted, other.statusPosted, t)!,
      statusPostedTint:
          Color.lerp(statusPostedTint, other.statusPostedTint, t)!,
      statusOffersReceived:
          Color.lerp(statusOffersReceived, other.statusOffersReceived, t)!,
      statusOffersReceivedTint: Color.lerp(
          statusOffersReceivedTint, other.statusOffersReceivedTint, t)!,
      statusAccepted: Color.lerp(statusAccepted, other.statusAccepted, t)!,
      statusAcceptedTint:
          Color.lerp(statusAcceptedTint, other.statusAcceptedTint, t)!,
      statusInProgress:
          Color.lerp(statusInProgress, other.statusInProgress, t)!,
      statusInProgressTint:
          Color.lerp(statusInProgressTint, other.statusInProgressTint, t)!,
      statusCompleted: Color.lerp(statusCompleted, other.statusCompleted, t)!,
      statusCompletedTint:
          Color.lerp(statusCompletedTint, other.statusCompletedTint, t)!,
      statusCancelled: Color.lerp(statusCancelled, other.statusCancelled, t)!,
      statusCancelledTint:
          Color.lerp(statusCancelledTint, other.statusCancelledTint, t)!,
      statusDisputed: Color.lerp(statusDisputed, other.statusDisputed, t)!,
      statusDisputedTint:
          Color.lerp(statusDisputedTint, other.statusDisputedTint, t)!,
      success: Color.lerp(success, other.success, t)!,
      successTint: Color.lerp(successTint, other.successTint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoTint: Color.lerp(infoTint, other.infoTint, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      ratingStar: Color.lerp(ratingStar, other.ratingStar, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      border: Color.lerp(border, other.border, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      primaryGradient:
          LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      accentGradient:
          LinearGradient.lerp(accentGradient, other.accentGradient, t)!,
      successGradient:
          LinearGradient.lerp(successGradient, other.successGradient, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      glassGradient:
          LinearGradient.lerp(glassGradient, other.glassGradient, t)!,
      cardShadows: t < 0.5 ? cardShadows : other.cardShadows,
      primaryGlow: t < 0.5 ? primaryGlow : other.primaryGlow,
      accentGlow: t < 0.5 ? accentGlow : other.accentGlow,
    );
  }
}
