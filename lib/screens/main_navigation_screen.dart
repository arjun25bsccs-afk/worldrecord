import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'benchmark_screen.dart';
import 'compare_screen.dart';
import 'dashboard_screen.dart';
import 'negotiation_tips_screen.dart';
import 'profile_screen.dart';
import 'trends_screen.dart';

/// Primary post-login navigation shell for Salary Scope.
///
/// Owns the five app destinations �?" **Home, Benchmark, Compare, Trends and
/// Profile** �?" from a single [navItems] list rendered through [AppBottomNav]
/// on compact screens (`< 840px`) and [AppNavigationRail] on wide screens.
///
/// Usability & state preservation:
/// - An [IndexedStack] keeps all five tab subtrees mounted, so selected tab
///   index, scroll offsets, text inputs, dropdown selections, switches and
///   Home's locally added entries all survive tab switches.
/// - Each tab gets its own [ScrollController]; re-tapping the active tab
///   smoothly scrolls that tab back to the top.
/// - Home's cross-area shortcuts (`Market ranges`, `Benchmark explorer`,
///   `Compare offers`, `Market trends`, avatar / `Profile & privacy`) switch
///   directly to the corresponding shell tab, while `Get tips` and
///   `Negotiation guide` push the M16 `NegotiationTipsScreen`.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
    this.userName = 'Arjun',
    this.onDestinationSelected,
    this.onSignOut,
    this.initialThemeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  static const int homeIndex = 0;
  static const int benchmarkIndex = 1;
  static const int compareIndex = 2;
  static const int trendsIndex = 3;
  static const int profileIndex = 4;

  static const double railBreakpoint = 840;
  static const double extendedRailBreakpoint = 1200;

  /// Single destination list shared by bottom bar and navigation rail.
  static const List<AppNavItem> navItems = <AppNavItem>[
    AppNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavItem(
      label: 'Benchmark',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart_rounded,
    ),
    AppNavItem(
      label: 'Compare',
      icon: Icons.compare_arrows_outlined,
      selectedIcon: Icons.compare_arrows_rounded,
    ),
    AppNavItem(
      label: 'Trends',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    AppNavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  final int initialIndex;
  final String userName;

  /// Notified on every bottom-nav / navigation-rail tap (including re-taps).
  final ValueChanged<int>? onDestinationSelected;

  /// Called when the user confirms Sign out on the Profile tab.
  final VoidCallback? onSignOut;

  /// Initial theme mode passed through to Profile/Settings.
  final ThemeMode initialThemeMode;

  /// Called when theme mode is changed from Settings.
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<MainNavigationScreen> createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _selectedIndex;
  late final List<ScrollController> _scrollControllers;

  int get selectedIndex => _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(
      0,
      MainNavigationScreen.navItems.length - 1,
    );
    _scrollControllers = List<ScrollController>.generate(
      MainNavigationScreen.navItems.length,
      (int index) => ScrollController(
        debugLabel: MainNavigationScreen.navItems[index].label,
      ),
    );
  }

  @override
  void dispose() {
    for (final ScrollController controller in _scrollControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Switches to [index] programmatically (clamped to valid destinations).
  void selectTab(int index) {
    final int clamped =
        index.clamp(0, MainNavigationScreen.navItems.length - 1);
    if (clamped != _selectedIndex) {
      setState(() => _selectedIndex = clamped);
    }
  }

  void _handleDestinationSelected(int index) {
    widget.onDestinationSelected?.call(index);

    if (index == _selectedIndex) {
      // Re-tapping the active destination scrolls back to top.
      final ScrollController controller = _scrollControllers[index];
      if (controller.hasClients && controller.offset > 0) {
        controller.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }

    setState(() => _selectedIndex = index);
  }

  void _showNotificationsSnackBar() {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('No new notifications in sample data.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _openNegotiationTips() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NegotiationTipsScreen(
          onOpenBenchmark: () {
            Navigator.of(context).pop();
            selectTab(MainNavigationScreen.benchmarkIndex);
          },
        ),
      ),
    );
  }

  List<Widget> _buildTabs() {
    return <Widget>[
      DashboardScreen(
        key: const Key('shell-tab-home'),
        embedded: true,
        userName: widget.userName,
        scrollController: _scrollControllers[MainNavigationScreen.homeIndex],
        onOpenBenchmark: () => selectTab(MainNavigationScreen.benchmarkIndex),
        onOpenNegotiationTips: _openNegotiationTips,
        onOpenProfile: () => selectTab(MainNavigationScreen.profileIndex),
        onOpenCompare: () => selectTab(MainNavigationScreen.compareIndex),
        onOpenTrends: () => selectTab(MainNavigationScreen.trendsIndex),
      ),
      BenchmarkScreen(
        key: const Key('shell-tab-benchmark'),
        scrollController:
            _scrollControllers[MainNavigationScreen.benchmarkIndex],
        onOpenCompare: () => selectTab(MainNavigationScreen.compareIndex),
      ),
      CompareScreen(
        key: const Key('shell-tab-compare'),
        scrollController: _scrollControllers[MainNavigationScreen.compareIndex],
        onBenchmarkLoaded: () => selectTab(MainNavigationScreen.benchmarkIndex),
      ),
      TrendsScreen(
        key: const Key('shell-tab-trends'),
        scrollController: _scrollControllers[MainNavigationScreen.trendsIndex],
      ),
      ProfileScreen(
        key: const Key('shell-tab-profile'),
        userName: widget.userName,
        scrollController: _scrollControllers[MainNavigationScreen.profileIndex],
        onSignOut: widget.onSignOut,
        initialThemeMode: widget.initialThemeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
    ];
  }

  Widget _buildBody() {
    return IndexedStack(
      index: _selectedIndex,
      children: _buildTabs(),
    );
  }

  AppTopBar _buildTopBar() {
    const List<(String, String)> titles = <(String, String)>[
      ('Salary Scope', 'Home overview'),
      ('Market benchmark', 'Sample pay bands & negotiation scripts'),
      ('Offer comparison', 'Side-by-side package totals'),
      ('Salary trends', 'Sample market movement over time'),
      ('Account & privacy', 'Offline-first demo profile'),
    ];
    final (String title, String subtitle) = titles[_selectedIndex];

    return AppTopBar(
      title: title,
      subtitle: subtitle,
      automaticallyImplyLeading: false,
      leading: const Padding(
        padding: EdgeInsets.only(left: AppSpacing.md),
        child: AppLogoMark(size: 32, elevated: false),
      ),
      actions: <Widget>[
        AppIconButton(
          key: const Key('dashboard-notifications-button'),
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          onPressed: _showNotificationsSnackBar,
        ),
        AppSpacing.hGapXs,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool useRail =
            constraints.maxWidth >= MainNavigationScreen.railBreakpoint;
        final AppTopBar topBar = _buildTopBar();
        // Read keyboard inset above Scaffold (which strips it from body MediaQuery).
        final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
        final bool compactKeyboard =
            keyboardInset > 0 && constraints.maxHeight < 450;

        if (useRail) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppNavigationRail(
                    items: MainNavigationScreen.navItems,
                    selectedIndex: _selectedIndex,
                    onSelected: _handleDestinationSelected,
                    extended: constraints.maxWidth >=
                        MainNavigationScreen.extendedRailBreakpoint,
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (!compactKeyboard)
                          PreferredSize(
                            preferredSize: topBar.preferredSize,
                            child: topBar,
                          ),
                        Expanded(child: _buildBody()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: compactKeyboard ? null : topBar,
          body: _buildBody(),
          bottomNavigationBar: compactKeyboard
              ? null
              : AppBottomNav(
                  items: MainNavigationScreen.navItems,
                  selectedIndex: _selectedIndex,
                  onSelected: _handleDestinationSelected,
                ),
        );
      },
    );
  }
}
