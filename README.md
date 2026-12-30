# Salary Scope

Offline-first salary benchmarking and negotiation insights demo app built with
Flutter and the `material_ui` widget library (no other runtime dependencies).

## Overview

Salary Scope is a self-contained demo application that models a small,
offline-first salary dataset (job roles, cities, experience ranges, company
sizes, salary records and market pay bands). Every screen reads from local,
in-memory sample data; there is no database, backend, network call or new
package.

The app starts with a branded splash, walks through a four-page onboarding
flow, then shows an auth flow (login / register / forgot password) and, after
sign-in, a five-tab shell:

| Tab | Screen | Purpose |
| --- | --- | --- |
| Home | `DashboardScreen` | Welcome, segment filters, salary overview, quick actions, shortcuts, recent activity |
| Benchmark | `BenchmarkScreen` | Searchable, sortable job roles and salary benchmarks, benchmark form with presets, benchmark detail |
| Compare | `CompareScreen` | Side-by-side offer totals for base, bonus and equity |
| Trends | `TrendsScreen` / `SalaryDistributionScreen` | Salary changes over experience roles and cities, plus min/average/max distribution charts |
| Profile | `ProfileScreen` / `ProfileDetailScreen` / `SettingsScreen` | Demo profile with editable fields and summary, detailed profile editor, theme/notification/privacy/account settings |

Additional screens reachable from the dashboard shortcuts: `NegotiationTipsScreen`
(negotiation playbook tips and scripts) and `AnonymousSubmissionScreen`
(anonymous local salary submission with validation).

## Features

- Canonical reusable widgets: `AppButton`, `AppTextField`, `AppTopBar`,
  `AppBottomNav`, `AppNavigationRail`, `AppCard`, `AppDropdownField`,
  `AppSkeleton` and theme tokens (navy / teal / white).
- Form validation with shared validators (`AuthValidators`,
  `BenchmarkFormValidators`, `AnonymousSubmissionValidators`) and inline
  error messages; required dropdown and amount fields are enforced.
- Empty states for filtered lists (benchmark role/benchmark lists, negotiation
  tips, dashboard recent activity).
- Loading indicators (`isLoading` + `loadingLabel`) on auth submit actions.
- Keyboard-aware layouts: drag-to-dismiss scrolling, collapse of the app bar
  and bottom navigation in short landscape viewports with an open keyboard,
  scrollable splash, onboarding, form and chart bodies.
- Responsive behavior across phone, landscape and tablet/desktop viewports
  (see `test/responsive_layout_test.dart`).

## Installation

Requirements:

- Flutter SDK (the repository was built and tested with Flutter 3.50.x /
  Dart 3.14.x).
- No additional packages beyond `material_ui` (declared in `pubspec.yaml`).

Steps:

```sh
flutter pub get
flutter analyze
flutter test
```

## Frontend-only limitations

- No database (no `sqflite`, `hive`, `shared_preferences`, ...).
- No backend or network calls; all data comes from bundled local sample data
  (`lib/models/sample_data.dart`, `lib/data/sample_data_repository.dart`).
- No persistence; edits and selections are session-local widget state.
- No new runtime packages were added.

## Testing

Run the full suite with:

```sh
flutter test
```

The repository also includes focused regression tests (for example
`test/responsive_layout_test.dart`, `test/benchmark_search_sort_test.dart`,
`test/sample_data_repository_test.dart`, and per-screen test files).
