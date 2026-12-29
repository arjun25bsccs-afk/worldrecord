import 'company_size.dart';
import 'experience_range.dart';
import 'job_role.dart';
import 'location.dart';
import 'parsing.dart';
import 'salary_range.dart';

/// A single reported or entered salary observation used for benchmarking.
class SalaryEntry {
  const SalaryEntry({
    this.id = '',
    this.role = const JobRole.empty(),
    this.location = const Location.empty(),
    this.experience = const ExperienceRange.empty(),
    this.companySize = const CompanySize.empty(),
    this.baseSalary = 0.0,
    this.bonus = 0.0,
    this.equity = 0.0,
    this.currency = 'USD',
    this.period = SalaryPeriod.yearly,
    this.notes = '',
    this.recordedAt,
  });

  const factory SalaryEntry.empty() = SalaryEntry;

  factory SalaryEntry.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    return SalaryEntry(
      id: parseString(data['id']),
      role: JobRole.fromJson(parseMap(data['role'])),
      location: Location.fromJson(parseMap(data['location'])),
      experience: ExperienceRange.fromJson(parseMap(data['experience'])),
      companySize: CompanySize.fromJson(parseMap(data['companySize'])),
      baseSalary: parseDouble(data['baseSalary']).clamp(0.0, 1e12).toDouble(),
      bonus: parseDouble(data['bonus']).clamp(0.0, 1e12).toDouble(),
      equity: parseDouble(data['equity']).clamp(0.0, 1e12).toDouble(),
      currency: parseString(data['currency'], 'USD').toUpperCase(),
      period: SalaryPeriod.fromJson(data['period']),
      notes: parseString(data['notes']),
      recordedAt: parseDateTime(data['recordedAt']),
    );
  }

  final String id;
  final JobRole role;
  final Location location;
  final ExperienceRange experience;
  final CompanySize companySize;
  final double baseSalary;
  final double bonus;
  final double equity;
  final String currency;
  final SalaryPeriod period;
  final String notes;
  final DateTime? recordedAt;

  double get totalCompensation => baseSalary + bonus + equity;

  bool get isValid =>
      role.title.isNotEmpty && totalCompensation > 0 && currency.isNotEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'role': role.toJson(),
        'location': location.toJson(),
        'experience': experience.toJson(),
        'companySize': companySize.toJson(),
        'baseSalary': baseSalary,
        'bonus': bonus,
        'equity': equity,
        'currency': currency,
        'period': period.toJson(),
        'notes': notes,
        'recordedAt': recordedAt?.toIso8601String(),
      };

  SalaryEntry copyWith({
    String? id,
    JobRole? role,
    Location? location,
    ExperienceRange? experience,
    CompanySize? companySize,
    double? baseSalary,
    double? bonus,
    double? equity,
    String? currency,
    SalaryPeriod? period,
    String? notes,
    DateTime? recordedAt,
    bool clearRecordedAt = false,
  }) {
    return SalaryEntry(
      id: id ?? this.id,
      role: role ?? this.role,
      location: location ?? this.location,
      experience: experience ?? this.experience,
      companySize: companySize ?? this.companySize,
      baseSalary: baseSalary ?? this.baseSalary,
      bonus: bonus ?? this.bonus,
      equity: equity ?? this.equity,
      currency: currency ?? this.currency,
      period: period ?? this.period,
      notes: notes ?? this.notes,
      recordedAt: clearRecordedAt ? null : (recordedAt ?? this.recordedAt),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SalaryEntry &&
          id == other.id &&
          role == other.role &&
          location == other.location &&
          experience == other.experience &&
          companySize == other.companySize &&
          baseSalary == other.baseSalary &&
          bonus == other.bonus &&
          equity == other.equity &&
          currency == other.currency &&
          period == other.period &&
          notes == other.notes &&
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
        equity,
        currency,
        period,
        notes,
        recordedAt,
      );

  @override
  String toString() =>
      'SalaryEntry($id, ${role.displayName}, $currency ${totalCompensation.toStringAsFixed(0)})';
}
