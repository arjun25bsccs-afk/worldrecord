import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography tokens for Salary Scope.
///
/// Uses platform-native fonts (Roboto on Android, system sans on web/desktop)
/// so typography stays crisp and **100% offline** with zero font downloads.
///
/// Salary figures should prefer [amountLarge], [amountMedium] and [amountSmall],
/// which enable tabular figures so digits align vertically.
abstract final class AppTypography {
  static const List<String> fontFamilyFallback = <String>[
    'Roboto',
    'Segoe UI',
    'Helvetica Neue',
    'Arial',
    'sans-serif',
  ];

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  // Display / hero numbers --------------------------------------------------
  static const TextStyle displayLarge = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.8,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
  );

  // Headings ----------------------------------------------------------------
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.3,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.2,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  // Titles ------------------------------------------------------------------
  static const TextStyle titleLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: -0.1,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.45,
    letterSpacing: 0.1,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
  );

  // Body --------------------------------------------------------------------
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.15,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    letterSpacing: 0.15,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0.2,
  );

  // Labels / buttons / badges ----------------------------------------------
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.2,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.3,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.4,
  );

  // Tabular currency / salary amounts ---------------------------------------
  static const TextStyle amountLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
    fontFeatures: tabularFigures,
  );

  static const TextStyle amountMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.3,
    fontFeatures: tabularFigures,
  );

  static const TextStyle amountSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
    fontFeatures: tabularFigures,
  );

  /// Material 3 [TextTheme] with navy foreground tokens for light surfaces.
  static TextTheme get lightTextTheme {
    return TextTheme(
      displayLarge: displayLarge.copyWith(color: AppColors.navy),
      displayMedium: displayMedium.copyWith(color: AppColors.navy),
      displaySmall: headlineLarge.copyWith(color: AppColors.navy),
      headlineLarge: headlineLarge.copyWith(color: AppColors.navy),
      headlineMedium: headlineMedium.copyWith(color: AppColors.navy),
      headlineSmall: headlineSmall.copyWith(color: AppColors.navy),
      titleLarge: titleLarge.copyWith(color: AppColors.navy),
      titleMedium: titleMedium.copyWith(color: AppColors.navy),
      titleSmall: titleSmall.copyWith(color: AppColors.navyMuted),
      bodyLarge: bodyLarge.copyWith(color: AppColors.navy),
      bodyMedium: bodyMedium.copyWith(color: AppColors.navy),
      bodySmall: bodySmall.copyWith(color: AppColors.textSecondary),
      labelLarge: labelLarge.copyWith(color: AppColors.navy),
      labelMedium: labelMedium.copyWith(color: AppColors.navy),
      labelSmall: labelSmall.copyWith(color: AppColors.textSecondary),
    );
  }

  /// Material 3 [TextTheme] with white/soft-white foreground tokens for navy
  /// dark surfaces.
  static TextTheme get darkTextTheme {
    return TextTheme(
      displayLarge: displayLarge.copyWith(color: AppColors.white),
      displayMedium: displayMedium.copyWith(color: AppColors.white),
      displaySmall: headlineLarge.copyWith(color: AppColors.white),
      headlineLarge: headlineLarge.copyWith(color: AppColors.white),
      headlineMedium: headlineMedium.copyWith(color: AppColors.white),
      headlineSmall: headlineSmall.copyWith(color: AppColors.white),
      titleLarge: titleLarge.copyWith(color: AppColors.white),
      titleMedium: titleMedium.copyWith(color: AppColors.white),
      titleSmall: titleSmall.copyWith(color: AppColors.textSecondaryOnDark),
      bodyLarge: bodyLarge.copyWith(color: AppColors.white),
      bodyMedium: bodyMedium.copyWith(color: AppColors.white),
      bodySmall: bodySmall.copyWith(color: AppColors.textSecondaryOnDark),
      labelLarge: labelLarge.copyWith(color: AppColors.white),
      labelMedium: labelMedium.copyWith(color: AppColors.white),
      labelSmall: labelSmall.copyWith(color: AppColors.textSecondaryOnDark),
    );
  }
}
