import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Shared destination model for bottom navigation and navigation rails.
///
/// Defining the destination list once as [AppNavItem]s lets mobile and wide-screen
/// navigation render identical icons, labels and badges without duplicated data.
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;

  /// Filled/outlined counterpart icon shown when selected (falls back to [icon]).
  final IconData? selectedIcon;
  final int badgeCount;

  /// Builds the icon (or selected icon) with an optional count badge, rendered
  /// once for both bottom bar and rail destinations.
  Widget buildIcon({required bool selected, Color? badgeColor}) {
    final Icon iconWidget = Icon(selected ? (selectedIcon ?? icon) : icon);

    if (badgeCount <= 0) return iconWidget;

    return Badge.count(
      count: badgeCount,
      backgroundColor: badgeColor ?? AppColors.teal,
      textColor: AppColors.white,
      child: iconWidget,
    );
  }
}
