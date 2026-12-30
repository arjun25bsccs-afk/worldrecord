import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../utils/auth_validators.dart';
import '../utils/currency_formatter.dart';
import '../utils/market_benchmark.dart';
import '../widgets/widgets.dart';

/// Session-local profile values synced back to the Profile tab on save.
class ProfileSessionSnapshot {
  const ProfileSessionSnapshot({
    required this.displayName,
    required this.email,
    required this.anonymousSharing,
    required this.payAlerts,
    required this.preferredCurrency,
  });

  final String displayName;
  final String email;
  final bool anonymousSharing;
  final bool payAlerts;
  final String preferredCurrency;
}

/// Detailed profile screen (M19).
///
/// A standalone demo profile page containing:
/// 1. Editable demonstration fields (display name, demo email, headline).
/// 2. Professional information (job role, city, experience, company size and
///    a local sample benchmark preview in the preferred currency).
/// 3. Account preferences (anonymous sharing, pay alerts, preferred currency).
/// 4. Profile summary (avatar, identity, professional line, preferences).
///
/// Offline-first: edits are held only in widget state for this demo session,
/// never uploaded or persisted to disk. Pass [embedded] as true to render
/// only the scrollable body inside an existing shell `Scaffold`; otherwise
/// renders its own `Scaffold` and [AppTopBar].
class ProfileDetailScreen extends StatefulWidget {
  const ProfileDetailScreen({
    super.key,
    this.scrollController,
    this.embedded = false,
    this.initialDisplayName = 'Arjun',
    this.initialEmail = 'demo@salaryscope.app',
    this.initialHeadline = 'Exploring fair pay with offline market data',
    this.initialRole = sampleFlutterRole,
    this.initialLocation = sampleBengaluru,
    this.initialExperience = sampleMidExperience,
    this.initialCompanySize = sampleLarge,
    this.initialAnonymousSharing = false,
    this.initialPayAlerts = true,
    this.initialPreferredCurrency = 'INR',
    this.onSave,
  });

  final ScrollController? scrollController;

  /// When true, omits the outer `Scaffold` and `AppTopBar` for embedding
  /// inside an existing shell scaffold.
  final bool embedded;

  final String initialDisplayName;
  final String initialEmail;
  final String initialHeadline;
  final JobRole initialRole;
  final Location initialLocation;
  final ExperienceRange initialExperience;
  final CompanySize initialCompanySize;
  final bool initialAnonymousSharing;
  final bool initialPayAlerts;
  final String initialPreferredCurrency;

  /// Called when `Save to demo session` is tapped with the current values.
  final ValueChanged<ProfileSessionSnapshot>? onSave;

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
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialDisplayName,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  late final TextEditingController _headlineController = TextEditingController(
    text: widget.initialHeadline,
  );

  late String _roleId;
  late String _locationId;
  late int _experienceMinYears;
  late String _sizeId;
  late bool _anonymousSharing;
  late bool _payAlerts;
  late String _preferredCurrency;

  @override
  void initState() {
    super.initState();
    _roleId = sampleJobRoles.any((JobRole r) => r.id == widget.initialRole.id)
        ? widget.initialRole.id
        : sampleJobRoles.first.id;
    _locationId =
        sampleLocations.any((Location l) => l.id == widget.initialLocation.id)
            ? widget.initialLocation.id
            : sampleLocations.first.id;
    _experienceMinYears = sampleExperienceRanges.any(
      (ExperienceRange e) => e.minYears == widget.initialExperience.minYears,
    )
        ? widget.initialExperience.minYears
        : sampleMidExperience.minYears;
    _sizeId = sampleCompanySizes.any(
      (CompanySize s) => s.id == widget.initialCompanySize.id,
    )
        ? widget.initialCompanySize.id
        : sampleLarge.id;
    _anonymousSharing = widget.initialAnonymousSharing;
    _payAlerts = widget.initialPayAlerts;
    _preferredCurrency = MarketBenchmark.supportedCurrencies
            .contains(widget.initialPreferredCurrency)
        ? widget.initialPreferredCurrency
        : 'INR';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _headlineController.dispose();
    super.dispose();
  }

  JobRole get _role => sampleJobRoles.firstWhere(
        (JobRole r) => r.id == _roleId,
        orElse: () => sampleJobRoles.first,
      );

  Location get _location => sampleLocations.firstWhere(
        (Location l) => l.id == _locationId,
        orElse: () => sampleBengaluru,
      );

  ExperienceRange get _experience => sampleExperienceRanges.firstWhere(
        (ExperienceRange e) => e.minYears == _experienceMinYears,
        orElse: () => sampleMidExperience,
      );

  CompanySize get _companySize => sampleCompanySizes.firstWhere(
        (CompanySize s) => s.id == _sizeId,
        orElse: () => sampleLarge,
      );

  String get _displayName {
    final String value = _nameController.text.trim();
    return value.isEmpty ? 'Demo member' : value;
  }

  String get _email {
    final String value = _emailController.text.trim();
    return value.isEmpty ? widget.initialEmail : value;
  }

  String get _headline {
    final String value = _headlineController.text.trim();
    return value.isEmpty ? 'Demo profile' : value;
  }

  double get _previewMedian {
    final SalaryRange native = MarketBenchmark.rangeFor(
      role: _role,
      location: _location,
      experience: _experience,
      companySize: _companySize,
    );
    return MarketBenchmark.convert(
      native.median,
      native.currency,
      _preferredCurrency,
    ).roundToDouble();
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

  void _handleSave() {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      _showSnackBar('Fix the highlighted fields before saving.');
      return;
    }
    widget.onSave?.call(
      ProfileSessionSnapshot(
        displayName: _displayName,
        email: _email,
        anonymousSharing: _anonymousSharing,
        payAlerts: _payAlerts,
        preferredCurrency: _preferredCurrency,
      ),
    );
    _showSnackBar(
      widget.onSave != null
          ? 'Demo profile saved to this session.'
          : 'Demo profile kept in memory for this session.',
    );
  }

  void _resetDefaults() {
    setState(() {
      _nameController.text = widget.initialDisplayName;
      _emailController.text = widget.initialEmail;
      _headlineController.text = widget.initialHeadline;
      _roleId = widget.initialRole.id;
      _locationId = widget.initialLocation.id;
      _experienceMinYears = widget.initialExperience.minYears;
      _sizeId = widget.initialCompanySize.id;
      _anonymousSharing = widget.initialAnonymousSharing;
      _payAlerts = widget.initialPayAlerts;
      _preferredCurrency = MarketBenchmark.supportedCurrencies
              .contains(widget.initialPreferredCurrency)
          ? widget.initialPreferredCurrency
          : 'INR';
    });
    _showSnackBar('Demo profile reset to defaults.');
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = SafeArea(
      top: false,
      child: _buildBody(context),
    );
    if (widget.embedded) return body;

    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final bool compactKeyboard =
        keyboardInset > 0 && MediaQuery.sizeOf(context).height < 450;

    return Scaffold(
      appBar: compactKeyboard
          ? null
          : const AppTopBar(
              title: 'Profile details',
              subtitle: 'Editable demo fields and summary',
            ),
      body: body,
    );
  }

  Widget _buildBody(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return SingleChildScrollView(
      controller: widget.scrollController,
      key: const Key('profile-detail-scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildEditableFieldsCard(
              titleColor: titleColor, bodyColor: bodyColor),
          AppSpacing.vGapMd,
          _buildProfessionalInfoCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
          ),
          AppSpacing.vGapMd,
          _buildAccountPreferencesCard(
            titleColor: titleColor,
            bodyColor: bodyColor,
            isDark: isDark,
          ),
          AppSpacing.vGapMd,
          _buildProfileSummaryCard(),
          AppSpacing.vGapMd,
          AppButton.primary(
            key: const Key('profile-detail-save-button'),
            label: 'Save to demo session',
            isExpanded: true,
            onPressed: _handleSave,
          ),
          AppSpacing.vGapSm,
          AppButton.outlined(
            key: const Key('profile-detail-reset-button'),
            label: 'Reset defaults',
            isExpanded: true,
            onPressed: _resetDefaults,
          ),
          AppSpacing.vGapMd,
        ],
      ),
    );
  }

  Widget _buildEditableFieldsCard({
    required Color titleColor,
    required Color bodyColor,
  }) {
    return AppCard(
      key: const Key('profile-detail-fields-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Editable demo fields',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Change these to preview your profile. Kept in memory only.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppTextField(
                  key: const Key('profile-detail-name-field'),
                  controller: _nameController,
                  label: 'Display name',
                  textCapitalization: TextCapitalization.words,
                  validator: AuthValidators.fullName,
                  onChanged: (_) => setState(() {}),
                ),
                AppSpacing.vGapSm,
                AppTextField(
                  key: const Key('profile-detail-email-field'),
                  controller: _emailController,
                  label: 'Demo email',
                  keyboardType: TextInputType.emailAddress,
                  validator: AuthValidators.email,
                  onChanged: (_) => setState(() {}),
                ),
                AppSpacing.vGapSm,
                AppTextField(
                  key: const Key('profile-detail-headline-field'),
                  controller: _headlineController,
                  label: 'Profile headline',
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalInfoCard({
    required Color titleColor,
    required Color bodyColor,
  }) {
    return AppCard(
      key: const Key('profile-detail-professional-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Professional information',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Illustrative segments used for the local sample median.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: const Key('profile-detail-role-dropdown'),
            child: AppDropdownField<String>(
              key: ValueKey<String>('profile-detail-role-$_roleId'),
              label: 'Job role',
              initialValue: _roleId,
              options: <AppDropdownOption<String>>[
                for (final JobRole role in sampleJobRoles)
                  AppDropdownOption<String>(value: role.id, label: role.title),
              ],
              onChanged: (String? value) {
                if (value != null) setState(() => _roleId = value);
              },
            ),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: const Key('profile-detail-city-dropdown'),
            child: AppDropdownField<String>(
              key: ValueKey<String>('profile-detail-city-$_locationId'),
              label: 'City',
              initialValue: _locationId,
              options: <AppDropdownOption<String>>[
                for (final Location location in sampleLocations)
                  AppDropdownOption<String>(
                    value: location.id,
                    label: location.city,
                  ),
              ],
              onChanged: (String? value) {
                if (value != null) setState(() => _locationId = value);
              },
            ),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: const Key('profile-detail-experience-dropdown'),
            child: AppDropdownField<int>(
              key: ValueKey<String>('profile-detail-exp-$_experienceMinYears'),
              label: 'Experience',
              initialValue: _experienceMinYears,
              options: <AppDropdownOption<int>>[
                for (final ExperienceRange range in sampleExperienceRanges)
                  AppDropdownOption<int>(
                    value: range.minYears,
                    label: range.displayName,
                  ),
              ],
              onChanged: (int? value) {
                if (value != null) {
                  setState(() => _experienceMinYears = value);
                }
              },
            ),
          ),
          AppSpacing.vGapSm,
          KeyedSubtree(
            key: const Key('profile-detail-size-dropdown'),
            child: AppDropdownField<String>(
              key: ValueKey<String>('profile-detail-size-$_sizeId'),
              label: 'Company size',
              initialValue: _sizeId,
              options: <AppDropdownOption<String>>[
                for (final CompanySize size in sampleCompanySizes)
                  AppDropdownOption<String>(value: size.id, label: size.label),
              ],
              onChanged: (String? value) {
                if (value != null) setState(() => _sizeId = value);
              },
            ),
          ),
          AppSpacing.vGapSm,
          Container(
            key: const Key('profile-detail-median-preview'),
            padding: AppSpacing.cardPaddingCompact,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.surfaceSubtle,
              borderRadius: AppRadii.radiusMd,
            ),
            child: Text(
              'Sample median preview: ${CurrencyFormatter.full(_previewMedian, _preferredCurrency)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(color: titleColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountPreferencesCard({
    required Color titleColor,
    required Color bodyColor,
    required bool isDark,
  }) {
    return AppCard(
      key: const Key('profile-detail-preferences-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Account preferences',
            style: AppTypography.titleMedium.copyWith(color: titleColor),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Demo settings · nothing leaves this device.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXs,
          SwitchListTile(
            key: const Key('profile-detail-sharing-switch'),
            value: _anonymousSharing,
            onChanged: (bool value) {
              setState(() => _anonymousSharing = value);
            },
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              'Anonymous salary sharing',
              style: AppTypography.bodyMedium.copyWith(color: titleColor),
            ),
            subtitle: Text(
              'Demo toggle only · nothing is uploaded',
              style: AppTypography.bodySmall.copyWith(color: bodyColor),
            ),
          ),
          Divider(
            height: AppSpacing.md,
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
          SwitchListTile(
            key: const Key('profile-detail-alerts-switch'),
            value: _payAlerts,
            onChanged: (bool value) {
              setState(() => _payAlerts = value);
            },
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              'Pay insights & alerts',
              style: AppTypography.bodyMedium.copyWith(color: titleColor),
            ),
            subtitle: Text(
              'Local reminders when sample bands shift',
              style: AppTypography.bodySmall.copyWith(color: bodyColor),
            ),
          ),
          AppSpacing.vGapMd,
          KeyedSubtree(
            key: const Key('profile-detail-currency-dropdown'),
            child: AppDropdownField<String>(
              key: ValueKey<String>(
                'profile-detail-currency-$_preferredCurrency',
              ),
              label: 'Preferred currency',
              initialValue: _preferredCurrency,
              options: <AppDropdownOption<String>>[
                for (final String code in MarketBenchmark.supportedCurrencies)
                  AppDropdownOption<String>(value: code, label: code),
              ],
              onChanged: (String? value) {
                if (value != null) setState(() => _preferredCurrency = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSummaryCard() {
    return AppCard.hero(
      key: const Key('profile-detail-summary-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Profile summary',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          AppSpacing.vGapSm,
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.tealLight.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.tealLight.withValues(alpha: 0.4),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  ProfileDetailScreen.initialsFor(_displayName),
                  key: const Key('profile-detail-summary-initials'),
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.tealLight,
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
                      key: const Key('profile-detail-summary-name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    AppSpacing.vGapXxs,
                    Text(
                      _email,
                      key: const Key('profile-detail-summary-email'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondaryOnDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGapSm,
          Text(
            _headline,
            key: const Key('profile-detail-summary-headline'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          AppSpacing.vGapSm,
          Divider(
            height: AppSpacing.md,
            color: AppColors.white.withValues(alpha: 0.16),
          ),
          Text(
            '${_role.title} · ${_location.city} · ${_experience.displayName} · '
            '${_companySize.label}',
            key: const Key('profile-detail-summary-professional'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: AppColors.tealLight),
          ),
          AppSpacing.vGapXxs,
          Text(
            'Currency $_preferredCurrency · '
            'Anonymous sharing ${_anonymousSharing ? 'On' : 'Off'} · '
            'Pay alerts ${_payAlerts ? 'On' : 'Off'}',
            key: const Key('profile-detail-summary-preferences'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryOnDark,
            ),
          ),
          AppSpacing.vGapXs,
          Text(
            'Demo account · Offline only',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.tealLight,
            ),
          ),
        ],
      ),
    );
  }
}
