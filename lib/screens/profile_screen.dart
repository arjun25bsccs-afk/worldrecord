import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/anonymous_submission.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../widgets/widgets.dart';
import 'anonymous_salary_submission_screen.dart';
import 'profile_detail_screen.dart';
import 'settings_screen.dart';

/// Profile tab: demo identity card, local-only preferences, privacy notice,
/// anonymous salary submission entry point and Sign out.
///
/// All toggles and dropdown selections are session-local (in memory) and are
/// preserved across tab switches by the shell's `IndexedStack`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.scrollController,
    this.userName = 'Arjun',
    this.email = demoEmail,
    this.onSignOut,
    this.onOpenAnonymousSubmission,
    this.onOpenProfileDetail,
    this.onOpenSettings,
    this.submissionStore,
    this.initialThemeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  static const String demoEmail = 'demo@salaryscope.app';

  final ScrollController? scrollController;
  final String userName;
  final String email;
  final VoidCallback? onSignOut;

  /// Optional override for opening the M15 anonymous salary submission screen.
  /// Defaults to pushing [AnonymousSalarySubmissionScreen] sharing this
  /// profile's session-local submission store.
  final VoidCallback? onOpenAnonymousSubmission;

  /// Optional override for opening the M19 detailed profile editor. Defaults
  /// to pushing [ProfileDetailScreen] pre-filled with this profile's current
  /// session-local values and syncing saved values back here.
  final VoidCallback? onOpenProfileDetail;

  /// Optional override for opening the M20 settings screen.
  final VoidCallback? onOpenSettings;

  /// Optional externally supplied local-only submission store. When omitted,
  /// ProfileScreen keeps one session-local store across pushes.
  final AnonymousSubmissionStore? submissionStore;

  /// Initial theme mode shown in the settings screen.
  final ThemeMode initialThemeMode;

  /// Called when theme mode is changed from settings.
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  static String initialsFor(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'SS';
    if (parts.length == 1) {
      final String p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _displayName;
  late String _email;
  bool _anonymousSharing = false;
  bool _payAlerts = true;
  String _preferredCurrency = 'INR';
  late ThemeMode _themeMode;
  bool _marketUpdates = true;
  bool _negotiationReminders = false;
  bool _weeklyDigest = false;

  late final AnonymousSubmissionStore _submissionStore =
      widget.submissionStore ?? AnonymousSubmissionStore();

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName;
    _email = widget.email;
    _themeMode = widget.initialThemeMode;
  }

  void _openAnonymousSubmission() {
    if (widget.onOpenAnonymousSubmission != null) {
      widget.onOpenAnonymousSubmission!();
      return;
    }
    Navigator.of(context)
        .push(
      MaterialPageRoute<void>(
        builder: (_) => AnonymousSalarySubmissionScreen(
          store: _submissionStore,
          onSubmitted: (_) {
            if (mounted) setState(() {});
          },
        ),
      ),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openProfileDetail() {
    if (widget.onOpenProfileDetail != null) {
      widget.onOpenProfileDetail!();
      return;
    }
    Navigator.of(context)
        .push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileDetailScreen(
          initialDisplayName: _displayName,
          initialEmail: _email,
          initialAnonymousSharing: _anonymousSharing,
          initialPayAlerts: _payAlerts,
          initialPreferredCurrency: _preferredCurrency,
          onSave: (ProfileSessionSnapshot snapshot) {
            if (mounted) {
              setState(() {
                _displayName = snapshot.displayName;
                _email = snapshot.email;
                _anonymousSharing = snapshot.anonymousSharing;
                _payAlerts = snapshot.payAlerts;
                _preferredCurrency = snapshot.preferredCurrency;
              });
            }
          },
        ),
      ),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openSettings() {
    if (widget.onOpenSettings != null) {
      widget.onOpenSettings!();
      return;
    }
    Navigator.of(context)
        .push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          initialThemeMode: _themeMode,
          initialPayAlerts: _payAlerts,
          initialMarketUpdates: _marketUpdates,
          initialNegotiationReminders: _negotiationReminders,
          initialWeeklyDigest: _weeklyDigest,
          onThemeModeChanged: (ThemeMode mode) {
            if (mounted) setState(() => _themeMode = mode);
            widget.onThemeModeChanged?.call(mode);
          },
          onSave: (SettingsSessionSnapshot snapshot) {
            if (mounted) {
              setState(() {
                _themeMode = snapshot.themeMode;
                _payAlerts = snapshot.payAlerts;
                _marketUpdates = snapshot.marketUpdates;
                _negotiationReminders = snapshot.negotiationReminders;
                _weeklyDigest = snapshot.weeklyDigest;
              });
            }
          },
          onResetDemoSession: () {
            if (mounted) {
              setState(() {
                _themeMode = ThemeMode.system;
                _payAlerts = true;
                _marketUpdates = true;
                _negotiationReminders = false;
                _weeklyDigest = false;
              });
            }
            widget.onThemeModeChanged?.call(ThemeMode.system);
          },
          onOpenProfileDetail: () {
            Navigator.of(context).pop();
            _openProfileDetail();
          },
          onSignOut: () {
            Navigator.of(context).pop();
            _handleSignOut();
          },
        ),
      ),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  void _resetPreferences() {
    setState(() {
      _displayName = widget.userName;
      _email = widget.email;
      _anonymousSharing = false;
      _payAlerts = true;
      _preferredCurrency = 'INR';
      _themeMode = ThemeMode.system;
      _marketUpdates = true;
      _negotiationReminders = false;
      _weeklyDigest = false;
    });
    widget.onThemeModeChanged?.call(ThemeMode.system);
    _showSnackBar('Demo preferences reset to defaults.');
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

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentText = isDark ? AppColors.tealLight : AppColors.tealDark;

    final double previewAmount = MarketBenchmark.convert(
      1650000,
      'INR',
      _preferredCurrency,
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        key: const Key('profile-scroll'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Your demo profile',
              style: AppTypography.headlineSmall.copyWith(color: titleColor),
            ),
            AppSpacing.vGapXxs,
            Text(
              'Manage local preferences and session controls.',
              style: AppTypography.bodyMedium.copyWith(color: bodyColor),
            ),
            AppSpacing.vGapMd,

            // Identity card
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.tealSoft,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.teal.withValues(alpha: 0.35),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      ProfileScreen.initialsFor(_displayName),
                      style: AppTypography.titleLarge.copyWith(
                        color: accentText,
                      ),
                    ),
                  ),
                  AppSpacing.hGapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _displayName,
                          key: const Key('profile-name-text'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium.copyWith(
                            color: titleColor,
                          ),
                        ),
                        AppSpacing.vGapXxs,
                        Text(
                          _email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            color: bodyColor,
                          ),
                        ),
                        AppSpacing.vGapXs,
                        Text(
                          'Demo account A� Offline only',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSmall.copyWith(
                            color: accentText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            AppButton.outlined(
              key: const Key('profile-detail-button'),
              label: 'Edit demo profile',
              isExpanded: true,
              onPressed: _openProfileDetail,
            ),
            AppSpacing.vGapSm,
            AppButton.outlined(
              key: const Key('profile-settings-button'),
              label: 'Settings',
              icon: Icons.settings_outlined,
              isExpanded: true,
              onPressed: _openSettings,
            ),
            AppSpacing.vGapMd,

            // Preferences
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Preferences',
                    style: AppTypography.titleMedium.copyWith(
                      color: titleColor,
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    'Kept in memory for this demo session.',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapXs,
                  SwitchListTile(
                    key: const Key('profile-sharing-switch'),
                    value: _anonymousSharing,
                    onChanged: (bool value) {
                      setState(() => _anonymousSharing = value);
                    },
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      'Anonymous salary sharing',
                      style: AppTypography.bodyMedium.copyWith(
                        color: titleColor,
                      ),
                    ),
                    subtitle: Text(
                      'Demo toggle only A� nothing is uploaded',
                      style: AppTypography.bodySmall.copyWith(
                        color: bodyColor,
                      ),
                    ),
                  ),
                  Divider(
                    height: AppSpacing.md,
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  SwitchListTile(
                    key: const Key('profile-alerts-switch'),
                    value: _payAlerts,
                    onChanged: (bool value) {
                      setState(() => _payAlerts = value);
                    },
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      'Pay insights & alerts',
                      style: AppTypography.bodyMedium.copyWith(
                        color: titleColor,
                      ),
                    ),
                    subtitle: Text(
                      'Local reminders when sample bands shift',
                      style: AppTypography.bodySmall.copyWith(
                        color: bodyColor,
                      ),
                    ),
                  ),
                  AppSpacing.vGapMd,
                  KeyedSubtree(
                    key: const Key('profile-currency-dropdown'),
                    child: AppDropdownField<String>(
                      key: ValueKey<String>(
                        'profile-currency-$_preferredCurrency',
                      ),
                      label: 'Preferred currency',
                      initialValue: _preferredCurrency,
                      options: <AppDropdownOption<String>>[
                        for (final String code
                            in MarketBenchmark.supportedCurrencies)
                          AppDropdownOption<String>(
                            value: code,
                            label: code,
                          ),
                      ],
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() => _preferredCurrency = value);
                        }
                      },
                    ),
                  ),
                  AppSpacing.vGapXs,
                  Container(
                    key: const Key('profile-currency-preview'),
                    padding: AppSpacing.cardPaddingCompact,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.surfaceSubtle,
                      borderRadius: AppRadii.radiusMd,
                    ),
                    child: Text(
                      'Sample median preview: ${CurrencyFormatter.full(previewAmount.roundToDouble(), _preferredCurrency)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTypography.bodySmall.copyWith(color: titleColor),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Privacy card
            AppCard.accent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.shield_outlined,
                        size: AppSpacing.iconSm,
                        color: accentText,
                      ),
                      AppSpacing.hGapXs,
                      Expanded(
                        child: Text(
                          'Offline-first privacy',
                          style: AppTypography.titleMedium.copyWith(
                            color: titleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    'Benchmarks, comparisons and profile preferences in this demo stay on this device. No salary details are uploaded and no emails are sent.',
                    style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapMd,

            // Anonymous salary submission entry (M15)
            AppCard(
              key: const Key('profile-anonymous-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.volunteer_activism_outlined,
                        size: AppSpacing.iconSm,
                        color: accentText,
                      ),
                      AppSpacing.hGapXs,
                      Expanded(
                        child: Text(
                          'Contribute anonymously',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium.copyWith(
                            color: titleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    'Submit job role, experience, city, company size and salary '
                    'without your name, email or employer name. Stored in local '
                    'memory for this session only.',
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    '${_submissionStore.count} local ${_submissionStore.count == 1 ? 'entry' : 'entries'} in this session',
                    key: const Key('profile-anonymous-count'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: accentText,
                    ),
                  ),
                  AppSpacing.vGapSm,
                  AppButton.primary(
                    key: const Key('profile-anonymous-submit-button'),
                    label: 'Submit salary',
                    isExpanded: true,
                    onPressed: _openAnonymousSubmission,
                  ),
                ],
              ),
            ),
            AppSpacing.vGapLg,

            AppButton.outlined(
              key: const Key('profile-reset-button'),
              label: 'Reset defaults',
              isExpanded: true,
              onPressed: _resetPreferences,
            ),
            AppSpacing.vGapSm,
            AppButton.primary(
              key: const Key('profile-sign-out-button'),
              label: 'Sign out',
              icon: Icons.logout_rounded,
              isExpanded: true,
              onPressed: _handleSignOut,
            ),
            AppSpacing.vGapMd,
          ],
        ),
      ),
    );
  }
}
