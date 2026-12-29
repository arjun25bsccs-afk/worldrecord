import 'package:material_ui/material_ui.dart';

import 'app_nav_item.dart';

/// Canonical Material 3 bottom navigation bar for mobile layouts.
///
/// Styling comes from `AppTheme.navigationBarTheme` (white/navy bar, teal
/// indicator and selected labels). Pair with [AppNavItem] lists shared with
/// `AppNavigationRail`.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  })  : assert(items.length >= 2, 'Bottom navigation needs at least 2 items.'),
        assert(selectedIndex >= 0 && selectedIndex < items.length);

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: <Widget>[
          for (final AppNavItem item in items)
            NavigationDestination(
              icon: item.buildIcon(selected: false),
              selectedIcon: item.buildIcon(selected: true),
              label: item.label,
              tooltip: item.label,
            ),
        ],
      ),
    );
  }
}
