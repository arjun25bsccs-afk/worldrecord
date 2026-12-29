import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Canonical loading spinner for Salary Scope.
///
/// Reused everywhere (inline actions, [AppButton] loading state, and
/// [AppLoadingOverlay]) so loading visuals are never duplicated.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = 32,
    this.strokeWidth = 3,
    this.color,
    this.label,
    this.labelStyle,
  });

  /// Small inline spinner suitable for buttons and compact chips.
  const AppLoadingIndicator.small({
    super.key,
    this.color,
    this.label,
    this.labelStyle,
    this.strokeWidth = 2.5,
  }) : size = 20;

  /// Large page-level spinner.
  const AppLoadingIndicator.large({
    super.key,
    this.color,
    this.label,
    this.labelStyle,
    this.strokeWidth = 4,
  }) : size = 48;

  final double size;
  final double strokeWidth;
  final Color? color;
  final String? label;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor =
        color ?? Theme.of(context).colorScheme.secondary;

    final Widget spinner = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
      ),
    );

    return Semantics(
      label: label ?? 'Loading',
      liveRegion: true,
      child: label == null
          ? spinner
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                spinner,
                AppSpacing.vGapSm,
                Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: labelStyle ?? Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
    );
  }
}
