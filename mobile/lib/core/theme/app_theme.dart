import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme => buildLightTheme();

  static ThemeData get darkTheme => buildDarkTheme();

  static ThemeData buildLightTheme([Locale? locale]) {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.textOnPrimary,
      primaryContainer: AppColors.primaryLight,
      onPrimaryContainer: AppColors.primaryDark,
      secondary: AppColors.secondary,
      onSecondary: AppColors.textOnSecondary,
      secondaryContainer: AppColors.secondaryLight,
      onSecondaryContainer: AppColors.secondaryDark,
      tertiary: AppColors.info,
      onTertiary: AppColors.textOnPrimary,
      tertiaryContainer: AppColors.infoLight,
      onTertiaryContainer: AppColors.textPrimaryLight,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textPrimaryLight,
      surfaceContainerHighest: AppColors.surfaceVariantLight,
      onSurfaceVariant: AppColors.textSecondaryLight,
      error: AppColors.error,
      onError: AppColors.textOnPrimary,
      errorContainer: AppColors.errorLight,
      onErrorContainer: AppColors.secondaryDark,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.dividerLight,
    );

    final textTheme = AppTextStyles.buildTextTheme(
      locale: locale,
      primaryColor: AppColors.textPrimaryLight,
      secondaryColor: AppColors.textSecondaryLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      dividerColor: AppColors.dividerLight,
      extensions: [AppColorsExtension.light],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceLight,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.sm,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surfaceLight,
        elevation: AppElevation.none,
        shadowColor: AppColors.shadowIndigoLight,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.borderLight),
          borderRadius: AppRadius.roundedXl,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          elevation: AppElevation.none,
          minimumSize: const Size(double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          minimumSize: const Size(double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle:
            textTheme.bodyMedium?.copyWith(color: AppColors.textSecondaryLight),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.primary, width: 1.8),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.error, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceVariantLight,
        selectedColor: AppColors.primaryLight,
        side: const BorderSide(color: AppColors.borderLight),
        shape:
            const RoundedRectangleBorder(borderRadius: AppRadius.roundedFull),
        labelStyle: textTheme.labelMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxxl),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceLight,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondaryLight,
        elevation: AppElevation.md,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  static ThemeData buildDarkTheme([Locale? locale]) {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.textOnPrimary,
      primaryContainer: AppColors.primaryLightDarkMode,
      onPrimaryContainer: AppColors.textPrimaryDark,
      secondary: AppColors.secondaryWarm,
      onSecondary: AppColors.textOnSecondary,
      secondaryContainer: AppColors.secondaryLightDarkMode,
      onSecondaryContainer: AppColors.textPrimaryDark,
      tertiary: AppColors.statusPostedDark,
      onTertiary: AppColors.textOnPrimary,
      tertiaryContainer: AppColors.infoDarkTint,
      onTertiaryContainer: AppColors.textPrimaryDark,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
      surfaceContainerHighest: AppColors.surfaceVariantDark,
      onSurfaceVariant: AppColors.textSecondaryDark,
      error: AppColors.error,
      onError: AppColors.textOnPrimary,
      errorContainer: AppColors.errorDarkTint,
      onErrorContainer: AppColors.textPrimaryDark,
      outline: AppColors.borderDark,
      outlineVariant: AppColors.dividerDark,
    );

    final textTheme = AppTextStyles.buildTextTheme(
      locale: locale,
      primaryColor: AppColors.textPrimaryDark,
      secondaryColor: AppColors.textSecondaryDark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      dividerColor: AppColors.dividerDark,
      extensions: [AppColorsExtension.dark],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.sm,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surfaceDark,
        elevation: AppElevation.none,
        shadowColor: AppColors.shadowIndigoDark,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.borderDark),
          borderRadius: AppRadius.roundedXl,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          elevation: AppElevation.none,
          minimumSize: const Size(double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimaryDark,
          side: const BorderSide(color: AppColors.borderDark, width: 1.5),
          minimumSize: const Size(double.infinity, AppSpacing.huge),
          shape:
              const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariantDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle:
            textTheme.bodyMedium?.copyWith(color: AppColors.textSecondaryDark),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.primaryBlue, width: 1.8),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.roundedLg,
          borderSide: BorderSide(color: AppColors.error, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceVariantDark,
        selectedColor: AppColors.primaryLightDarkMode,
        side: const BorderSide(color: AppColors.borderDark),
        shape:
            const RoundedRectangleBorder(borderRadius: AppRadius.roundedFull),
        labelStyle: textTheme.labelMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxxl),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textSecondaryDark,
        elevation: AppElevation.md,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

extension ThemeContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      (isDarkMode ? AppColorsExtension.dark : AppColorsExtension.light);
  AppColorsExtension get statusColors => appColors;
}
