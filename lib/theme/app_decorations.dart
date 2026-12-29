import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';

/// Reusable card, container and input decorations for salary benchmarking UI.
abstract final class AppDecorations {
  /// Soft navy-tinted shadow used sparingly on elevated cards.
  static final List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(
      color: AppColors.navy.withValues(alpha: 0.05),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  /// Standard light card: white fill, 16dp corners, subtle 1px navy-tint border.
  static BoxDecoration get card => BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.radiusLg,
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.border, width: AppSpacing.borderWidth),
        ),
      );

  /// Standard light card with a very soft shadow instead of strong elevation.
  static BoxDecoration get cardElevated => BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.radiusLg,
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.border, width: AppSpacing.borderWidth),
        ),
        boxShadow: cardShadow,
      );

  /// Dark card for dark mode (navy surface + navy border).
  static BoxDecoration get cardDark => BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.radiusLg,
        border: const Border.fromBorderSide(
          BorderSide(
              color: AppColors.darkBorder, width: AppSpacing.borderWidth),
        ),
      );

  /// Signature navy hero card for headline pay / benchmark figures, with an
  /// optional subtle navy-to-teal diagonal gradient accent.
  static BoxDecoration get navyHeroCard => BoxDecoration(
        color: AppColors.navy,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.navyLight,
            AppColors.navy,
            AppColors.navyDark,
          ],
          stops: <double>[0.0, 0.6, 1.0],
        ),
        borderRadius: AppRadii.radiusXl,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      );

  /// Soft teal-tinted accent card (for insights, tips and positive highlights).
  static BoxDecoration get tealAccentCard => BoxDecoration(
        color: AppColors.tealSoft,
        borderRadius: AppRadii.radiusLg,
        border: Border.fromBorderSide(
          BorderSide(
            color: AppColors.teal.withValues(alpha: 0.35),
            width: AppSpacing.borderWidth,
          ),
        ),
      );

  /// Dark-surface counterpart to [tealAccentCard] for dark mode (navy fill,
  /// teal border so white text remains high-contrast).
  static BoxDecoration get tealAccentCardDark => BoxDecoration(
        color: AppColors.darkSurfaceElevated,
        borderRadius: AppRadii.radiusLg,
        border: Border.fromBorderSide(
          BorderSide(
            color: AppColors.tealLight.withValues(alpha: 0.45),
            width: AppSpacing.borderWidth,
          ),
        ),
      );

  /// Compact outlined container for grouped form fields or chips.
  static BoxDecoration get outlinedBox => BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.radiusMd,
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.border, width: AppSpacing.borderWidth),
        ),
      );

  // Input borders ------------------------------------------------------------
  static OutlineInputBorder get inputBorder => OutlineInputBorder(
        borderRadius: AppRadii.radiusMd,
        borderSide: const BorderSide(color: AppColors.borderStrong),
      );

  static OutlineInputBorder get inputFocusedBorder => OutlineInputBorder(
        borderRadius: AppRadii.radiusMd,
        borderSide: const BorderSide(
          color: AppColors.teal,
          width: AppSpacing.borderWidthFocused,
        ),
      );

  static OutlineInputBorder get inputErrorBorder => OutlineInputBorder(
        borderRadius: AppRadii.radiusMd,
        borderSide: const BorderSide(
          color: AppColors.error,
          width: AppSpacing.borderWidth,
        ),
      );

  static OutlineInputBorder get inputFocusedErrorBorder => OutlineInputBorder(
        borderRadius: AppRadii.radiusMd,
        borderSide: const BorderSide(
          color: AppColors.error,
          width: AppSpacing.borderWidthFocused,
        ),
      );
}
