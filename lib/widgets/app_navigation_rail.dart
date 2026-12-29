import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_nav_item.dart';

/// Material 3 side navigation rail for tablets and Chrome web wide layouts.
///
/// Reuses the same [AppNavItem] list as `AppBottomNav` so mobile and desktop
/// navigation never drift or duplicate destination definitions.
class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.extended = false,
    this.leading,
    this.trailing,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color selectedColor =
        isDark ? AppColors.tealLight : AppColors.tealDark;
    final Color unselectedColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.navyMuted;

    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      extended: extended,
      labelType:
          extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
      leading: leading,
      trailing: trailing,
      backgroundColor: isDark ? AppColors.navy : AppColors.white,
      minWidth: 96,
      scrollable: true,
      indicatorColor:
          isDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft,
      elevation: null,
      groupAlignment: -0.8,
      selectedIconTheme: IconThemeData(
        color: selectedColor,
        size: AppSpacing.iconMd,
      ),
      unselectedIconTheme: IconThemeData(
        color: unselectedColor,
        size: AppSpacing.iconMd,
      ),
      selectedLabelTextStyle: AppTypography.labelMedium.copyWith(
        color: selectedColor,
      ),
      unselectedLabelTextStyle: AppTypography.labelMedium.copyWith(
        color: unselectedColor,
      ),
      destinations: <NavigationRailDestination>[
        for (final AppNavItem item in items)
          NavigationRailDestination(
            icon: item.buildIcon(selected: false),
            selectedIcon: item.buildIcon(selected: true),
            label: extended
                ? Text(item.label, maxLines: 1, softWrap: false)
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
          ),
      ],
    );
  }
}
