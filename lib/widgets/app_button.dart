import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_loading_indicator.dart';

/// Visual style variants for [AppButton].
enum AppButtonVariant {
  /// Solid navy fill (default primary action).
  primary,

  /// Solid teal fill (accent action on light surfaces).
  accent,

  /// Outlined button with transparent surface tint.
  outlined,

  /// Borderless text/link button.
  text,

  /// Slightly elevated navy button.
  elevated,
}

/// Single canonical button widget for Salary Scope.
///
/// Use the [variant] parameter or the convenience factories ([AppButton.primary],
/// [AppButton.accent], [AppButton.outlined], [AppButton.text]) instead of creating
/// parallel button classes. Supports icons, loading state (via
/// [AppLoadingIndicator]), full-width layout and dark/navy surfaces via [onDark].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.isExpanded = false,
    this.isCompact = false,
    this.onDark = false,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.isExpanded = false,
    this.isCompact = false,
    this.onDark = false,
  }) : variant = AppButtonVariant.primary;

  const AppButton.accent({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.isExpanded = false,
    this.isCompact = false,
    this.onDark = false,
  }) : variant = AppButtonVariant.accent;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.isExpanded = false,
    this.isCompact = false,
    this.onDark = false,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.isExpanded = false,
    this.isCompact = false,
    this.onDark = false,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;

  /// Optional alternative label while [isLoading] is true.
  final String? loadingLabel;
  final bool isExpanded;
  final bool isCompact;

  /// Use on navy/dark surfaces so text, borders and focus rings stay legible.
  final bool onDark;

  bool get _isFilled =>
      variant == AppButtonVariant.primary ||
      variant == AppButtonVariant.accent ||
      variant == AppButtonVariant.elevated;

  @override
  Widget build(BuildContext context) {
    final ButtonStyle baseStyle = _baseStyle();
    ButtonStyle style = baseStyle;

    if (isCompact) {
      style = style.merge(
        const ButtonStyle(
          minimumSize: WidgetStatePropertyAll<Size>(Size(48, 44)),
          padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
            AppSpacing.buttonCompactPadding,
          ),
        ),
      );
    }

    // Keep the brand fill visible during loading instead of turning gray, while
    // still disabling taps via null onPressed below.
    if (isLoading && _isFilled) {
      final Color bg = _loadingBackgroundColor();
      style = style.copyWith(
        backgroundColor: WidgetStatePropertyAll<Color>(bg),
        foregroundColor: WidgetStatePropertyAll<Color>(_contentColor()),
      );
    }

    final Widget child =
        isLoading ? _buildLoadingContent() : _buildLabelContent(context);

    Widget button;
    switch (variant) {
      case AppButtonVariant.outlined:
        button = OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: child,
        );
      case AppButtonVariant.text:
        button = TextButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: child,
        );
      case AppButtonVariant.elevated:
        button = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: child,
        );
      case AppButtonVariant.primary:
      case AppButtonVariant.accent:
        button = FilledButton(
          onPressed: isLoading ? null : onPressed,
          style: style,
          child: child,
        );
    }

    if (isExpanded) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  ButtonStyle _baseStyle() {
    switch (variant) {
      case AppButtonVariant.primary:
        return onDark ? AppButtonStyles.primaryOnDark : AppButtonStyles.primary;
      case AppButtonVariant.accent:
        return AppButtonStyles.accent;
      case AppButtonVariant.outlined:
        return onDark
            ? AppButtonStyles.outlinedOnDark
            : AppButtonStyles.outlined;
      case AppButtonVariant.text:
        return onDark ? AppButtonStyles.textOnDark : AppButtonStyles.text;
      case AppButtonVariant.elevated:
        return AppButtonStyles.elevatedPrimary;
    }
  }

  Color _loadingBackgroundColor() {
    if (variant == AppButtonVariant.primary) {
      return onDark ? AppColors.tealLight : AppColors.navy;
    }
    if (variant == AppButtonVariant.accent) return AppColors.tealDark;
    return AppColors.navy;
  }

  Color _contentColor() {
    if (variant == AppButtonVariant.primary) {
      return onDark ? AppColors.navyDark : AppColors.white;
    }
    if (variant == AppButtonVariant.accent ||
        variant == AppButtonVariant.elevated) {
      return AppColors.white;
    }
    if (variant == AppButtonVariant.outlined) {
      return onDark ? AppColors.white : AppColors.navy;
    }
    return onDark ? AppColors.tealLight : AppColors.tealDark;
  }

  Widget _buildLoadingContent() {
    final Color fg = _contentColor();
    final String text = loadingLabel ?? label;
    return Semantics(
      label: text,
      button: true,
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          AppLoadingIndicator.small(color: fg),
          AppSpacing.hGapXs,
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelLarge.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelContent(BuildContext context) {
    if (icon == null && trailingIcon == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: 20),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelLarge,
          ),
        ),
        if (trailingIcon != null) ...<Widget>[
          const SizedBox(width: AppSpacing.xs),
          Icon(trailingIcon, size: 20),
        ],
      ],
    );
  }
}
