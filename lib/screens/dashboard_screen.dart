import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/widgets.dart';

/// Main Salary Scope dashboard built entirely from sample local data.
///
/// Sections on Home:
/// 1. Welcome section (greeting, role/location pills, profile avatar).
/// 2. Salary overview (`AppCard.hero` navy snapshot, range bar, stat tiles).
/// 3. Quick actions (check pay, add local salary entry, tips, market ranges).
/// 4. Navigation shortcuts (cards jumping to dashboard tabs / sheets).
/// 5. Recent activity (sample `SalaryEntry` records, tappable for breakdown).
///
/// Navigation chrome uses [AppBottomNav] on compact screens and
/// [AppNavigationRail] on wide screens (`>= 840px`), both driven by the single
/// [DashboardScreen.navItems] list.
///
/// All defaults come from bundled models in `sample_data.dart`. No network
/// requests or external storage are used.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.userName = 'Arjun',
    this.greeting = 'Welcome back',
    this.benchmark,
    this.initialEntries,
    this.initialNavIndex = 0,
    this.onViewBenchmark,
    this.onActivityTap,
    this.onAddSalary,
    this.onOpenBenchmark,
    this.onOpenNegotiationTips,
    this.onOpenSaved,
    this.onOpenProfile,
    this.onOpenSettings,
    this.onSignOut,
    this.onDestinationSelected,
  });

  final String userName;

  /// Deterministic greeting prefix (defaults to `'Welcome back'`).
  final String greeting;

  /// Primary benchmark shown in salary overview (defaults to
  /// [sampleBenchmarkResult]).
  final BenchmarkResult? benchmark;

  /// Optional initial activity entries (defaults to bundled sample entries).
  final List<SalaryEntry>? initialEntries;

  final int initialNavIndex;

  /// Custom handler for viewing benchmark/salary details. Defaults to an
  /// in-app detail bottom sheet using sample data.
  final ValueChanged<SalaryEntry>? onViewBenchmark;

  /// Optional handler for tapping a recent activity row. Falls back to
  /// [onViewBenchmark] or the detail bottom sheet.
  final ValueChanged<SalaryEntry>? onActivityTap;

  /// Notified after `Add salary` appends a new local demo entry.
  final VoidCallback? onAddSalary;

  final VoidCallback? onOpenBenchmark;
  final VoidCallback? onOpenNegotiationTips;
  final VoidCallback? onOpenSaved;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onSignOut;

  /// Called when the user taps a bottom-nav or navigation-rail destination.
  final ValueChanged<int>? onDestinationSelected;

  /// Single destination list shared by [AppBottomNav] and [AppNavigationRail].
  static const List<AppNavItem> navItems = <AppNavItem>[
    AppNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavItem(
      label: 'Explore',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart_rounded,
    ),
    AppNavItem(
      label: 'Tips',
      icon: Icons.lightbulb_outline_rounded,
      selectedIcon: Icons.lightbulb_rounded,
    ),
    AppNavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  static const String demoEmail = 'demo@salaryscope.app';

  /// Ordinal string for percentile rank, e.g. `38` -> `'38th'`.
  static String ordinal(int value) {
    final int mod100 = value % 100;
    if (mod100 >= 11 && mod100 <= 13) return '${value}th';
    switch (value % 10) {
      case 1:
        return '${value}st';
      case 2:
        return '${value}nd';
      case 3:
        return '${value}rd';
      default:
        return '${value}th';
    }
  }

  /// Default local sample entries for the recent activity feed.
  static List<SalaryEntry> defaultRecentEntries() {
    return <SalaryEntry>[
      sampleFlutterEntry.copyWith(
          recordedAt: DateTime.utc(2026, 12, 29, 10, 30)),
      sampleBackendEntry.copyWith(
          recordedAt: DateTime.utc(2026, 12, 28, 18, 15)),
      SalaryEntry(
        id: 'entry-003',
        role: sampleDesignerRole,
        location: sampleLondon,
        experience: sampleMidExperience,
        companySize: sampleMidSize,
        baseSalary: 72000,
        bonus: 6000,
        currency: 'GBP',
        period: SalaryPeriod.yearly,
        notes: 'Base salary plus annual bonus.',
        recordedAt: DateTime.utc(2026, 12, 27, 12),
      ),
      SalaryEntry(
        id: 'entry-004',
        role: sampleBackendRole,
        location: sampleRemoteGlobal,
        experience: sampleEntryExperience,
        companySize: sampleStartup,
        baseSalary: 98000,
        bonus: 5000,
        currency: 'USD',
        period: SalaryPeriod.yearly,
        notes: 'Remote entry-level band.',
        recordedAt: DateTime.utc(2026, 12, 26, 9),
      ),
    ];
  }

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const double _railBreakpoint = 840;
  static const List<String> _monthShortNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  late int _selectedNavIndex;
  late final List<SalaryEntry> _entries;
  int _addedCount = 0;

  BenchmarkResult get _benchmark => widget.benchmark ?? sampleBenchmarkResult;

  @override
  void initState() {
    super.initState();
    _selectedNavIndex = widget.initialNavIndex.clamp(
      0,
      DashboardScreen.navItems.length - 1,
    );
    _entries = List<SalaryEntry>.of(
      widget.initialEntries ?? DashboardScreen.defaultRecentEntries(),
    );
  }

  void _selectTab(int index) {
    if (_selectedNavIndex == index) return;
    setState(() => _selectedNavIndex = index);
  }

  void _handleNavDestination(int index) {
    setState(() => _selectedNavIndex = index);
    widget.onDestinationSelected?.call(index);
  }

  String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'SS';
    if (parts.length == 1) {
      final String p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _shortDate(DateTime? date) {
    if (date == null) return 'Sample';
    return '${date.day} ${_monthShortNames[(date.month - 1).clamp(0, 11)]}';
  }

  void _showSnackBar(String message) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _handleCheckPay() {
    final SalaryEntry entry = _benchmark.entry;
    if (widget.onViewBenchmark != null) {
      widget.onViewBenchmark!(entry);
      return;
    }
    _showEntryDetails(entry);
  }

  void _handleAddSalary() {
    // Cycles deterministic sample templates so repeated taps add variety.
    final int templateIndex = _addedCount % 3;
    _addedCount++;

    final SalaryEntry demoEntry = switch (templateIndex) {
      0 => sampleFlutterEntry.copyWith(
          id: 'local-added-$_addedCount',
          role: sampleDesignerRole,
          location: sampleBengaluru,
          companySize: sampleMidSize,
          baseSalary: 1350000,
          bonus: 100000,
          equity: 0,
          currency: 'INR',
          recordedAt: DateTime.utc(2026, 12, 29, 12),
        ),
      1 => sampleBackendEntry.copyWith(
          id: 'local-added-$_addedCount',
          location: sampleLondon,
          companySize: sampleLarge,
          baseSalary: 105000,
          bonus: 10000,
          equity: 8000,
          currency: 'USD',
          recordedAt: DateTime.utc(2026, 12, 29, 12),
        ),
      _ => sampleFlutterEntry.copyWith(
          id: 'local-added-$_addedCount',
          location: sampleRemoteGlobal,
          companySize: sampleStartup,
          baseSalary: 1420000,
          bonus: 90000,
          currency: 'INR',
          recordedAt: DateTime.utc(2026, 12, 29, 12),
        ),
    };

    setState(() => _entries.insert(0, demoEntry));
    _showSnackBar('Added a local sample entry (demo only, no server sync).');
    widget.onAddSalary?.call();
  }

  void _handleMarketRanges() {
    if (widget.onOpenBenchmark != null) {
      widget.onOpenBenchmark!();
      return;
    }
    _selectTab(1);
  }

  void _handleNegotiationTips() {
    if (widget.onOpenNegotiationTips != null) {
      widget.onOpenNegotiationTips!();
      return;
    }
    _selectTab(2);
  }

  void _handleProfileShortcut() {
    if (widget.onOpenProfile != null) {
      widget.onOpenProfile!();
      return;
    }
    _selectTab(3);
  }

  void _handleSavedShortcut() {
    if (widget.onOpenSaved != null) {
      widget.onOpenSaved!();
      return;
    }
    _showSavedEntriesSheet();
  }

  void _handleSettings() {
    if (widget.onOpenSettings != null) {
      widget.onOpenSettings!();
      return;
    }
    _showSnackBar('Settings are demo-only in this milestone.');
  }

  void _handleSignOut() {
    if (widget.onSignOut != null) {
      widget.onSignOut!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _showSnackBar('Signed out of demo session.');
    }
  }

  void _handleActivityTap(SalaryEntry entry) {
    if (widget.onActivityTap != null) {
      widget.onActivityTap!(entry);
      return;
    }
    if (widget.onViewBenchmark != null) {
      widget.onViewBenchmark!(entry);
      return;
    }
    _showEntryDetails(entry);
  }

  BenchmarkResult _benchmarkForEntry(SalaryEntry entry) {
    final BenchmarkResult base = _benchmark;
    if (entry.currency == base.range.currency &&
        entry.role.id == base.entry.role.id) {
      return base.copyWith(entry: entry);
    }
    final SalaryRange range;
    if (entry.currency == sampleInrRange.currency) {
      range = sampleInrRange;
    } else if (entry.currency == sampleUsdRange.currency) {
      range = sampleUsdRange;
    } else {
      final double basePay = entry.baseSalary > 0 ? entry.baseSalary : 70000;
      range = SalaryRange(
        min: basePay * 0.8,
        max: basePay * 1.35,
        median: basePay * 1.05,
        currency: entry.currency,
        period: entry.period,
        sampleSize: 64,
      );
    }
    final double computedPercentile = range.spread > 0
        ? ((entry.totalCompensation - range.min) / range.spread * 100)
            .clamp(5.0, 95.0)
        : 50.0;

    return BenchmarkResult(
      entry: entry,
      range: range,
      percentile: computedPercentile,
      sampleSize: range.sampleSize,
      tips: sampleNegotiationTips,
    );
  }

  Future<void> _showEntryDetails(SalaryEntry entry) {
    final BenchmarkResult bm = _benchmarkForEntry(entry);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final bool isDark =
            Theme.of(sheetContext).brightness == Brightness.dark;
        final Color titleColor = isDark ? AppColors.white : AppColors.navy;
        final Color bodyColor =
            isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Column(
              key: const Key('dashboard-detail-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Salary breakdown',
                  style: AppTypography.headlineSmall.copyWith(
                    color: titleColor,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  '${entry.role.displayName} · ${entry.location.city}',
                  style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                ),
                AppSpacing.vGapMd,
                _AmountRow(
                  label: 'Base salary',
                  value: CurrencyFormatter.full(
                    entry.baseSalary,
                    entry.currency,
                  ),
                ),
                _AmountRow(
                  label: 'Bonus',
                  value: CurrencyFormatter.full(entry.bonus, entry.currency),
                ),
                _AmountRow(
                  label: 'Equity',
                  value: CurrencyFormatter.full(entry.equity, entry.currency),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xs,
                  ),
                  child: Divider(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
                _AmountRow(
                  label: 'Total compensation',
                  value: CurrencyFormatter.full(
                    entry.totalCompensation,
                    entry.currency,
                  ),
                  isEmphasized: true,
                ),
                AppSpacing.vGapMd,
                SalaryRangeBar(
                  range: bm.range,
                  markerValue: entry.totalCompensation,
                ),
                AppSpacing.vGapXs,
                Text(
                  '${bm.position.label} · ${DashboardScreen.ordinal(bm.percentile.round())} percentile · ${bm.sampleSize} samples',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
                if (bm.tips.isNotEmpty) ...<Widget>[
                  AppSpacing.vGapMd,
                  AppCard.accent(
                    padding: AppSpacing.cardPaddingCompact,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          bm.tips.first.title,
                          style: AppTypography.titleSmall.copyWith(
                            color: titleColor,
                          ),
                        ),
                        AppSpacing.vGapXxs,
                        Text(
                          '"${bm.tips.first.suggestedScript}"',
                          style: AppTypography.bodySmall.copyWith(
                            color: bodyColor,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                AppSpacing.vGapLg,
                AppButton.primary(
                  key: const Key('dashboard-sheet-close-button'),
                  label: 'Close',
                  isExpanded: true,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSavedEntriesSheet() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final bool isDark =
            Theme.of(sheetContext).brightness == Brightness.dark;
        final Color titleColor = isDark ? AppColors.white : AppColors.navy;
        final Color bodyColor =
            isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Column(
              key: const Key('dashboard-saved-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Saved salary entries',
                  style: AppTypography.headlineSmall.copyWith(
                    color: titleColor,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  '${_entries.length} local sample records',
                  style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                ),
                AppSpacing.vGapMd,
                for (int i = 0; i < _entries.length; i++) ...<Widget>[
                  if (i > 0) AppSpacing.vGapSm,
                  _ActivityCard(
                    entry: _entries[i],
                    dateLabel: _shortDate(_entries[i].recordedAt),
                    isDark: isDark,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _showEntryDetails(_entries[i]);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;
        final bool useRail = constraints.maxWidth >= _railBreakpoint;
        final AppTopBar topBar = AppTopBar(
          title: 'Salary Scope',
          automaticallyImplyLeading: false,
          leading: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: AppLogoMark(size: 32, elevated: false),
          ),
          actions: <Widget>[
            AppIconButton(
              key: const Key('dashboard-notifications-button'),
              icon: Icons.notifications_none_rounded,
              tooltip: 'Notifications',
              onPressed: () =>
                  _showSnackBar('No new notifications in sample data.'),
            ),
            AppIconButton(
              key: const Key('dashboard-settings-button'),
              icon: Icons.settings_outlined,
              tooltip: 'Settings',
              onPressed: _handleSettings,
            ),
            AppSpacing.hGapXs,
          ],
        );

        if (useRail) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppNavigationRail(
                    items: DashboardScreen.navItems,
                    selectedIndex: _selectedNavIndex,
                    onSelected: _handleNavDestination,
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
                        PreferredSize(
                          preferredSize: topBar.preferredSize,
                          child: topBar,
                        ),
                        Expanded(child: _buildTabBody(context)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: topBar,
          body: SafeArea(top: false, child: _buildTabBody(context)),
          bottomNavigationBar: AppBottomNav(
            items: DashboardScreen.navItems,
            selectedIndex: _selectedNavIndex,
            onSelected: _handleNavDestination,
          ),
        );
      },
    );
  }

  Widget _buildTabBody(BuildContext context) {
    switch (_selectedNavIndex) {
      case 1:
        return _buildExploreTab(context);
      case 2:
        return _buildTipsTab(context);
      case 3:
        return _buildProfileTab(context);
      default:
        return _buildHomeTab(context);
    }
  }

  Widget _buildHomeTab(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return SingleChildScrollView(
      key: const Key('dashboard-home-scroll'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double contentWidth = constraints.maxWidth;
          final int quickColumns = contentWidth >= 1040 ? 4 : 2;
          final double quickTileWidth =
              (contentWidth - (quickColumns - 1) * AppSpacing.md) /
                  quickColumns;

          final List<_QuickActionData> quickActions = <_QuickActionData>[
            _QuickActionData(
              key: const Key('dashboard-quick-check-pay'),
              icon: Icons.calculate_outlined,
              title: 'Check pay',
              onTap: _handleCheckPay,
            ),
            _QuickActionData(
              key: const Key('dashboard-quick-add-salary'),
              icon: Icons.post_add_rounded,
              title: 'Add salary',
              onTap: _handleAddSalary,
            ),
            _QuickActionData(
              key: const Key('dashboard-quick-get-tips'),
              icon: Icons.lightbulb_outline_rounded,
              title: 'Get tips',
              onTap: _handleNegotiationTips,
            ),
            _QuickActionData(
              key: const Key('dashboard-quick-market-ranges'),
              icon: Icons.bar_chart_rounded,
              title: 'Market ranges',
              onTap: _handleMarketRanges,
            ),
          ];

          final List<_ShortcutData> shortcuts = <_ShortcutData>[
            _ShortcutData(
              key: const Key('dashboard-shortcut-explore'),
              icon: Icons.query_stats_rounded,
              title: 'Benchmark explorer',
              subtitle: 'Role and city pay bands',
              onTap: _handleMarketRanges,
            ),
            _ShortcutData(
              key: const Key('dashboard-shortcut-tips'),
              icon: Icons.forum_outlined,
              title: 'Negotiation guide',
              subtitle: 'Tips and ready-to-use scripts',
              onTap: _handleNegotiationTips,
            ),
            _ShortcutData(
              key: const Key('dashboard-shortcut-saved'),
              icon: Icons.bookmark_outline_rounded,
              title: 'Saved salary entries',
              subtitle: '${_entries.length} local sample records',
              onTap: _handleSavedShortcut,
            ),
            _ShortcutData(
              key: const Key('dashboard-shortcut-profile'),
              icon: Icons.shield_outlined,
              title: 'Profile & privacy',
              subtitle: 'Offline-first preferences',
              onTap: _handleProfileShortcut,
            ),
          ];

          final int shortcutColumns = contentWidth >= 560 ? 2 : 1;
          final double shortcutWidth =
              (contentWidth - (shortcutColumns - 1) * AppSpacing.md) /
                  shortcutColumns;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // 1. Welcome section
              _buildWelcomeSection(
                titleColor: titleColor,
                bodyColor: bodyColor,
                isDark: isDark,
              ),
              AppSpacing.vGapXl,

              // 2. Salary overview
              const _SectionHeader(
                title: 'Salary overview',
                subtitle: 'Bundled sample benchmark · Offline snapshot',
              ),
              AppSpacing.vGapSm,
              _buildSalaryOverview(isDark: isDark),
              AppSpacing.vGapMd,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: _StatCard(
                      label: 'Base pay',
                      value: CurrencyFormatter.compact(
                        _benchmark.entry.baseSalary,
                        _benchmark.entry.currency,
                      ),
                    ),
                  ),
                  AppSpacing.hGapMd,
                  Expanded(
                    child: _StatCard(
                      label: 'Market rank',
                      value: DashboardScreen.ordinal(
                        _benchmark.percentile.round(),
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.vGapXl,

              // 3. Quick actions
              const _SectionHeader(
                title: 'Quick actions',
                subtitle: 'Common tasks using local sample data',
              ),
              AppSpacing.vGapSm,
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: <Widget>[
                  for (final _QuickActionData action in quickActions)
                    SizedBox(
                      width: quickTileWidth,
                      child: _QuickActionCard(
                        data: action,
                        isDark: isDark,
                      ),
                    ),
                ],
              ),
              AppSpacing.vGapXl,

              // 4. Navigation shortcuts
              const _SectionHeader(
                title: 'Navigation shortcuts',
                subtitle: 'Jump to key areas of Salary Scope',
              ),
              AppSpacing.vGapSm,
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final _ShortcutData shortcut in shortcuts)
                    SizedBox(
                      width: shortcutWidth,
                      child: _ShortcutCard(
                        data: shortcut,
                        isDark: isDark,
                      ),
                    ),
                ],
              ),
              AppSpacing.vGapXl,

              // 5. Recent activity
              _SectionHeader(
                title: 'Recent activity',
                subtitle:
                    '${_entries.length} sample records · Stored on this device',
              ),
              AppSpacing.vGapSm,
              for (int i = 0; i < _entries.length; i++) ...<Widget>[
                if (i > 0) AppSpacing.vGapSm,
                _ActivityCard(
                  key: Key('dashboard-activity-item-${_entries[i].id}'),
                  entry: _entries[i],
                  dateLabel: _shortDate(_entries[i].recordedAt),
                  isDark: isDark,
                  onTap: () => _handleActivityTap(_entries[i]),
                ),
              ],
              AppSpacing.vGapMd,
            ],
          );
        },
      ),
    );
  }

  Widget _buildWelcomeSection({
    required Color titleColor,
    required Color bodyColor,
    required bool isDark,
  }) {
    final SalaryEntry entry = _benchmark.entry;

    return Column(
      key: const Key('dashboard-welcome-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${widget.greeting}, ${widget.userName}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    'Here is your salary snapshot for today.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                  ),
                ],
              ),
            ),
            AppSpacing.hGapSm,
            Tooltip(
              message: 'Open profile',
              child: Material(
                color:
                    isDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft,
                shape: CircleBorder(
                  side: BorderSide(
                    color: AppColors.teal.withValues(alpha: 0.35),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const Key('dashboard-welcome-avatar'),
                  onTap: _handleProfileShortcut,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Text(
                        _initials(widget.userName),
                        style: AppTypography.titleMedium.copyWith(
                          color:
                              isDark ? AppColors.tealLight : AppColors.tealDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        AppSpacing.vGapMd,
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            _InfoPill(
              icon: Icons.work_outline_rounded,
              label: entry.role.title,
              isDark: isDark,
            ),
            _InfoPill(
              icon: Icons.location_on_outlined,
              label: entry.location.city,
              isDark: isDark,
            ),
            const _InfoPill(
              icon: Icons.offline_bolt_outlined,
              label: 'Sample data',
              isDark: false,
              forceAccent: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSalaryOverview({required bool isDark}) {
    final BenchmarkResult bm = _benchmark;
    final SalaryEntry entry = bm.entry;

    return AppCard.hero(
      key: const Key('dashboard-overview-card'),
      onTap: _handleCheckPay,
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              _HeroPill(label: bm.position.label),
              _HeroPill(
                label:
                    'Confidence ${bm.confidence[0].toUpperCase()}${bm.confidence.substring(1)}',
              ),
            ],
          ),
          AppSpacing.vGapMd,
          Text(
            'Market median · ${entry.location.city}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          AppSpacing.vGapXxs,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.full(bm.marketMedian, bm.range.currency),
              style: AppTypography.amountLarge.copyWith(
                color: AppColors.white,
              ),
            ),
          ),
          AppSpacing.vGapXs,
          Text(
            '${entry.role.title} · ${entry.experience.label}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          AppSpacing.vGapLg,
          SalaryRangeBar(
            range: bm.range,
            markerValue: entry.totalCompensation,
            onDark: true,
          ),
          AppSpacing.vGapLg,
          AppButton.primary(
            key: const Key('dashboard-overview-cta'),
            label: 'View details',
            isExpanded: true,
            onDark: true,
            onPressed: _handleCheckPay,
          ),
        ],
      ),
    );
  }

  Widget _buildExploreTab(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    const List<_RangeSampleData> samples = <_RangeSampleData>[
      _RangeSampleData(
        title: 'Flutter Developer',
        subtitle: 'Bengaluru · 3–5 years',
        range: sampleInrRange,
        marker: 1640000,
      ),
      _RangeSampleData(
        title: 'Senior Backend Engineer',
        subtitle: 'Remote · Annual USD',
        range: sampleUsdRange,
        marker: 160000,
      ),
      _RangeSampleData(
        title: 'Product Designer',
        subtitle: 'London · Annual GBP',
        range: SalaryRange(
          min: 58000,
          max: 96000,
          median: 76000,
          currency: 'GBP',
          sampleSize: 62,
        ),
        marker: 72000,
      ),
    ];

    return SingleChildScrollView(
      key: const Key('dashboard-explore-tab'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Market salary ranges',
            style: AppTypography.headlineSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Sample salary bands across roles and locations (local data only).',
            style: AppTypography.bodyMedium.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapLg,
          for (int i = 0; i < samples.length; i++) ...<Widget>[
            if (i > 0) AppSpacing.vGapMd,
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    samples[i].title,
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    '${samples[i].subtitle} · ${samples[i].range.sampleSize} samples',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapMd,
                  SalaryRangeBar(
                    range: samples[i].range,
                    markerValue: samples[i].marker,
                  ),
                ],
              ),
            ),
          ],
          AppSpacing.vGapLg,
          AppButton.primary(
            label: 'Back to home',
            isExpanded: true,
            onPressed: () => _selectTab(0),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsTab(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return SingleChildScrollView(
      key: const Key('dashboard-tips-tab'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Negotiation tips',
            style: AppTypography.headlineSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Practical scripts from bundled sample guidance.',
            style: AppTypography.bodyMedium.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapLg,
          for (final NegotiationTip tip in sampleNegotiationTips) ...<Widget>[
            AppCard(
              variant: tip.priority >= 5
                  ? AppCardVariant.accent
                  : AppCardVariant.standard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    tip.category.toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(
                      color: isDark ? AppColors.tealLight : AppColors.tealDark,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    tip.title,
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    tip.description,
                    style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapSm,
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.cardPaddingCompact,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.navyDark : AppColors.white,
                      borderRadius: AppRadii.radiusMd,
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                      ),
                    ),
                    child: SelectableText(
                      '"${tip.suggestedScript}"',
                      style: AppTypography.bodyMedium.copyWith(
                        color: titleColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,
          ],
        ],
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return SingleChildScrollView(
      key: const Key('dashboard-profile-tab'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Profile & privacy',
            style: AppTypography.headlineSmall.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Demo profile backed by local sample data only.',
            style: AppTypography.bodyMedium.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapLg,
          AppCard(
            child: Row(
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : AppColors.tealSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      _initials(widget.userName),
                      style: AppTypography.titleLarge.copyWith(
                        color:
                            isDark ? AppColors.tealLight : AppColors.tealDark,
                      ),
                    ),
                  ),
                ),
                AppSpacing.hGapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium.copyWith(
                          color: titleColor,
                        ),
                      ),
                      Text(
                        DashboardScreen.demoEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: bodyColor,
                        ),
                      ),
                      Text(
                        _benchmark.entry.role.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: bodyColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.vGapMd,
          AppCard.accent(
            child: Text(
              'Offline-first: Salary Scope keeps sample benchmarks on this '
              'device. No personal data is uploaded.',
              style: AppTypography.bodyMedium.copyWith(
                color: isDark ? AppColors.white : AppColors.navy,
              ),
            ),
          ),
          AppSpacing.vGapLg,
          AppButton.outlined(
            label: 'App settings',
            isExpanded: true,
            onPressed: _handleSettings,
          ),
          AppSpacing.vGapSm,
          AppButton.primary(
            key: const Key('dashboard-sign-out-button'),
            label: 'Sign out',
            isExpanded: true,
            onPressed: _handleSignOut,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.titleLarge.copyWith(
            color: isDark ? AppColors.white : AppColors.navy,
          ),
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(
            color: isDark
                ? AppColors.textSecondaryOnDark
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.isDark});

  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft,
        borderRadius: AppRadii.radiusMd,
      ),
      child: Icon(
        icon,
        size: 20,
        color: isDark ? AppColors.tealLight : AppColors.tealDark,
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.isDark,
    this.forceAccent = false,
  });

  final IconData icon;
  final String label;
  final bool isDark;
  final bool forceAccent;

  @override
  Widget build(BuildContext context) {
    final bool darkSurface = forceAccent ? false : isDark;
    final Color bg =
        darkSurface ? AppColors.darkSurfaceElevated : AppColors.tealSoft;
    final Color fg = darkSurface ? AppColors.tealLight : AppColors.tealDark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.radiusPill,
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelMedium.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: 0.22),
        borderRadius: AppRadii.radiusPill,
        border: Border.all(color: AppColors.tealLight.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(color: AppColors.tealLight),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AppCard(
      padding: AppSpacing.cardPaddingCompact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXxs,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.amountMedium.copyWith(color: titleColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final Key key;
  final IconData icon;
  final String title;
  final VoidCallback onTap;
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.data, required this.isDark});

  final _QuickActionData data;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;

    return AppCard(
      key: data.key,
      onTap: data.onTap,
      padding: AppSpacing.cardPaddingCompact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _IconBadge(icon: data.icon, isDark: isDark),
          AppSpacing.vGapSm,
          Text(
            data.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall.copyWith(color: titleColor),
          ),
        ],
      ),
    );
  }
}

class _ShortcutData {
  const _ShortcutData({
    required this.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Key key;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({required this.data, required this.isDark});

  final _ShortcutData data;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AppCard(
      key: data.key,
      onTap: data.onTap,
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: <Widget>[
          _IconBadge(icon: data.icon, isDark: isDark),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
                Text(
                  data.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 22, color: bodyColor),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    super.key,
    required this.entry,
    required this.dateLabel,
    required this.isDark,
    required this.onTap,
  });

  final SalaryEntry entry;
  final String dateLabel;
  final bool isDark;
  final VoidCallback onTap;

  IconData get _icon {
    final String family = entry.role.family.toLowerCase();
    if (family.contains('design')) return Icons.palette_outlined;
    if (family.contains('engineer')) return Icons.code_rounded;
    return Icons.work_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AppCard(
      onTap: onTap,
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: <Widget>[
          _IconBadge(icon: _icon, isDark: isDark),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.role.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(color: titleColor),
                ),
                Text(
                  '${entry.location.city} · ${entry.experience.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
              ],
            ),
          ),
          AppSpacing.hGapXs,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                CurrencyFormatter.compact(
                  entry.totalCompensation,
                  entry.currency,
                ),
                maxLines: 1,
                style: AppTypography.amountSmall.copyWith(color: titleColor),
              ),
              Text(
                dateLabel,
                maxLines: 1,
                style: AppTypography.bodySmall.copyWith(color: bodyColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.isEmphasized = false,
  });

  final String label;
  final String value;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = isDark ? AppColors.white : AppColors.navy;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: (isEmphasized
                      ? AppTypography.titleSmall
                      : AppTypography.bodyMedium)
                  .copyWith(color: isEmphasized ? color : null),
            ),
          ),
          AppSpacing.hGapSm,
          Text(
            value,
            style: (isEmphasized
                    ? AppTypography.amountSmall
                    : AppTypography.titleSmall)
                .copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _RangeSampleData {
  const _RangeSampleData({
    required this.title,
    required this.subtitle,
    required this.range,
    required this.marker,
  });

  final String title;
  final String subtitle;
  final SalaryRange range;
  final double marker;
}
