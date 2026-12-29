// Plain-Dart verification for Salary Scope models (no external test packages).
// Run with: dart run test/models_smoke_test.dart
import 'package:salary_scope/models/models.dart';

void expect(bool condition, String message) {
  if (!condition) throw StateError('FAILED: $message');
}

void expectClose(double actual, double expected, String message) {
  expect((actual - expected).abs() < 1e-6, '$message (got $actual, want $expected)');
}

void main() {
  // 1. Sample objects are coherent.
  expect(sampleJobRoles.length == 3, 'sample job roles');
  expect(sampleLocations.length == 3, 'sample locations');
  expect(sampleExperienceRanges.length == 4, 'sample experience ranges');
  expect(sampleCompanySizes.length == 4, 'sample company sizes');
  expect(sampleSalaryRanges.length == 2, 'sample salary ranges');
  expect(sampleSalaryEntries.length == 2, 'sample salary entries');
  expect(sampleNegotiationTips.length == 3, 'sample negotiation tips');

  final result = sampleBenchmarkResult;
  expect(result.entry.isValid, 'sample entry is valid');
  expect(result.range.isValid, 'sample range is valid');
  expectClose(result.entry.totalCompensation, 1640000.0, 'total compensation');
  expectClose(result.differenceFromMedian, -10000.0, 'difference from median');
  expectClose(result.differencePercent, -10000.0 / 1650000.0 * 100, 'difference percent');
  expect(result.position == BenchmarkPosition.competitive, 'within +/-10% is competitive');
  expect(result.confidence == 'high', '148 samples means high confidence');
  expect(result.tipsForRole().first.priority == 5, 'tips sorted by priority');
  expect(result.range.contains(result.entry.totalCompensation), 'entry inside market range');

  // 2. JSON round-trip for every model.
  for (final role in sampleJobRoles) {
    expect(JobRole.fromJson(role.toJson()) == role, 'JobRole round-trip');
  }
  for (final location in sampleLocations) {
    expect(Location.fromJson(location.toJson()) == location, 'Location round-trip');
  }
  for (final experience in sampleExperienceRanges) {
    expect(ExperienceRange.fromJson(experience.toJson()) == experience,
        'ExperienceRange round-trip');
  }
  for (final size in sampleCompanySizes) {
    expect(CompanySize.fromJson(size.toJson()) == size, 'CompanySize round-trip');
  }
  for (final range in sampleSalaryRanges) {
    expect(SalaryRange.fromJson(range.toJson()) == range, 'SalaryRange round-trip');
  }
  for (final entry in sampleSalaryEntries) {
    expect(SalaryEntry.fromJson(entry.toJson()) == entry, 'SalaryEntry round-trip');
  }
  for (final tip in sampleNegotiationTips) {
    expect(NegotiationTip.fromJson(tip.toJson()) == tip, 'NegotiationTip round-trip');
  }
  expect(BenchmarkResult.fromJson(result.toJson()) == result,
      'BenchmarkResult round-trip');

  // 3. Safe parsing of null, malformed and out-of-range inputs.
  expect(JobRole.fromJson(null) == const JobRole.empty(), 'null JobRole');
  expect(Location.fromJson(const <String, dynamic>{
    'costOfLivingIndex': 'not-a-number',
    'remoteFriendly': 'yes',
  }).costOfLivingIndex == 1.0, 'invalid cost index falls back to 1.0');
  expect(Location.fromJson(const <String, dynamic>{
    'remoteFriendly': 'yes',
  }).remoteFriendly, 'string bool parsing');
  final experience = ExperienceRange.fromJson(const <String, dynamic>{
    'minYears': '8',
    'maxYears': 3,
  });
  expect(experience.minYears == 8 && experience.maxYears == 8,
      'maxYears clamped up to minYears');
  expect(experience.contains(8), 'experience contains boundary');
  final size = CompanySize.fromJson(const <String, dynamic>{
    'minEmployees': -5,
    'maxEmployees': null,
  });
  expect(size.minEmployees == 0 && size.maxEmployees == 0,
      'company size clamps negatives');
  final range = SalaryRange.fromJson(const <String, dynamic>{
    'min': 90000,
    'max': 50000,
    'median': 10,
    'currency': 'eur',
    'period': 'ANNUAL',
    'sampleSize': '42',
    'updatedAt': '2026-12-29T00:00:00.000Z',
  });
  expect(range.min == 90000 && range.max == 90000, 'salary max normalized');
  expectClose(range.median, 90000.0, 'median normalized to bounds');
  expect(range.currency == 'EUR', 'currency upper-cased');
  expect(range.period == SalaryPeriod.yearly, 'period alias parsed');
  expect(range.sampleSize == 42, 'string sample size parsed');
  expect(range.updatedAt == DateTime.utc(2026, 12, 29), 'ISO date parsed');
  final entry = SalaryEntry.fromJson(const <String, dynamic>{
    'baseSalary': '100000.50',
    'bonus': -500,
    'equity': 'invalid',
    'currency': null,
    'period': 'month',
    'role': 'not-a-map',
  });
  expectClose(entry.baseSalary, 100000.50, 'string base salary parsed');
  expect(entry.bonus == 0 && entry.equity == 0, 'negative/invalid pay clamped');
  expect(entry.currency == 'USD', 'default currency');
  expect(entry.period == SalaryPeriod.monthly, 'monthly alias parsed');
  expect(entry.role == const JobRole.empty(), 'non-map role defaults safely');
  final tip = NegotiationTip.fromJson(const <String, dynamic>{
    'priority': 99,
    'applicableRoles': <dynamic>['Engineer', null, ''],
  });
  expect(tip.priority == 5, 'priority clamped to 5');
  expect(tip.applicableRoles.length == 1, 'invalid roles dropped');
  expect(tip.appliesTo('Senior Backend Engineer'), 'role matching');
  expect(tip.appliesTo('Product Designer') == false, 'non-matching role');
  final benchmark = BenchmarkResult.fromJson(const <String, dynamic>{
    'percentile': 150,
    'sampleSize': 10,
    'tips': <dynamic>[null, 'bad', {'title': 'Ask for clarity'}],
  });
  expect(benchmark.percentile == 100.0, 'percentile clamped to 100');
  expect(benchmark.confidence == 'low', '10 samples means low confidence');
  expect(benchmark.tips.length == 1, 'invalid tips skipped');

  // 4. copyWith keeps invariants intact.
  final adjusted = result.range.copyWith(min: 2000000.0, max: 1500000.0);
  expect(adjusted.max == 2000000.0 && adjusted.median == 2000000.0,
      'copyWith normalizes bounds and median');
  final cleared = result.entry.copyWith(clearRecordedAt: true);
  expect(cleared.recordedAt == null, 'copyWith can clear recordedAt');

  print('All Salary Scope model checks passed (${sampleJobRoles.length + sampleLocations.length + sampleExperienceRanges.length + sampleCompanySizes.length + sampleSalaryRanges.length + sampleSalaryEntries.length + sampleNegotiationTips.length + 1} sample objects, 8 models).');
}
