import 'package:flutter_test/flutter_test.dart';
import 'package:salary_scope/data/sample_data_repository.dart';
import 'package:salary_scope/models/models.dart';

void main() {
  group('SampleDataRepository', () {
    test('exposes unmodifiable job roles, cities, ranges and records', () {
      expect(SampleDataRepository.jobRoles, hasLength(3));
      expect(SampleDataRepository.cities, hasLength(3));
      expect(SampleDataRepository.experienceRanges, hasLength(4));
      expect(SampleDataRepository.companySizes, hasLength(4));
      expect(SampleDataRepository.salaryRecords, hasLength(2));
      expect(SampleDataRepository.salaryRanges, hasLength(2));
      expect(SampleDataRepository.marketRanges, hasLength(2));

      expect(
        () => SampleDataRepository.jobRoles.add(sampleFlutterRole),
        throwsUnsupportedError,
      );
      expect(
        () => SampleDataRepository.cities.add(sampleBengaluru),
        throwsUnsupportedError,
      );
      expect(
        () => SampleDataRepository.salaryRecords.add(sampleFlutterEntry),
        throwsUnsupportedError,
      );
    });

    test('looks up entities by id/label and handles unknowns safely', () {
      expect(SampleDataRepository.jobRoleById('role-flutter')?.title,
          'Flutter Developer');
      expect(SampleDataRepository.jobRoleById('missing'), isNull);
      expect(SampleDataRepository.jobRoleById(null), isNull);

      expect(SampleDataRepository.cityById('loc-london')?.city, 'London');
      expect(SampleDataRepository.cityById('nope'), isNull);

      expect(
        SampleDataRepository.experienceByLabel('3–5 years'),
        sampleMidExperience,
      );
      expect(SampleDataRepository.experienceByLabel('unknown'), isNull);

      expect(SampleDataRepository.companySizeById('size-large')?.label,
          'Large (501–5,000)');
      expect(SampleDataRepository.companySizeById(''), isNull);
    });

    test('filters salary records by role, city, experience and company size',
        () {
      final all = SampleDataRepository.salaryRecordsFor();
      expect(all, hasLength(2));

      final flutterOnly =
          SampleDataRepository.salaryRecordsFor(roleId: 'role-flutter');
      expect(flutterOnly.map((e) => e.id), <String>['entry-001']);

      final bengaluruOnly =
          SampleDataRepository.salaryRecordsFor(locationId: 'loc-bengaluru');
      expect(bengaluruOnly.map((e) => e.id), <String>['entry-001']);

      final seniorOnly = SampleDataRepository.salaryRecordsFor(
        experience: sampleSeniorExperience,
      );
      expect(seniorOnly.map((e) => e.id), <String>['entry-002']);

      final enterpriseOnly = SampleDataRepository.salaryRecordsFor(
        companySizeId: 'size-enterprise',
      );
      expect(enterpriseOnly.map((e) => e.id), <String>['entry-002']);

      final combined = SampleDataRepository.salaryRecordsFor(
        roleId: 'role-flutter',
        locationId: 'loc-bengaluru',
        experience: sampleMidExperience,
        companySizeId: 'size-large',
      );
      expect(combined, hasLength(1));
      expect(combined.single.id, 'entry-001');

      final none = SampleDataRepository.salaryRecordsFor(
        roleId: 'role-flutter',
        locationId: 'loc-london',
      );
      expect(none, isEmpty);

      // Result is unmodifiable / defensive.
      expect(() => all.add(sampleFlutterEntry), throwsUnsupportedError);
    });

    test('returns market ranges for known role/city segments', () {
      final inr = SampleDataRepository.marketRangeFor(
        roleId: 'role-flutter',
        locationId: 'loc-bengaluru',
      );
      expect(inr, isNotNull);
      expect(inr!.currency, 'INR');
      expect(inr.median, 1650000.0);
      expect(inr.min, 1200000.0);
      expect(inr.max, 2200000.0);

      final usd = SampleDataRepository.marketRangeFor(
        roleId: 'role-backend',
        locationId: 'loc-remote',
      );
      expect(usd, isNotNull);
      expect(usd!.currency, 'USD');

      expect(
        SampleDataRepository.marketRangeFor(
          roleId: 'role-flutter',
          locationId: 'loc-london',
        ),
        isNull,
      );
    });
  });
}
