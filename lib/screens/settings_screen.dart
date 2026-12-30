import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Session-local settings values emitted when the user taps Save.
class SettingsSessionSnapshot {
  const SettingsSessionSnapshot({
    required this.themeMode,
    required this.payAlerts,
    required this.marketUpdates,
    required this.negotiationReminders,
    required this.weeklyDigest,
  });

  final ThemeMode themeMode;
  final bool payAlerts;
  final bool marketUpdates;
  final bool negotiationReminders;
  final bool weeklyDigest;
}

/// Settings screen (M20).
///
/// Frontend-only settings UI for:
/// 1. Theme preferences (system / light / dark).
/// 2. Notification preferences (local demo toggles).
/// 3. Privacy information (offline-first explanation).
/// 4. Account options (profile shortcut, reset demo settings, sign out).
///
/// All values are session-local and in memory only. Theme mode changes are also
/// emitted via [onThemeModeChanged] so the app can apply them live.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.scrollController,
    this.embedded = false,
    this.initialThemeMode = ThemeMode.system,
    this.initialPayAlerts = true,
    this.initialMarketUpdates = true,
    this.initialNegotiationReminders = false,
    this.initialWeeklyDigest = false,
    this.onThemeModeChanged,
    this.onSave,
    this.onOpenProfileDetail,
    this.onSignOut,
    this.onResetDemoSession,
  });

  final ScrollController? scrollController;

  /// When true, omits the outer `Scaffold` and `AppTopBar`.
  final bool embedded;

  final ThemeMode initialThemeMode;
  final bool initialPayAlerts;
  final bool initialMarketUpdates;
  final bool initialNegotiationReminders;
  final bool initialWeeklyDigest;

  /// Called immediately when the user picks a theme mode so the app can apply
  /// it live. Frontend-only; no persistence.
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  /// Called when Save is tapped.
  final ValueChanged<SettingsSessionSnapshot>? onSave;

  /// Optional shortcut to the profile editor.
  final VoidCallback? onOpenProfileDetail;

  /// Optional sign-out handler.
  final VoidCallback? onSignOut;

  /// Optional handler after "Reset demo settings" is confirmed/applied.
  final VoidCallback? onResetDemoSession;

  static String themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  static String themeModeDescription(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Follow your device appearance';
      case ThemeMode.light:
        return 'Navy and teal on a white surface';
      case ThemeMode.dark:
        return 'Navy surfaces with teal accents';
    }
  }

  static IconData themeModeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
    }
  }

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeMode _themeMode;
  late bool _payAlerts;
  late bool _marketUpdates;
  late bool _negotiationReminders;
  late bool _weeklyDigest;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
    _payAlerts = widget.initialPayAlerts;
    _marketUpdates = widget.initialMarketUpdates;
    _negotiationReminders = widget.initialNegotiationReminders;
    _weeklyDigest = widget.initialWeeklyDigest;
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

  void _setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
    widget.onThemeModeChanged?.call(mode);
  }

  void _handleSave() {
    widget.onSave?.call(
      SettingsSessionSnapshot(
        themeMode: _themeMode,
        payAlerts: _payAlerts,
        marketUpdates: _marketUpdates,
        negotiationReminders: _negotiationReminders,
        weeklyDigest: _weeklyDigest,
      ),
    );
    _showSnackBar('Settings saved for this demo session.');
  }

  void _handleReset() {
    setState(() {
      _themeMode = ThemeMode.system;
      _payAlerts = true;
      _marketUpdates = true;
      _negotiationReminders = false;
      _weeklyDigest = false;
    });
    widget.onThemeModeChanged?.call(ThemeMode.system);
    widget.onResetDemoSession?.call();
    _showSnackBar('Demo settings reset to defaults.');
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

  void _handleOpenProfile() {
    if (widget.onOpenProfileDetail != null) {
      widget.onOpenProfileDetail!();
      return;
    }
    _showSnackBar('Open profile from the Profile tab.');
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = SafeArea(top: false, child: _buildBody(context));
    if (widget.embedded) return body;
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Settings',
        subtitle: 'Theme, notifications & privacy',
      ),
      body: body,
    );
  }

  Widget _buildBody(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;
    final Color accentText = isDark ? AppColors.tealLight : AppColors.tealDark;
    final Color lineColor = isDark ? AppColors.darkBorder : AppColors.border;

    return SingleChildScrollView(
      controller: widget.scrollController,
      key: const Key('settings-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildThemeCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            lineColor: lineColor,
            isDark: isDark,
          ),
          AppSpacing.vGapMd,
          _buildNotificationsCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
            lineColor: lineColor,
          ),
          AppSpacing.vGapMd,
          _buildPrivacyCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
          ),
          AppSpacing.vGapMd,
          _buildAccountOptionsCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            lineColor: lineColor,
            isDark: isDark,
          ),
          AppSpacing.vGapMd,
          AppButton.primary(
            key: const Key('settings-save-button'),
            label: 'Save settings',
            isExpanded: true,
            onPressed: _handleSave,
          ),
          AppSpacing.vGapSm,
          AppButton.outlined(
            key: const Key('settings-reset-button'),
            label: 'Reset demo settings',
            isExpanded: true,
            onPressed: _handleReset,
          ),
          AppSpacing.vGapMd,
        ],
      ),
    );
  }

  Widget _buildThemeCard({
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
    required Color lineColor,
    required bool isDark,
  }) {
    return AppCard(
      key: const Key('settings-theme-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Theme preferences',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Choose how Salary Scope looks. Applied locally for this session.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          for (int i = 0; i < ThemeMode.values.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: lineColor),
            _ThemeModeOptionTile(
              key: Key('settings-theme-${ThemeMode.values[i].name}'),
              mode: ThemeMode.values[i],
              selected: _themeMode == ThemeMode.values[i],
              titleColor: titleColor,
              bodyColor: bodyColor,
              accentText: accentText,
              isDark: isDark,
              onTap: () => _setThemeMode(ThemeMode.values[i]),
            ),
          ],
          AppSpacing.vGapSm,
          Container(
            key: const Key('settings-theme-summary'),
            padding: AppSpacing.cardPaddingCompact,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.surfaceSubtle,
              borderRadius: AppRadii.radiusMd,
              border: Border.all(color: lineColor),
            ),
            child: Text(
              'Active theme: ${SettingsScreen.themeModeLabel(_themeMode)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(color: titleColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCard({
    required Color titleColor,
    required Color bodyColor,
    required Color lineColor,
  }) {
    return AppCard(
      key: const Key('settings-notifications-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Notification preferences',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Demo toggles only. No push notifications or emails are sent.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXs,
          _buildSwitch(
            tileKey: const Key('settings-pay-alerts-switch'),
            title: 'Pay insights & alerts',
            subtitle: 'Local reminders when sample bands shift',
            value: _payAlerts,
            onChanged: (bool value) => setState(() => _payAlerts = value),
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
          Divider(height: AppSpacing.md, color: lineColor),
          _buildSwitch(
            tileKey: const Key('settings-market-updates-switch'),
            title: 'Market updates',
            subtitle: 'Highlights when sample market ranges change',
            value: _marketUpdates,
            onChanged: (bool value) => setState(() => _marketUpdates = value),
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
          Divider(height: AppSpacing.md, color: lineColor),
          _buildSwitch(
            tileKey: const Key('settings-negotiation-reminders-switch'),
            title: 'Negotiation reminders',
            subtitle: 'Practice prompts before offer conversations',
            value: _negotiationReminders,
            onChanged: (bool value) =>
                setState(() => _negotiationReminders = value),
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
          Divider(height: AppSpacing.md, color: lineColor),
          _buildSwitch(
            tileKey: const Key('settings-weekly-digest-switch'),
            title: 'Weekly digest',
            subtitle: 'A local summary of your saved demo insights',
            value: _weeklyDigest,
            onChanged: (bool value) => setState(() => _weeklyDigest = value),
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch({
    required Key tileKey,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color titleColor,
    required Color bodyColor,
  }) {
    return SwitchListTile(
      key: tileKey,
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(color: titleColor),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.bodySmall.copyWith(color: bodyColor),
      ),
    );
  }

  Widget _buildPrivacyCard({
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
  }) {
    return AppCard.accent(
      key: const Key('settings-privacy-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.shield_outlined,
                  size: AppSpacing.iconSm, color: accentText),
              AppSpacing.hGapXs,
              Expanded(
                child: Text(
                  'Privacy information',
                  style: AppTypography.titleMedium.copyWith(color: titleColor),
                ),
              ),
            ],
          ),
          AppSpacing.vGapSm,
          _privacyBullet(
            icon: Icons.phone_android_rounded,
            title: 'Stored on this device',
            body:
                'Benchmarks, comparisons, profile edits and settings in this demo stay in local app memory for this session.',
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            key: const Key('settings-privacy-local'),
          ),
          AppSpacing.vGapSm,
          _privacyBullet(
            icon: Icons.cloud_off_rounded,
            title: 'No uploads or tracking',
            body:
                'No salary details, personal details or preferences are uploaded, synced, or sent to a server.',
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            key: const Key('settings-privacy-no-upload'),
          ),
          AppSpacing.vGapSm,
          _privacyBullet(
            icon: Icons.visibility_off_outlined,
            title: 'Anonymous by design',
            body:
                'Anonymous submissions do not ask for your name, email, employer name, or free-text notes.',
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            key: const Key('settings-privacy-anonymous'),
          ),
        ],
      ),
    );
  }

  Widget _privacyBullet({
    required IconData icon,
    required String title,
    required String body,
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
    required Key key,
  }) {
    return Row(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: accentText),
        ),
        AppSpacing.hGapSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTypography.labelLarge.copyWith(color: titleColor),
              ),
              AppSpacing.vGapXxs,
              Text(
                body,
                style: AppTypography.bodySmall.copyWith(color: bodyColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccountOptionsCard({
    required Color titleColor,
    required Color bodyColor,
    required Color accentText,
    required Color lineColor,
    required bool isDark,
  }) {
    return AppCard(
      key: const Key('settings-account-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Account options',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Demo account controls. No real account or network action is performed.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          _AccountOptionTile(
            key: const Key('settings-open-profile-option'),
            icon: Icons.person_outline_rounded,
            title: 'Edit demo profile',
            subtitle: 'Update your local profile details and preferences',
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            isDark: isDark,
            onTap: _handleOpenProfile,
          ),
          Divider(height: AppSpacing.md, color: lineColor),
          _AccountOptionTile(
            key: const Key('settings-reset-option'),
            icon: Icons.restart_alt_rounded,
            title: 'Reset demo settings',
            subtitle: 'Restore theme and notification defaults',
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            isDark: isDark,
            onTap: _handleReset,
          ),
          Divider(height: AppSpacing.md, color: lineColor),
          _AccountOptionTile(
            key: const Key('settings-sign-out-option'),
            icon: Icons.logout_rounded,
            title: 'Sign out',
            subtitle: 'Leave this demo session',
            titleColor: titleColor,
            bodyColor: bodyColor,
            accentText: accentText,
            isDark: isDark,
            onTap: _handleSignOut,
            danger: true,
          ),
          AppSpacing.vGapSm,
          Container(
            key: const Key('settings-account-summary'),
            padding: AppSpacing.cardPaddingCompact,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.surfaceSubtle,
              borderRadius: AppRadii.radiusMd,
            ),
            child: Text(
              'Demo account • Offline only • No real sign-in required',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(color: bodyColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeOptionTile extends StatelessWidget {
  const _ThemeModeOptionTile({
    super.key,
    required this.mode,
    required this.selected,
    required this.titleColor,
    required this.bodyColor,
    required this.accentText,
    required this.isDark,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final Color titleColor;
  final Color bodyColor;
  final Color accentText;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = selected
        ? AppColors.teal
        : (isDark ? AppColors.darkBorder : AppColors.border);
    final Color fillColor = selected
        ? (isDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft)
        : Colors.transparent;

    return Semantics(
      selected: selected,
      button: true,
      label: '${SettingsScreen.themeModeLabel(mode)} theme',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radiusMd,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: AppRadii.radiusMd,
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                SettingsScreen.themeModeIcon(mode),
                size: AppSpacing.iconSm,
                color: selected ? accentText : bodyColor,
              ),
              AppSpacing.hGapSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      SettingsScreen.themeModeLabel(mode),
                      style: AppTypography.labelLarge.copyWith(
                        color: selected ? accentText : titleColor,
                      ),
                    ),
                    AppSpacing.vGapXxs,
                    Text(
                      SettingsScreen.themeModeDescription(mode),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(color: bodyColor),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGapSm,
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? accentText : bodyColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountOptionTile extends StatelessWidget {
  const _AccountOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.titleColor,
    required this.bodyColor,
    required this.accentText,
    required this.isDark,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color titleColor;
  final Color bodyColor;
  final Color accentText;
  final bool isDark;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = danger ? AppColors.error : accentText;
    final Color bg = danger
        ? (isDark ? const Color(0xFF3A1C22) : AppColors.errorSoft)
        : (isDark ? AppColors.darkSurfaceElevated : AppColors.surfaceSubtle);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.radiusMd,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadii.radiusMd,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: iconColor),
            AppSpacing.hGapSm,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLarge.copyWith(color: titleColor),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(color: bodyColor),
                  ),
                ],
              ),
            ),
            AppSpacing.hGapXs,
            Icon(Icons.chevron_right_rounded, color: bodyColor, size: 20),
          ],
        ),
      ),
    );
  }
}
