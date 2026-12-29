import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Canonical icon-only button with a required accessibility [tooltip].
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.size = 24,
    this.filled = false,
    this.onDark = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;

  /// Renders a soft teal-tinted circular background behind the icon.
  final bool filled;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final Color iconColor =
        color ?? (onDark ? AppColors.white : AppColors.navy);
    final Color? bg = filled
        ? (onDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft)
        : null;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: size,
      color: iconColor,
      style: IconButton.styleFrom(
        foregroundColor: iconColor,
        backgroundColor: bg,
        disabledForegroundColor:
            onDark ? AppColors.textSecondaryOnDark : AppColors.textDisabled,
        minimumSize: const Size(44, 44),
        shape: const CircleBorder(),
      ),
      icon: Icon(icon, size: size),
    );
  }
}
