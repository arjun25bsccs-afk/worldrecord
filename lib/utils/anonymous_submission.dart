import '../models/models.dart';
import '../models/parsing.dart';
import 'benchmark_form_validators.dart';
import 'market_benchmark.dart';

/// Pure validation rules for the M15 anonymous salary submission form.
///
/// Kept free of Flutter widget state (like `BenchmarkFormValidators`) so the
/// screen, local store and unit tests enforce identical rules offline with no
/// backend calls. Reuses `BenchmarkFormValidators` for shared field rules so
/// salary bounds and messages never drift from the benchmark form.
abstract final class AnonymousSubmissionValidators {
  /// Pay periods offered on the anonymous submission form.
  static const List<SalaryPeriod> supportedPeriods = <SalaryPeriod>[
    SalaryPeriod.yearly,
    SalaryPeriod.monthly,
  ];

  static const String currencyRequiredMessage = 'Select a currency';
  static const String currencyUnsupportedMessage =
      'Currency must be INR, USD or GBP';
  static const String periodRequiredMessage = 'Select a pay period';
  static const String periodUnsupportedMessage =
      'Pay period must be annual or monthly';
  static const String bonusInvalidMessage = 'Enter a valid bonus amount';
  static const String bonusNegativeMessage = 'Bonus cannot be negative';
  static const String bonusTooLargeMessage =
      'Bonus must be below 1,000,000,000';

  static String? jobRole(String? value) =>
      BenchmarkFormValidators.jobRole(value);

  static String? city(String? value) => BenchmarkFormValidators.city(value);

  static String? experience(int? value) =>
      BenchmarkFormValidators.experience(value);

  static String? companySize(String? value) =>
      BenchmarkFormValidators.companySize(value);

  static String? currency(String? value) {
    if (value == null || value.trim().isEmpty) return currencyRequiredMessage;
    final String normalized = value.trim().toUpperCase();
    if (!MarketBenchmark.supportedCurrencies.contains(normalized)) {
      return currencyUnsupportedMessage;
    }
    return null;
  }

  static String? period(SalaryPeriod? value) {
    if (value == null) return periodRequiredMessage;
    if (!supportedPeriods.contains(value)) return periodUnsupportedMessage;
    return null;
  }

  /// Base salary in the selected currency and pay period: required, numeric
  /// (comma separators tolerated), positive and below
  /// `BenchmarkFormValidators.maxSalaryAmount` (1,000,000,000).
  static String? salary(String? value) =>
      BenchmarkFormValidators.currentSalary(value);

  /// Optional bonus: blank is valid (treated as 0); otherwise numeric, >= 0 and
  /// below `BenchmarkFormValidators.maxSalaryAmount`.
  static String? bonus(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final double? parsed = BenchmarkFormValidators.parseSalary(value);
    if (parsed == null || !parsed.isFinite) return bonusInvalidMessage;
    if (parsed < 0) return bonusNegativeMessage;
    if (parsed >= BenchmarkFormValidators.maxSalaryAmount) {
      return bonusTooLargeMessage;
    }
    return null;
  }

  static bool isValidSalary(String? value) => salary(value) == null;

  static bool isValidBonus(String? value) => bonus(value) == null;

  /// Multiplier converting an amount in [period] units to annual units.
  static double annualMultiplier(SalaryPeriod period) {
    switch (period) {
      case SalaryPeriod.yearly:
        return 1.0;
      case SalaryPeriod.monthly:
        return 12.0;
      case SalaryPeriod.hourly:
        return 2080.0;
    }
  }

  static double toAnnualAmount(double amount, SalaryPeriod period) =>
      amount * annualMultiplier(period);

  /// Full pure cross-field check used by `AnonymousSalarySubmission.isValid`
  /// and defensive store checks.
  static bool areFieldsValid({
    required JobRole? role,
    required Location? location,
    required ExperienceRange? experienceRange,
    required CompanySize? companySizeValue,
    required String? baseSalaryText,
    String? bonusText,
    required String? currencyCode,
    required SalaryPeriod? periodValue,
  }) {
    return jobRole(role?.id) == null &&
        city(location?.id) == null &&
        experienceRange != null &&
        experienceRange.isValid &&
        experience(experienceRange.minYears) == null &&
        companySize(companySizeValue?.id) == null &&
        currency(currencyCode) == null &&
        period(periodValue) == null &&
        salary(baseSalaryText) == null &&
        bonus(bonusText) == null;
  }
}

/// One anonymous salary submission stored locally for demonstration purposes.
///
/// By construction there are NO personally identifying fields (no name, email,
/// phone number, free-text note or employer/company name) — only coarse
/// segment bands (`role`, `experience`, `location` city, `companySize`) and pay
/// figures in [currency] per [period].
class AnonymousSalarySubmission {
  const AnonymousSalarySubmission({
    required this.id,
    required this.role,
    required this.location,
    required this.experience,
    required this.companySize,
    required this.baseSalary,
    this.bonus = 0.0,
    this.currency = 'INR',
    this.period = SalaryPeriod.yearly,
    required this.recordedAt,
  });

  final String id;
  final JobRole role;
  final Location location;
  final ExperienceRange experience;
  final CompanySize companySize;

  /// Base salary per [period] in [currency].
  final double baseSalary;

  /// Bonus per [period] in [currency] (0 when not supplied).
  final double bonus;

  final String currency;
  final SalaryPeriod period;
  final DateTime recordedAt;

  /// Always true: submissions are kept in device-local memory only and are
  /// never uploaded, synced or emailed.
  bool get isLocalOnly => true;

  double get periodMultiplier =>
      AnonymousSubmissionValidators.annualMultiplier(period);

  double get annualBaseSalary =>
      AnonymousSubmissionValidators.toAnnualAmount(baseSalary, period);

  double get annualBonus =>
      AnonymousSubmissionValidators.toAnnualAmount(bonus, period);

  /// Combined base + bonus for one [period] in [currency].
  double get totalCompensation => baseSalary + bonus;

  /// Combined base + bonus annualized in [currency].
  double get annualTotalCompensation => annualBaseSalary + annualBonus;

  String get periodShortLabel =>
      period == SalaryPeriod.monthly ? 'month' : 'year';

  bool get isValid => AnonymousSubmissionValidators.areFieldsValid(
        role: role,
        location: location,
        experienceRange: experience,
        companySizeValue: companySize,
        baseSalaryText: baseSalary.toString(),
        bonusText: bonus.toString(),
        currencyCode: currency,
        periodValue: period,
      );

  /// Converts to the canonical annual [SalaryEntry] model for reuse with
  /// existing benchmark helpers (`MarketBenchmark.resultFor`, etc.).
  SalaryEntry toSalaryEntry() {
    return SalaryEntry(
      id: id,
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
      baseSalary: annualBaseSalary,
      bonus: annualBonus,
      equity: 0.0,
      currency: currency,
      period: SalaryPeriod.yearly,
      notes: 'Anonymous local demonstration entry (no personal data).',
      recordedAt: recordedAt,
    );
  }

  AnonymousSalarySubmission copyWith({
    String? id,
    JobRole? role,
    Location? location,
    ExperienceRange? experience,
    CompanySize? companySize,
    double? baseSalary,
    double? bonus,
    String? currency,
    SalaryPeriod? period,
    DateTime? recordedAt,
  }) {
    return AnonymousSalarySubmission(
      id: id ?? this.id,
      role: role ?? this.role,
      location: location ?? this.location,
      experience: experience ?? this.experience,
      companySize: companySize ?? this.companySize,
      baseSalary: baseSalary ?? this.baseSalary,
      bonus: bonus ?? this.bonus,
      currency: currency ?? this.currency,
      period: period ?? this.period,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'role': role.toJson(),
        'location': location.toJson(),
        'experience': experience.toJson(),
        'companySize': companySize.toJson(),
        'baseSalary': baseSalary,
        'bonus': bonus,
        'currency': currency,
        'period': period.toJson(),
        'recordedAt': recordedAt.toIso8601String(),
      };

  factory AnonymousSalarySubmission.fromJson(Map<String, dynamic>? json) {
    final Map<String, dynamic> data = parseMap(json);
    return AnonymousSalarySubmission(
      id: parseString(data['id']),
      role: JobRole.fromJson(parseMap(data['role'])),
      location: Location.fromJson(parseMap(data['location'])),
      experience: ExperienceRange.fromJson(parseMap(data['experience'])),
      companySize: CompanySize.fromJson(parseMap(data['companySize'])),
      baseSalary: parseDouble(data['baseSalary']).clamp(0.0, 1e12).toDouble(),
      bonus: parseDouble(data['bonus']).clamp(0.0, 1e12).toDouble(),
      currency: parseString(data['currency'], 'INR').toUpperCase(),
      period: SalaryPeriod.fromJson(data['period']),
      recordedAt: parseDateTime(data['recordedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnonymousSalarySubmission &&
          id == other.id &&
          role == other.role &&
          location == other.location &&
          experience == other.experience &&
          companySize == other.companySize &&
          baseSalary == other.baseSalary &&
          bonus == other.bonus &&
          currency == other.currency &&
          period == other.period &&
          recordedAt == other.recordedAt;

  @override
  int get hashCode => Object.hash(
        id,
        role,
        location,
        experience,
        companySize,
        baseSalary,
        bonus,
        currency,
        period,
        recordedAt,
      );

  @override
  String toString() =>
      'AnonymousSalarySubmission($id, ${role.title}, ${location.city}, '
      '$currency ${totalCompensation.toStringAsFixed(0)}/${period.value})';
}

/// Session-local, in-memory store for anonymous demonstration submissions.
///
/// Offline-first by construction: there is no HTTP client, no analytics SDK,
/// no cloud sync and no persistence outside app memory — entries live only in
/// this Dart object and disappear when it is cleared or garbage collected.
class AnonymousSubmissionStore {
  AnonymousSubmissionStore({
    List<AnonymousSalarySubmission>? initialEntries,
    DateTime Function()? clock,
  })  : _entries = List<AnonymousSalarySubmission>.of(
          initialEntries ?? const <AnonymousSalarySubmission>[],
        ),
        _clock = clock ?? DateTime.now {
    _nextSequence = _entries.length;
  }

  final List<AnonymousSalarySubmission> _entries;
  final DateTime Function() _clock;
  int _nextSequence = 0;

  /// Unmodifiable snapshot of entries, newest first.
  List<AnonymousSalarySubmission> get entries =>
      List<AnonymousSalarySubmission>.unmodifiable(_entries);

  int get count => _entries.length;
  bool get isEmpty => _entries.isEmpty;
  bool get isNotEmpty => _entries.isNotEmpty;

  /// Validates and appends a new local-only submission (newest first).
  ///
  /// Throws [ArgumentError] if any field fails
  /// `AnonymousSubmissionValidators` so invalid data can never enter local
  /// storage even when the store is called outside widget validation.
  AnonymousSalarySubmission addSubmission({
    required JobRole role,
    required Location location,
    required ExperienceRange experience,
    required CompanySize companySize,
    required double baseSalary,
    double bonus = 0.0,
    required String currencyCode,
    SalaryPeriod period = SalaryPeriod.yearly,
    String? id,
  }) {
    if (!baseSalary.isFinite || !bonus.isFinite) {
      throw ArgumentError('Salary and bonus must be finite numbers.');
    }
    final bool valid = AnonymousSubmissionValidators.areFieldsValid(
      role: role,
      location: location,
      experienceRange: experience,
      companySizeValue: companySize,
      baseSalaryText: baseSalary.toString(),
      bonusText: bonus.toString(),
      currencyCode: currencyCode,
      periodValue: period,
    );
    if (!valid) {
      throw ArgumentError(
        'Anonymous submission fields failed validation: '
        'role=${AnonymousSubmissionValidators.jobRole(role.id)}, '
        'city=${AnonymousSubmissionValidators.city(location.id)}, '
        'experience=${AnonymousSubmissionValidators.experience(experience.minYears)}, '
        'size=${AnonymousSubmissionValidators.companySize(companySize.id)}, '
        'salary=${AnonymousSubmissionValidators.salary(baseSalary.toString())}, '
        'bonus=${AnonymousSubmissionValidators.bonus(bonus.toString())}, '
        'currency=${AnonymousSubmissionValidators.currency(currencyCode)}, '
        'period=${AnonymousSubmissionValidators.period(period)}',
      );
    }

    String resolvedId = (id ?? '').trim();
    if (resolvedId.isEmpty ||
        _entries.any((AnonymousSalarySubmission e) => e.id == resolvedId)) {
      do {
        _nextSequence++;
        resolvedId = 'anon-local-$_nextSequence';
      } while (
          _entries.any((AnonymousSalarySubmission e) => e.id == resolvedId));
    }

    final AnonymousSalarySubmission entry = AnonymousSalarySubmission(
      id: resolvedId,
      role: role,
      location: location,
      experience: experience,
      companySize: companySize,
      baseSalary: baseSalary,
      bonus: bonus,
      currency: currencyCode.trim().toUpperCase(),
      period: period,
      recordedAt: _clock(),
    );
    _entries.insert(0, entry);
    return entry;
  }

  /// Removes the entry with [id] and returns whether one was removed.
  bool removeById(String id) {
    final int index = _entries.indexWhere(
      (AnonymousSalarySubmission e) => e.id == id,
    );
    if (index == -1) return false;
    _entries.removeAt(index);
    return true;
  }

  void clear() => _entries.clear();

  List<AnonymousSalarySubmission> entriesForRole(String roleId) => _entries
      .where((AnonymousSalarySubmission e) => e.role.id == roleId)
      .toList(growable: false);

  List<AnonymousSalarySubmission> entriesForCity(String locationId) => _entries
      .where((AnonymousSalarySubmission e) => e.location.id == locationId)
      .toList(growable: false);
}
