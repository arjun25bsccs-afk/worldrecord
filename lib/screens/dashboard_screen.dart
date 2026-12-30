import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/widgets.dart';

/// Home dashboard tab content built entirely from sample local data.
///
/// Sections on Home:
/// 1. Welcome section (greeting, role/location pills, profile avatar).
/// 1b. Segment filters (job role, city, experience and company size; each
/// defaults to `All`, and the Recent activity list updates accordingly).
/// 2. Salary overview (`AppCard.hero` navy snapshot, range bar, stat tiles).
/// 3. Quick actions (check pay, add local salary entry, tips, market ranges).
/// 4. Navigation shortcuts (cards jumping to shell tabs / local sheets).
/// 5. Recent activity (sample `SalaryEntry` records, tappable for breakdown).
///
/// Bottom navigation is owned by `MainNavigationScreen`. Pass [embedded] as
/// true when placed inside that shell so this widget renders only its
/// scrollable Home body without a nested `Scaffold` or app bar; cross-tab
/// actions are delegated through [onOpenBenchmark], [onOpenProfile] and
/// [onOpenNegotiationTips].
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
    this.embedded = false,
    this.scrollController,
    this.onViewBenchmark,
    this.onActivityTap,
    this.onAddSalary,
    this.onOpenBenchmark,
    this.onOpenNegotiationTips,
    this.onOpenSaved,
    this.onOpenProfile,
    this.onOpenCompare,
    this.onOpenTrends,
  });

  final String userName;

  /// Deterministic greeting prefix (defaults to `'Welcome back'`).
  final String greeting;

  /// Primary benchmark shown in salary overview (defaults to
  /// [sampleBenchmarkResult]).
  final BenchmarkResult? benchmark;

  /// Optional initial activity entries (defaults to bundled sample entries).
  final List<SalaryEntry>? initialEntries;

  /// When true, renders only the Home scrollable body for embedding inside a
  /// parent navigation shell's `Scaffold`.
  final bool embedded;

  /// Optional external scroll controller (used by the navigation shell for
  /// scroll-position preservation and re-tap-to-top).
  final ScrollController? scrollController;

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

  /// Optional handler for the Compare shortcut (defaults to a shell hint).
  final VoidCallback? onOpenCompare;

  /// Optional handler for the Trends shortcut (defaults to a shell hint).
  final VoidCallback? onOpenTrends;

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

  late final List<SalaryEntry> _entries;
  int _addedCount = 0;

  /// Selected segment filter values; `null` means `All`.
  late String? _roleId;
  late String? _locationId;
  late int? _experienceMinYears;
  late String? _sizeId;

  BenchmarkResult get _benchmark => widget.benchmark ?? sampleBenchmarkResult;

  @override
  void initState() {
    super.initState();
    _entries = List<SalaryEntry>.of(
      widget.initialEntries ?? DashboardScreen.defaultRecentEntries(),
    );
    _roleId = null;
    _locationId = null;
    _experienceMinYears = null;
    _sizeId = null;
  }

  void _resetFilters() {
    setState(() {
      _roleId = null;
      _locationId = null;
      _experienceMinYears = null;
      _sizeId = null;
    });
  }

  bool _entryMatchesFilters(SalaryEntry entry) {
    if (_roleId != null && entry.role.id != _roleId) return false;
    if (_locationId != null && entry.location.id != _locationId) {
      return false;
    }
    if (_experienceMinYears != null &&
        entry.experience.minYears != _experienceMinYears) {
      return false;
    }
    if (_sizeId != null && entry.companySize.id != _sizeId) return false;
    return true;
  }

  List<SalaryEntry> get _filteredEntries {
    if (_roleId == null &&
        _locationId == null &&
        _experienceMinYears == null &&
        _sizeId == null) {
      return _entries;
    }
    return _entries.where(_entryMatchesFilters).toList();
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
    _showSnackBar('Open the Benchmark tab for market salary ranges.');
  }

  void _handleNegotiationTips() {
    if (widget.onOpenNegotiationTips != null) {
      widget.onOpenNegotiationTips!();
      return;
    }
    _showNegotiationTipsSheet();
  }

  void _handleProfileShortcut() {
    if (widget.onOpenProfile != null) {
      widget.onOpenProfile!();
      return;
    }
    _showSnackBar('Open the Profile tab for profile settings.');
  }

  void _handleSavedShortcut() {
    if (widget.onOpenSaved != null) {
      widget.onOpenSaved!();
      return;
    }
    _showSavedEntriesSheet();
  }

  void _handleCompareShortcut() {
    if (widget.onOpenCompare != null) {
      widget.onOpenCompare!();
      return;
    }
    _showSnackBar('Open the Compare tab to compare two offers.');
  }

  void _handleTrendsShortcut() {
    if (widget.onOpenTrends != null) {
      widget.onOpenTrends!();
      return;
    }
    _showSnackBar('Open the Trends tab for salary trend charts.');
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

        final double kb = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl + kb,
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

        final double kb = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl + kb,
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

  Future<void> _showNegotiationTipsSheet() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final bool isDark =
            Theme.of(sheetContext).brightness == Brightness.dark;
        final double kb = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl + kb,
            ),
            child: Column(
              key: const Key('dashboard-tips-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Negotiation tips',
                  style: AppTypography.headlineSmall.copyWith(
                    color: isDark ? AppColors.white : AppColors.navy,
                  ),
                ),
                AppSpacing.vGapXxs,
                Text(
                  'Practical scripts from bundled sample guidance.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryOnDark
                        : AppColors.textSecondary,
                  ),
                ),
                AppSpacing.vGapMd,
                for (int i = 0;
                    i < sampleNegotiationTips.length;
                    i++) ...<Widget>[
                  if (i > 0) AppSpacing.vGapSm,
                  NegotiationTipCard(tip: sampleNegotiationTips[i]),
                ],
                AppSpacing.vGapLg,
                AppButton.primary(
                  key: const Key('dashboard-tips-close-button'),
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

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return SafeArea(top: false, child: _buildHomeTab(context));
    }

    return Scaffold(
      appBar: const AppTopBar(
        title: 'Salary Scope',
        subtitle: 'Home overview',
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: EdgeInsets.only(left: AppSpacing.md),
          child: AppLogoMark(size: 32, elevated: false),
        ),
      ),
      body: SafeArea(top: false, child: _buildHomeTab(context)),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return SingleChildScrollView(
      key: const Key('dashboard-home-scroll'),
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double contentWidth = constraints.maxWidth;
          final int quickColumns =
              contentWidth >= 1040 ? 4 : (contentWidth >= 320 ? 2 : 1);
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
              key: const Key('dashboard-shortcut-compare'),
              icon: Icons.compare_arrows_rounded,
              title: 'Compare offers',
              subtitle: 'Side-by-side package totals',
              onTap: _handleCompareShortcut,
            ),
            _ShortcutData(
              key: const Key('dashboard-shortcut-trends'),
              icon: Icons.trending_up_rounded,
              title: 'Market trends',
              subtitle: 'Salary growth over time',
              onTap: _handleTrendsShortcut,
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

              // 1b. Segment filters
              _buildSegmentFiltersCard(isDark: isDark),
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
                    '${_filteredEntries.length} sample records · Stored on this device',
              ),
              AppSpacing.vGapSm,
              if (_filteredEntries.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                  ),
                  child: Text(
                    'No entries match the current filters.',
                    key: const Key('dashboard-activity-empty'),
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                  ),
                )
              else
                for (int i = 0; i < _filteredEntries.length; i++) ...<Widget>[
                  if (i > 0) AppSpacing.vGapSm,
                  _ActivityCard(
                    key: Key(
                        'dashboard-activity-item-${_filteredEntries[i].id}'),
                    entry: _filteredEntries[i],
                    dateLabel: _shortDate(_filteredEntries[i].recordedAt),
                    isDark: isDark,
                    onTap: () => _handleActivityTap(_filteredEntries[i]),
                  ),
                ],
              AppSpacing.vGapMd,
            ],
          );
        },
      ),
    );
  }

  Widget _buildSegmentFiltersCard({required bool isDark}) {
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final String roleValue = _roleId ?? 'all';
    final String locationValue = _locationId ?? 'all';
    final int? experienceValue = _experienceMinYears;
    final String sizeValue = _sizeId ?? 'all';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Segment filters',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium.copyWith(color: titleColor),
                ),
              ),
              AppButton.text(
                key: const Key('dashboard-reset-filters-button'),
                label: 'Reset',
                isCompact: true,
                onPressed: _resetFilters,
              ),
            ],
          ),
          AppSpacing.vGapXs,
          KeyedSubtree(
            key: const Key('dashboard-role-dropdown'),
            child: AppDropdownField<String>(
              key: ValueKey<String>('dash-role-$roleValue'),
              label: 'Job role',
              initialValue: roleValue,
              options: <AppDropdownOption<String>>[
                const AppDropdownOption<String>(value: 'all', label: 'All'),
                for (final JobRole role in sampleJobRoles)
                  AppDropdownOption<String>(value: role.id, label: role.title),
              ],
              onChanged: (String? value) {
                setState(() => _roleId = value == 'all' ? null : value);
              },
            ),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: const Key('dashboard-city-dropdown'),
            child: AppDropdownField<String>(
              key: ValueKey<String>('dash-city-$locationValue'),
              label: 'City',
              initialValue: locationValue,
              options: <AppDropdownOption<String>>[
                const AppDropdownOption<String>(value: 'all', label: 'All'),
                for (final Location location in sampleLocations)
                  AppDropdownOption<String>(
                    value: location.id,
                    label: location.city,
                  ),
              ],
              onChanged: (String? value) {
                setState(() => _locationId = value == 'all' ? null : value);
              },
            ),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: const Key('dashboard-experience-dropdown'),
            child: AppDropdownField<int>(
              key: ValueKey<String>('dash-exp-${experienceValue ?? -1}'),
              label: 'Experience',
              initialValue: experienceValue ?? -1,
              options: <AppDropdownOption<int>>[
                const AppDropdownOption<int>(value: -1, label: 'All'),
                for (final ExperienceRange exp in sampleExperienceRanges)
                  AppDropdownOption<int>(
                    value: exp.minYears,
                    label: exp.displayName,
                  ),
              ],
              onChanged: (int? value) {
                setState(() {
                  _experienceMinYears =
                      (value == null || value == -1) ? null : value;
                });
              },
            ),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: const Key('dashboard-size-dropdown'),
            child: AppDropdownField<String>(
              key: ValueKey<String>('dash-size-$sizeValue'),
              label: 'Company size',
              initialValue: sizeValue,
              options: <AppDropdownOption<String>>[
                const AppDropdownOption<String>(value: 'all', label: 'All'),
                for (final CompanySize size in sampleCompanySizes)
                  AppDropdownOption<String>(value: size.id, label: size.label),
              ],
              onChanged: (String? value) {
                setState(() => _sizeId = value == 'all' ? null : value);
              },
            ),
          ),
        ],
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
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  CurrencyFormatter.compact(
                    entry.totalCompensation,
                    entry.currency,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.amountSmall.copyWith(color: titleColor),
                ),
                Text(
                  dateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(color: bodyColor),
                ),
              ],
            ),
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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: (isEmphasized
                      ? AppTypography.titleSmall
                      : AppTypography.bodyMedium)
                  .copyWith(color: isEmphasized ? color : null),
            ),
          ),
          AppSpacing.hGapSm,
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: (isEmphasized
                        ? AppTypography.amountSmall
                        : AppTypography.titleSmall)
                    .copyWith(color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
