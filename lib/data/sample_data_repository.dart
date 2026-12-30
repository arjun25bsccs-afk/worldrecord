/// Structured local sample data repository for Salary Scope.
///
/// Single source of truth for demo salary records, job roles, cities,
/// experience bands, company sizes and market ranges. Frontend-only and
/// offline-first: no network, no database, deterministic results.
library;

import '../models/models.dart';

/// A local market-range record for a specific role/city segment.
class MarketRangeRecord {
  const MarketRangeRecord({
    required this.roleId,
    required this.locationId,
    required this.range,
  });

  final String roleId;
  final String locationId;
  final SalaryRange range;
}

/// Read-only local repository over bundled sample data.
///
/// All returned collections/lists are unmodifiable. Query methods return
/// defensive copies (never internal mutable state) and resolve unknown IDs
/// safely.
abstract final class SampleDataRepository {
  static final List<JobRole> _jobRoles = List<JobRole>.unmodifiable(
    sampleJobRoles,
  );
  static final List<Location> _cities = List<Location>.unmodifiable(
    sampleLocations,
  );
  static final List<ExperienceRange> _experienceRanges =
      List<ExperienceRange>.unmodifiable(sampleExperienceRanges);
  static final List<CompanySize> _companySizes = List<CompanySize>.unmodifiable(
    sampleCompanySizes,
  );
  static final List<SalaryEntry> _salaryRecords =
      List<SalaryEntry>.unmodifiable(
    sampleSalaryEntries,
  );
  static final List<SalaryRange> _salaryRanges = List<SalaryRange>.unmodifiable(
    sampleSalaryRanges,
  );
  static final List<MarketRangeRecord> _marketRanges =
      List<MarketRangeRecord>.unmodifiable(<MarketRangeRecord>[
    MarketRangeRecord(
      roleId: sampleFlutterRole.id,
      locationId: sampleBengaluru.id,
      range: sampleInrRange,
    ),
    MarketRangeRecord(
      roleId: sampleBackendRole.id,
      locationId: sampleRemoteGlobal.id,
      range: sampleUsdRange,
    ),
  ]);

  /// All supported job roles.
  static List<JobRole> get jobRoles => _jobRoles;

  /// All supported cities/markets.
  static List<Location> get cities => _cities;

  /// All supported experience bands.
  static List<ExperienceRange> get experienceRanges => _experienceRanges;

  /// All supported company size bands.
  static List<CompanySize> get companySizes => _companySizes;

  /// Bundled salary records (illustrative, local-only).
  static List<SalaryEntry> get salaryRecords => _salaryRecords;

  /// Bundled salary ranges (illustrative, local-only).
  static List<SalaryRange> get salaryRanges => _salaryRanges;

  /// Bundled market-range records keyed by role and city.
  static List<MarketRangeRecord> get marketRanges => _marketRanges;

  static JobRole? jobRoleById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final JobRole role in _jobRoles) {
      if (role.id == id) return role;
    }
    return null;
  }

  static Location? cityById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final Location city in _cities) {
      if (city.id == id) return city;
    }
    return null;
  }

  static ExperienceRange? experienceByLabel(String? label) {
    if (label == null || label.isEmpty) return null;
    for (final ExperienceRange range in _experienceRanges) {
      if (range.label == label) return range;
    }
    return null;
  }

  static CompanySize? companySizeById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final CompanySize size in _companySizes) {
      if (size.id == id) return size;
    }
    return null;
  }

  /// Salary records filtered by optional role/city/experience/company size.
  /// A `null` filter means "All".
  static List<SalaryEntry> salaryRecordsFor({
    String? roleId,
    String? locationId,
    ExperienceRange? experience,
    String? companySizeId,
  }) {
    return List<SalaryEntry>.unmodifiable(
      _salaryRecords.where((SalaryEntry entry) {
        final bool roleMatches = roleId == null || entry.role.id == roleId;
        final bool cityMatches =
            locationId == null || entry.location.id == locationId;
        final bool experienceMatches =
            experience == null || entry.experience == experience;
        final bool companySizeMatches =
            companySizeId == null || entry.companySize.id == companySizeId;
        return roleMatches &&
            cityMatches &&
            experienceMatches &&
            companySizeMatches;
      }),
    );
  }

  /// Market range for a role/city, or `null` when no exact record exists.
  static SalaryRange? marketRangeFor({
    required String roleId,
    required String locationId,
  }) {
    for (final MarketRangeRecord record in _marketRanges) {
      if (record.roleId == roleId && record.locationId == locationId) {
        return record.range;
      }
    }
    return null;
  }
}
