/// Structured local sample data repository for Salary Scope.
///
/// Single source of truth for demo salary records, job roles, cities,
/// experience bands, company sizes and market ranges. Frontend-only and
/// offline-first: no network, no database, deterministic results.
library;

import '../models/models.dart';
import '../utils/market_benchmark.dart';

/// Sort options for the job-role list (M22).
enum JobRoleSortOrder {
  defaultOrder,
  titleAscending,
  titleDescending,
  medianPayDescending,
  medianPayAscending,
}

/// Sort options for the salary benchmark list (M22).
enum SalaryBenchmarkSortOrder {
  defaultOrder,
  medianHighToLow,
  medianLowToHigh,
  roleAscending,
  cityAscending,
}

/// A market salary benchmark for a role/city segment derived from bundled
/// local sample data (M22). Carries the exact segment inputs used to compute
/// [range] so selecting an item can reproduce the same benchmark on screen.
class SalaryBenchmarkItem {
  const SalaryBenchmarkItem({
    required this.role,
    required this.location,
    required this.range,
    this.experience = sampleMidExperience,
    this.companySize = sampleLarge,
  });

  final JobRole role;
  final Location location;
  final SalaryRange range;
  final ExperienceRange experience;
  final CompanySize companySize;

  String get id => '${role.id}-${location.id}';

  String get currency => range.currency;

  double get median => range.median;

  /// Median converted to USD at deterministic offline FX rates so mixed-
  /// currency benchmark lists sort on a comparable basis.
  double get medianInUsd =>
      MarketBenchmark.convert(range.median, range.currency, 'USD');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SalaryBenchmarkItem &&
          role == other.role &&
          location == other.location &&
          range == other.range &&
          experience == other.experience &&
          companySize == other.companySize;

  @override
  int get hashCode => Object.hash(
        role,
        location,
        range,
        experience,
        companySize,
      );

  @override
  String toString() => 'SalaryBenchmarkItem($id, $currency $median)';
}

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

  static final List<SalaryBenchmarkItem> _salaryBenchmarks =
      List<SalaryBenchmarkItem>.unmodifiable(<SalaryBenchmarkItem>[
    for (final JobRole role in _jobRoles)
      for (final Location city in _cities)
        SalaryBenchmarkItem(
          role: role,
          location: city,
          range: MarketBenchmark.rangeFor(role: role, location: city),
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

  /// Deterministic salary benchmark list across every bundled job role and
  /// city (unmodifiable, computed from local sample data only).
  static List<SalaryBenchmarkItem> get salaryBenchmarks => _salaryBenchmarks;

  /// Searches and sorts bundled job roles without mutating repository data.
  ///
  /// [query] matches case-insensitively against role title, family, level and
  /// description; multiple space-separated tokens must all match. Median-pay
  /// sorts compare each role's local sample median in [referenceLocation].
  static List<JobRole> queryJobRoles({
    String query = '',
    JobRoleSortOrder sort = JobRoleSortOrder.defaultOrder,
    Location referenceLocation = sampleBengaluru,
  }) {
    final List<String> tokens = _tokensFor(query);
    final List<JobRole> matches = _jobRoles.where((JobRole role) {
      return _matchesTokens(
        '${role.title} ${role.family} ${role.level} ${role.description}',
        tokens,
      );
    }).toList();

    if (sort != JobRoleSortOrder.defaultOrder) {
      final Map<String, int> baseIndex = <String, int>{
        for (int i = 0; i < _jobRoles.length; i++) _jobRoles[i].id: i,
      };
      final Map<String, double> medianById =
          sort == JobRoleSortOrder.medianPayDescending ||
                  sort == JobRoleSortOrder.medianPayAscending
              ? <String, double>{
                  for (final JobRole role in matches)
                    role.id: MarketBenchmark.rangeFor(
                      role: role,
                      location: referenceLocation,
                    ).median,
                }
              : const <String, double>{};

      matches.sort((JobRole a, JobRole b) {
        int cmp = 0;
        switch (sort) {
          case JobRoleSortOrder.titleAscending:
            cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
            break;
          case JobRoleSortOrder.titleDescending:
            cmp = b.title.toLowerCase().compareTo(a.title.toLowerCase());
            break;
          case JobRoleSortOrder.medianPayDescending:
            cmp = medianById[b.id]!.compareTo(medianById[a.id]!);
            break;
          case JobRoleSortOrder.medianPayAscending:
            cmp = medianById[a.id]!.compareTo(medianById[b.id]!);
            break;
          case JobRoleSortOrder.defaultOrder:
            break;
        }
        if (cmp != 0) return cmp;
        return baseIndex[a.id]!.compareTo(baseIndex[b.id]!);
      });
    }

    return List<JobRole>.unmodifiable(matches);
  }

  /// Searches and sorts salary benchmarks (defaults to [salaryBenchmarks])
  /// without mutating [source] or repository data.
  ///
  /// [query] matches case-insensitively against role title, family, level,
  /// city, country and currency code. Median sorts normalize to USD using the
  /// bundled offline FX table so mixed currencies order consistently.
  static List<SalaryBenchmarkItem> querySalaryBenchmarks({
    String query = '',
    SalaryBenchmarkSortOrder sort = SalaryBenchmarkSortOrder.defaultOrder,
    List<SalaryBenchmarkItem>? source,
  }) {
    final List<SalaryBenchmarkItem> base = source ?? _salaryBenchmarks;
    final List<String> tokens = _tokensFor(query);
    final List<SalaryBenchmarkItem> matches =
        base.where((SalaryBenchmarkItem item) {
      return _matchesTokens(
        '${item.role.title} ${item.role.family} ${item.role.level} '
        '${item.location.city} ${item.location.country} ${item.currency}',
        tokens,
      );
    }).toList();

    if (sort != SalaryBenchmarkSortOrder.defaultOrder) {
      final Map<String, int> baseIndex = <String, int>{
        for (int i = 0; i < base.length; i++) base[i].id: i,
      };
      matches.sort((SalaryBenchmarkItem a, SalaryBenchmarkItem b) {
        int cmp = 0;
        switch (sort) {
          case SalaryBenchmarkSortOrder.medianHighToLow:
            cmp = b.medianInUsd.compareTo(a.medianInUsd);
            break;
          case SalaryBenchmarkSortOrder.medianLowToHigh:
            cmp = a.medianInUsd.compareTo(b.medianInUsd);
            break;
          case SalaryBenchmarkSortOrder.roleAscending:
            cmp = a.role.title
                .toLowerCase()
                .compareTo(b.role.title.toLowerCase());
            if (cmp == 0) {
              cmp = a.location.city
                  .toLowerCase()
                  .compareTo(b.location.city.toLowerCase());
            }
            break;
          case SalaryBenchmarkSortOrder.cityAscending:
            cmp = a.location.city
                .toLowerCase()
                .compareTo(b.location.city.toLowerCase());
            if (cmp == 0) {
              cmp = a.role.title
                  .toLowerCase()
                  .compareTo(b.role.title.toLowerCase());
            }
            break;
          case SalaryBenchmarkSortOrder.defaultOrder:
            break;
        }
        if (cmp != 0) return cmp;
        return (baseIndex[a.id] ?? 0).compareTo(baseIndex[b.id] ?? 0);
      });
    }

    return List<SalaryBenchmarkItem>.unmodifiable(matches);
  }

  static List<String> _tokensFor(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const <String>[];
    return normalized.split(RegExp(r'\s+'));
  }

  static bool _matchesTokens(String haystack, List<String> tokens) {
    if (tokens.isEmpty) return true;
    final String lower = haystack.toLowerCase();
    for (final String token in tokens) {
      if (!lower.contains(token)) return false;
    }
    return true;
  }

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
