import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_nav_item.dart';

/// Canonical Material 3 bottom navigation bar for mobile layouts.
///
/// Styling comes from `AppTheme.navigationBarTheme` (white/navy bar, teal
/// indicator and selected labels). Pair with [AppNavItem] lists shared with
/// `AppNavigationRail`.
///
/// Destination labels use a single-line [FittedBox] (`scaleDown`) inside a
/// fixed-height slot so 4–5 destinations (such as `Benchmark`) never wrap
/// mid-word or overflow on 320px-wide phones, while full-width labels stay
/// at their normal theme font size whenever space allows.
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
          for (int i = 0; i < items.length; i++)
            _AppBottomNavDestination(
              key: Key('bottom-nav-item-$i'),
              item: items[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
            ),
        ],
      ),
    );
  }
}

class _AppBottomNavDestination extends StatelessWidget {
  const _AppBottomNavDestination({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final NavigationBarThemeData navTheme = NavigationBarTheme.of(context);
    final TextStyle labelStyle =
        (selected
                    ? navTheme.labelTextStyle?.resolve(
                        const <WidgetState>{WidgetState.selected},
                      )
                    : navTheme.labelTextStyle?.resolve(
                        const <WidgetState>{},
                      )) ??
            AppTypography.labelMedium;

    return Tooltip(
      message: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radiusLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 56 : 48,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? navTheme.indicatorColor : Colors.transparent,
                  borderRadius: AppRadii.radiusPill,
                ),
                child: Center(
                  child: IconTheme.merge(
                    data: selected
                        ? (navTheme.iconTheme?.resolve(
                                const <WidgetState>{WidgetState.selected},
                              ) ??
                            const IconThemeData(
                              color: AppColors.tealDark,
                              size: AppSpacing.iconMd,
                            ))
                        : (navTheme.iconTheme?.resolve(
                                const <WidgetState>{},
                              ) ??
                            const IconThemeData(
                              color: AppColors.navyMuted,
                              size: AppSpacing.iconMd,
                            )),
                    child: item.buildIcon(selected: selected),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              SizedBox(
                height: 18,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    softWrap: false,
                    style: labelStyle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
