import 'package:material_ui/material_ui.dart';

/// 4pt-grid spacing tokens and reusable [EdgeInsets]/[SizedBox] presets.
abstract final class AppSpacing {
  // Base scale (multiples of 4) ---------------------------------------------
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;
  static const double section = 64;

  // Semantic sizing ---------------------------------------------------------
  static const double buttonMinHeight = 48;
  static const double inputMinHeight = 56;
  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double iconLg = 32;
  static const double borderWidth = 1;
  static const double borderWidthFocused = 2;

  // Reusable EdgeInsets -----------------------------------------------------
  static const EdgeInsets zero = EdgeInsets.zero;

  /// Default screen padding (16 horizontal, 20 vertical).
  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: lg);

  /// Horizontal-only screen gutter for custom scroll views.
  static const EdgeInsets screenHorizontal =
      EdgeInsets.symmetric(horizontal: md);

  /// Standard card interior padding.
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);

  /// Compact card/tile interior padding.
  static const EdgeInsets cardPaddingCompact = EdgeInsets.all(md);

  static const EdgeInsets listItemPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: sm);

  static const EdgeInsets buttonPadding =
      EdgeInsets.symmetric(horizontal: xl, vertical: sm);

  static const EdgeInsets buttonCompactPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: xs);

  static const EdgeInsets inputPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: md);

  static const EdgeInsets chipPadding =
      EdgeInsets.symmetric(horizontal: sm, vertical: xxs);

  // Vertical gaps (SizedBox) ------------------------------------------------
  static const SizedBox vGapXxs = SizedBox(height: xxs);
  static const SizedBox vGapXs = SizedBox(height: xs);
  static const SizedBox vGapSm = SizedBox(height: sm);
  static const SizedBox vGapMd = SizedBox(height: md);
  static const SizedBox vGapLg = SizedBox(height: lg);
  static const SizedBox vGapXl = SizedBox(height: xl);
  static const SizedBox vGapXxl = SizedBox(height: xxl);

  // Horizontal gaps (SizedBox) ----------------------------------------------
  static const SizedBox hGapXxs = SizedBox(width: xxs);
  static const SizedBox hGapXs = SizedBox(width: xs);
  static const SizedBox hGapSm = SizedBox(width: sm);
  static const SizedBox hGapMd = SizedBox(width: md);
  static const SizedBox hGapLg = SizedBox(width: lg);
  static const SizedBox hGapXl = SizedBox(width: xl);
}
