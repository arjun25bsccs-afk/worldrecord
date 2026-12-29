# M02 — Dart models for salary benchmarking

**Commit:** `feat: define Dart models for salary benchmarking`

## Files added

| File | Contents |
|---|---|
| `lib/models/parsing.dart` | Shared defensive helpers (`parseString`, `parseDouble`, `parseInt`, `parseBool`, `parseDateTime`, `parseMap`, `parseStringList`, `parseMapList`, `clampNum`) |
| `lib/models/job_role.dart` | `JobRole` — id, title, family, level, description |
| `lib/models/location.dart` | `Location` — id, city, country, region, cost-of-living index, remote-friendly flag |
| `lib/models/experience_range.dart` | `ExperienceRange` — min/max years, label, containment |
| `lib/models/company_size.dart` | `CompanySize` — id, label, min/max employees, containment |
| `lib/models/salary_range.dart` | `SalaryRange` + `SalaryPeriod` — min/max/median, currency, period, sample size, updated date, spread/average |
| `lib/models/salary_entry.dart` | `SalaryEntry` — role, location, experience, company size, base/bonus/equity, currency, period, notes, total compensation |
| `lib/models/benchmark_result.dart` | `BenchmarkResult` + `BenchmarkPosition` — entry vs range, percentile, median difference/percent, market position, confidence, sorted role tips |
| `lib/models/negotiation_tip.dart` | `NegotiationTip` — title, description, category, priority (1–5), script, applicable roles |
| `lib/models/models.dart` | Barrel export |
| `lib/models/sample_data.dart` | Deterministic named sample objects for all eight models plus `buildSampleBenchmarkResult()` |
| `test/models_smoke_test.dart` | Plain-Dart verification script (no external packages) |
| `pubspec.yaml` | Minimal package definition (`salary_scope`, Dart SDK `>=3.0.0 <4.0.0`) |

## Conventions

- Pure Dart, zero external dependencies; compatible with a later Flutter scaffold.
- Every model provides a `const` default constructor, a `const factory X.empty()`,
  a tolerant `fromJson(Map<String, dynamic>?)`, `toJson()`, `copyWith()`, value
  equality (`==`/`hashCode`) and `toString()`.
- Safe parsing: null/malformed values fall back to sensible defaults (e.g. `USD`,
  annual period, cost-of-living index `1.0`, percentile `50`, priority `3`);
  numeric ranges are clamped and normalized (`min <= max`, median inside bounds).
- Derived helpers compute gross/total compensation, percentile position, confidence
  from sample size, and role-filtered, priority-ordered negotiation tips.

## Verification

- `dart pub get` — resolves package config with no external dependencies.
- `dart analyze` — `No issues found!`
- `dart run test/models_smoke_test.dart` — passes sample-object coherence, JSON
  round-trips for all eight models, malformed/out-of-range parsing, and `copyWith`
  invariant checks.

## Scope note

M01 documented an initial personal salary-tracker interpretation; M02's requested
model set establishes the domain as **salary benchmarking and negotiation insights**.
`README.md` has been updated to reflect this while keeping `Common-Template/`
untouched at `050b375`.
