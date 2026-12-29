import 'package:material_ui/material_ui.dart';

/// Brand color tokens for Salary Scope.
///
/// Palette: **navy blue** (trust, structure), **teal** (growth, positive signal)
/// and **white** (clarity, breathing room).
///
/// Contrast guidance:
/// - [white] on [navy] or [tealDark]: body/button text (WCAG AA+).
/// - [navyDark] on [tealLight]: accent text/buttons on dark surfaces.
/// - [teal] on white is an accent/icon fill; use [tealDark] for small text.
abstract final class AppColors {
  // Brand: navy -------------------------------------------------------------
  static const Color navy = Color(0xFF0F2547);
  static const Color navyDark = Color(0xFF09182F);
  static const Color navyLight = Color(0xFF1E3F73);
  static const Color navyMuted = Color(0xFF4B5D78);

  // Brand: teal -------------------------------------------------------------
  static const Color teal = Color(0xFF0E9488);
  static const Color tealDark = Color(0xFF0B6E65);
  static const Color tealDarker = Color(0xFF085950);
  static const Color tealLight = Color(0xFF2BBBAD);
  static const Color tealSoft = Color(0xFFE6F5F3);

  // Brand: white ------------------------------------------------------------
  static const Color white = Color(0xFFFFFFFF);

  // Light surfaces and borders (white + subtle navy tints) ------------------
  static const Color surface = white;
  static const Color surfaceSubtle = Color(0xFFF4F7FB);
  static const Color surfaceMuted = Color(0xFFE9EFF7);
  static const Color surfacePressed = Color(0xFFDDE7F4);
  static const Color border = Color(0xFFDCE4F0);
  static const Color borderStrong = Color(0xFFB8C7DC);

  static const Color textPrimary = navy;
  static const Color textSecondary = navyMuted;
  static const Color textDisabled = Color(0xFF8A99B0);

  // Dark surfaces (navy depth ladder) ---------------------------------------
  static const Color darkScaffold = navyDark;
  static const Color darkSurface = navy;
  static const Color darkSurfaceElevated = Color(0xFF13315B);
  static const Color darkSurfaceHigh = Color(0xFF16335E);
  static const Color darkBorder = Color(0xFF274673);

  static const Color textOnDark = white;
  static const Color textSecondaryOnDark = Color(0xFFB8C7DC);

  // Semantic feedback -------------------------------------------------------
  static const Color success = tealDark;
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFC62828);
  static const Color errorSoft = Color(0xFFFDE8E8);
  static const Color info = navyLight;

  /// Material 3 light color scheme built strictly from navy, teal and white
  /// tokens (no gray/purple seed drift).
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: navy,
    onPrimary: white,
    primaryContainer: surfaceMuted,
    onPrimaryContainer: navy,
    secondary: tealDark,
    onSecondary: white,
    secondaryContainer: tealSoft,
    onSecondaryContainer: tealDark,
    tertiary: navyLight,
    onTertiary: white,
    tertiaryContainer: surfaceMuted,
    onTertiaryContainer: navy,
    error: error,
    onError: white,
    errorContainer: errorSoft,
    onErrorContainer: error,
    surface: white,
    onSurface: navy,
    onSurfaceVariant: textSecondary,
    surfaceDim: surfacePressed,
    surfaceBright: white,
    surfaceContainerLowest: white,
    surfaceContainerLow: surfaceSubtle,
    surfaceContainer: surfaceMuted,
    surfaceContainerHigh: surfacePressed,
    surfaceContainerHighest: border,
    outline: borderStrong,
    outlineVariant: border,
    shadow: navyDark,
    scrim: navyDark,
    inverseSurface: navy,
    onInverseSurface: white,
    inversePrimary: tealLight,
    surfaceTint: white,
  );

  /// Material 3 dark color scheme using deep navy surfaces, teal accents and
  /// white typography.
  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: tealLight,
    onPrimary: navyDark,
    primaryContainer: darkSurfaceElevated,
    onPrimaryContainer: tealLight,
    secondary: teal,
    onSecondary: navyDark,
    secondaryContainer: darkSurfaceHigh,
    onSecondaryContainer: tealLight,
    tertiary: navyLight,
    onTertiary: white,
    tertiaryContainer: darkSurfaceHigh,
    onTertiaryContainer: white,
    error: Color(0xFFF87171),
    onError: navyDark,
    errorContainer: Color(0xFF5F1D1D),
    onErrorContainer: white,
    surface: darkSurface,
    onSurface: white,
    onSurfaceVariant: textSecondaryOnDark,
    surfaceDim: navyDark,
    surfaceBright: darkSurfaceHigh,
    surfaceContainerLowest: navyDark,
    surfaceContainerLow: navy,
    surfaceContainer: darkSurfaceElevated,
    surfaceContainerHigh: darkSurfaceHigh,
    surfaceContainerHighest: navyLight,
    outline: borderStrong,
    outlineVariant: darkBorder,
    shadow: navyDark,
    scrim: navyDark,
    inverseSurface: white,
    onInverseSurface: navy,
    inversePrimary: navy,
    surfaceTint: darkSurface,
  );
}
