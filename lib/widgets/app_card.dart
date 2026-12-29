import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Card styles supported by the single [AppCard] component.
enum AppCardVariant {
  /// White surface with a subtle border (navy surface in dark mode).
  standard,

  /// White surface with a soft navy shadow.
  elevated,

  /// Teal-tinted highlight surface (dark teal-navy in dark mode).
  accent,

  /// Navy gradient hero card for headline compensation/benchmark figures.
  navy,

  /// Compact outlined container with smaller interior padding.
  outlined,
}

/// Single canonical card widget for Salary Scope.
///
/// Supports variants via [AppCardVariant] or the factories ([AppCard.standard],
/// [AppCard.elevated], [AppCard.accent], [AppCard.hero], [AppCard.outlined]) so
/// screens never define duplicate card containers. Tapable cards paint ink
/// splashes correctly over gradients via [Ink] on a [Material] ancestor.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.standard,
    this.onTap,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.semanticLabel,
  });

  const AppCard.standard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.semanticLabel,
  }) : variant = AppCardVariant.standard;

  const AppCard.elevated({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.semanticLabel,
  }) : variant = AppCardVariant.elevated;

  const AppCard.accent({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.semanticLabel,
  }) : variant = AppCardVariant.accent;

  const AppCard.hero({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.semanticLabel,
  }) : variant = AppCardVariant.navy;

  const AppCard.outlined({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.semanticLabel,
  }) : variant = AppCardVariant.outlined;

  final Widget child;
  final AppCardVariant variant;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry margin;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final BorderRadius radius =
        variant == AppCardVariant.navy ? AppRadii.radiusXl : AppRadii.radiusLg;

    final BoxDecoration decoration = _decoration(isDark);
    final EdgeInsetsGeometry effectivePadding = padding ?? _defaultPadding();

    Widget content = Padding(
      padding: effectivePadding,
      child: variant == AppCardVariant.navy
          ? Theme(
              data: AppTheme.dark,
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: AppColors.white),
                child: IconTheme.merge(
                  data: const IconThemeData(color: AppColors.white),
                  child: child,
                ),
              ),
            )
          : child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(decoration: decoration, child: content),
        ),
      );
      content = Semantics(
        label: semanticLabel,
        button: true,
        container: true,
        child: content,
      );
    } else {
      // DecoratedBox paints the surface/gradient/border; transparent Material
      // provides ink/text baseline and clipping without a duplicate fill.
      content = DecoratedBox(
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          borderRadius: radius,
          child: content,
        ),
      );
      if (semanticLabel != null) {
        content = Semantics(
          label: semanticLabel,
          container: true,
          child: content,
        );
      }
    }

    if (margin == EdgeInsets.zero) return content;
    return Padding(padding: margin, child: content);
  }

  EdgeInsetsGeometry _defaultPadding() {
    switch (variant) {
      case AppCardVariant.outlined:
        return AppSpacing.cardPaddingCompact;
      case AppCardVariant.standard:
      case AppCardVariant.elevated:
      case AppCardVariant.accent:
      case AppCardVariant.navy:
        return AppSpacing.cardPadding;
    }
  }

  BoxDecoration _decoration(bool isDark) {
    switch (variant) {
      case AppCardVariant.standard:
        return isDark ? AppDecorations.cardDark : AppDecorations.card;
      case AppCardVariant.elevated:
        return isDark ? AppDecorations.cardDark : AppDecorations.cardElevated;
      case AppCardVariant.accent:
        return isDark
            ? AppDecorations.tealAccentCardDark
            : AppDecorations.tealAccentCard;
      case AppCardVariant.navy:
        return AppDecorations.navyHeroCard;
      case AppCardVariant.outlined:
        return BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: AppRadii.radiusLg,
          border: Border.fromBorderSide(
            BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
        );
    }
  }
}
