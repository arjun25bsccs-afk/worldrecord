import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Reusable [ButtonStyle] presets for buttons on light (white) and dark (navy)
/// surfaces.
///
/// Wired into [ThemeData] by `AppTheme`, or apply directly:
/// `ElevatedButton(style: AppButtonStyles.accent, ...)`.
abstract final class AppButtonStyles {
  static const Size _minSize = Size(64, AppSpacing.buttonMinHeight);
  static const EdgeInsetsGeometry _padding = AppSpacing.buttonPadding;
  static const TextStyle _textStyle = AppTypography.labelLarge;

  static final RoundedRectangleBorder _shape = RoundedRectangleBorder(
    borderRadius: AppRadii.radiusMd,
  );

  // Primary: navy fill, white label -----------------------------------------
  static ButtonStyle get primary {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.navy,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.surfaceMuted,
      disabledForegroundColor: AppColors.textDisabled,
      minimumSize: _minSize,
      padding: _padding,
      textStyle: _textStyle,
      elevation: 0,
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.teal),
      side: WidgetStateProperty.resolveWith<BorderSide>(
          (Set<WidgetState> states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.teal, width: 2);
        }
        return BorderSide.none;
      }),
    );
  }

  /// Primary action on dark/navy surfaces (teal fill, deep navy label).
  static ButtonStyle get primaryOnDark {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.tealLight,
      foregroundColor: AppColors.navyDark,
      disabledBackgroundColor: AppColors.darkSurfaceElevated,
      disabledForegroundColor: AppColors.textSecondaryOnDark,
      minimumSize: _minSize,
      padding: _padding,
      textStyle: _textStyle,
      elevation: 0,
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.navyDark),
      side: WidgetStateProperty.resolveWith<BorderSide>(
          (Set<WidgetState> states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.white, width: 2);
        }
        return BorderSide.none;
      }),
    );
  }

  // Accent: teal fill, white label (accessible tealDark) ---------------------
  static ButtonStyle get accent {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.tealDark,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.surfaceMuted,
      disabledForegroundColor: AppColors.textDisabled,
      minimumSize: _minSize,
      padding: _padding,
      textStyle: _textStyle,
      elevation: 0,
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.navyDark),
    );
  }

  // Outlined: white surface, navy text and border ----------------------------
  static ButtonStyle get outlined {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.navy,
      backgroundColor: AppColors.white,
      disabledForegroundColor: AppColors.textDisabled,
      minimumSize: _minSize,
      padding: _padding,
      textStyle: _textStyle,
      side: const BorderSide(color: AppColors.borderStrong),
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.navy),
      side:
          _outlineSide(AppColors.borderStrong, AppColors.navy, AppColors.teal),
    );
  }

  /// Outlined action on dark/navy surfaces (white text and border).
  static ButtonStyle get outlinedOnDark {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.white,
      backgroundColor: Colors.transparent,
      disabledForegroundColor: AppColors.textSecondaryOnDark,
      minimumSize: _minSize,
      padding: _padding,
      textStyle: _textStyle,
      side: const BorderSide(color: AppColors.borderStrong),
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.white),
      side: _outlineSide(
        AppColors.darkBorder,
        AppColors.white,
        AppColors.tealLight,
      ),
    );
  }

  // Text / link button: accessible teal on light -----------------------------
  static ButtonStyle get text {
    return TextButton.styleFrom(
      foregroundColor: AppColors.tealDark,
      disabledForegroundColor: AppColors.textDisabled,
      minimumSize: const Size(48, 44),
      padding: AppSpacing.buttonCompactPadding,
      textStyle: _textStyle,
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.teal),
    );
  }

  /// Text / link button on dark/navy surfaces.
  static ButtonStyle get textOnDark {
    return TextButton.styleFrom(
      foregroundColor: AppColors.tealLight,
      disabledForegroundColor: AppColors.textSecondaryOnDark,
      minimumSize: const Size(48, 44),
      padding: AppSpacing.buttonCompactPadding,
      textStyle: _textStyle,
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.tealLight),
    );
  }

  /// Elevated primary variant (navy with subtle elevation) for screens that
  /// prefer [ElevatedButton].
  static ButtonStyle get elevatedPrimary {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.navy,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.surfaceMuted,
      disabledForegroundColor: AppColors.textDisabled,
      minimumSize: _minSize,
      padding: _padding,
      textStyle: _textStyle,
      elevation: 1,
      shadowColor: AppColors.navyDark.withValues(alpha: 0.2),
      surfaceTintColor: Colors.transparent,
      shape: _shape,
    ).copyWith(
      overlayColor: _overlay(AppColors.teal),
    );
  }

  static WidgetStateProperty<Color?> _overlay(Color base) {
    return WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
      if (states.contains(WidgetState.pressed)) {
        return base.withValues(alpha: 0.18);
      }
      if (states.contains(WidgetState.hovered)) {
        return base.withValues(alpha: 0.1);
      }
      if (states.contains(WidgetState.focused)) {
        return base.withValues(alpha: 0.12);
      }
      return null;
    });
  }

  static WidgetStateProperty<BorderSide?> _outlineSide(
    Color normal,
    Color hovered,
    Color focused,
  ) {
    return WidgetStateProperty.resolveWith<BorderSide?>(
        (Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return const BorderSide(color: AppColors.border);
      }
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: focused, width: AppSpacing.borderWidthFocused);
      }
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed)) {
        return BorderSide(color: hovered);
      }
      return BorderSide(color: normal);
    });
  }
}
