# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [8ff9a90] - 2026-12-30 10:20:31 IST

- **Progression**: `b9cb1bd` --> `8ff9a90`
- **Old Commit Hash**: `b9cb1bd`
- **New Commit Hash**: `8ff9a90`
- **Timestamp (IST)**: `2026-12-30 10:20:31 IST`
- **Commit Message**: `feat(profile): add detailed profile screen with editable demo fields and summary`

### Progression Summary
Implemented M19 (Create profile screen) as a new standalone `ProfileDetailScreen` (`lib/screens/profile_detail_screen.dart`), pushed from `ProfileScreen` via a new `Edit demo profile` button (`profile-detail-button`) and an optional `onOpenProfileDetail` override hook. `ProfileScreen` now keeps session-local `_displayName` and `_email` state, initializes the editor with its current identity and account preferences, syncs saved values back via `ProfileSessionSnapshot`, and restores the defaults on `Reset defaults`; all existing keys, M15 submission hook and tests remain intact and the 5-tab shell is unchanged.
The new page contains four cards built with canonical `AppCard`, `AppTopBar`, `AppTextField`, `AppDropdownField`, `AppButton` and `SwitchListTile` plus navy/teal/white theme tokens: Editable demo fields (display name, demo email, headline updating the summary live), Professional information (job role, city, experience, company size dropdowns with `KeyedSubtree`/`ValueKey` sync and a local `MarketBenchmark` sample median preview converted to the preferred currency), Account preferences (anonymous sharing, pay alerts and preferred currency), and a live Profile summary hero (initials avatar, identity, headline, professional line, preferences line and offline-only note). Additions include `Save to demo session` and `Reset defaults` buttons; all state is session-local in memory with no network calls, disk persistence or new packages.
Added `test/profile_detail_screen_test.dart` with 9 tests covering all four sections and defaults, live editable-field/initials updates, professional dropdown + currency preview calculations, preference toggles and reset, save snapshot callback, embedded mode, ProfileScreen push/sync-back and override hook, plus a zero-overflow sweep across 320×568, 360×800, 800×360, 768×1024 and 1440×900 in light and dark themes. Pre-commit verification: `dart format` (0 changed), `flutter analyze` (No issues found), `flutter test` (285/285 passed), `dart run test/models_smoke_test.dart` (passed, 22 sample objects / 8 models).

### Keylogger Report
The newest local log is `2026-12-30__10-02-55.log` (731 bytes, last written `2026-12-30 10:16:29 IST`, about 4 minutes and 2 seconds before this commit's `10:20:31 IST` timestamp). Its content is a `[Window: WhatsApp - Google Chrome - at 2026-12-30T10:02:55]` `[LCONTROL]c` marker, `[Window: opencode - final app - Visual Studio Code - at 2026-12-30T10:03:15]` with 8 `[LCONTROL]` presses and `v`, `[HOME]`, `[Window: Search - at 2026-12-30T10:12:17] ep`, `[Window: opencode - final app - Visual Studio Code - at 2026-12-30T10:13:38]` with `/m`, 5 `[LCONTROL]` presses, `b` and `[LCONTROL]b`, `[Window: Windows Default Lock Screen - at 2026-12-30T10:16:10]` focus marker, and `[Window: opencode - final app - Visual Studio Code - at 2026-12-30T10:16:28]` with 15 `[LCONTROL]` presses and `b`.
Since the previous M18 changelog entry recorded `2026-12-30__09-48-00.log` at 1,121 bytes (`09:54:33 IST`), that file grew by 251 bytes to 1,372 bytes (last written `09:58:15 IST`); `2026-12-29__21-04-30.log` (657 bytes) and `2026-12-29__20-03-47.log` (1,312 bytes) remained unchanged.
No keystrokes in the available logs correspond to writing the M19 Dart source or test files, which were written directly by the coding agent. Keylogger logs remain local-only and were not staged or committed.

---

## [f3100b1] - 2026-12-30 09:56:46 IST

- **Progression**: `cbbcd8c` --> `f3100b1`
- **Old Commit Hash**: `cbbcd8c`
- **New Commit Hash**: `f3100b1`
- **Timestamp (IST)**: `2026-12-30 09:56:46 IST`
- **Commit Message**: `feat(benchmark): add detailed benchmark screen`

### Progression Summary
Implemented M18 (Create detailed benchmark screen) offline-first in Flutter with `material_ui` by adding a new standalone `BenchmarkDetailScreen` (`lib/screens/benchmark_detail_screen.dart`), reachable from `BenchmarkScreen` via a new `Detailed benchmark` button (`benchmark-detail-button`) and an optional `onOpenBenchmarkDetail` override hook; the form is validated before navigation, and the pushed page receives the selected role, city, experience, company size and current valid pay (defaulting to the segment median when omitted or invalid). The standalone screen renders its own `Scaffold` and `AppTopBar` (or only the scrollable body when `embedded` is true) and is never a sixth bottom-nav destination.
The page contains five detailed sections built from canonical `AppCard`, `AppTopBar`, `MarketIndicatorBadge` and `SalaryRangeBar` components with navy/teal/white tokens: Role information (hero with level, position and confidence badges plus title, family, level, description and segment line), Salary range (median headline, minimum/median/maximum rows, position bar and sample count), Comparison indicators (active Below market / Market range / Above market tile highlighted via `MarketSalaryIndicator.fromSalary`, plus pay used, vs median and estimated percentile), Experience details (experience band, company size, location and cost of living index), and Related insights (sample records, confidence, range spread, sample annual growth and illustrative offline FX summary). All figures derive deterministically from `sample_data.dart`, `MarketBenchmark`, `CurrencyFormatter` and `SalaryComparisonData`; no network calls or new packages.
Added `test/benchmark_detail_screen_test.dart` with 7 tests covering all five sections and default INR figures, active indicator transitions above/below the range, segment/currency updates (London/GBP), embedded mode, BenchmarkScreen push and override hook, and a zero-overflow sweep across 320×568, 360×800, 800×360, 768×1024 and 1440×900 in light and dark themes. A narrow 320px overflow on the new button's icon + long label was caught by the shell sweep and fixed by removing the button icon. Pre-commit verification: `dart format` (0 changed), `flutter analyze` (No issues found), `flutter test` (276/276 passed), `dart run test/models_smoke_test.dart` (passed, 22 sample objects / 8 models).

### Keylogger Report
The newest local log is `2026-12-30__09-48-00.log` (1,121 bytes, last written `2026-12-30 09:54:33 IST`, about 2 minutes and 13 seconds before this commit's `09:56:46 IST` timestamp). Its content is a `[Window: opencode - final app - Visual Studio Code - at 2026-12-30T09:48:00]` focus marker with 14 backspaces, `[Window: Search - at 2026-12-30T09:48:36] W`, `[Window: opencode - final app - Visual Studio Code - at 2026-12-30T09:49:06]` with 19 `[LCONTROL]` presses and `B`, `[Window: Search - at 2026-12-30T09:49:14] W`, `[Window: opencode - final app - Visual Studio Code - at 2026-12-30T09:51:33]` with `[LCONTROL]BCOMMIT`, 11 backspaces, `[CAPSLOCK]v`, a backspace and `commit`, `[Window: New Tab - Google Chrome - at 2026-12-30T09:53:09]` with `waht[BACKSPACE][BACKSPACE]\[BACKSPACE][BACKSPACE]ha`, `[Window: Quick settings - at 2026-12-30T09:54:05]` with `12345678`, and `[Window: opencode - final app - Visual Studio Code - at 2026-12-30T09:54:33]` with `[LCONTROL]b`.
A new log `2026-12-29__21-04-30.log` (657 bytes, last written `2026-12-29 21:19:44 IST`) also appeared after the M17 changelog entry; the previous logs `2026-12-29__20-03-47.log` (1,312 bytes, `20:59:42 IST`) and `2026-12-29__19-02-54.log` (2,132 bytes) remained unchanged.
No keystrokes in the available logs correspond to writing the M18 Dart source or test files, which were written directly by the coding agent; the only commit-related text present is the `COMMIT`/`commit` fragment matching the user's `commit` request.
Keylogger logs remain local-only and were not staged or committed.

---

## [c9dd12b] - 2026-12-29 21:02:05 IST

- **Progression**: `7795609` --> `c9dd12b`
- **Old Commit Hash**: `7795609`
- **New Commit Hash**: `c9dd12b`
- **Timestamp (IST)**: `2026-12-29 21:02:05 IST`
- **Commit Message**: `feat(dashboard): add job role, city, experience and company size filters`

### Progression Summary
Implemented M17 (Create job role and city filters) offline-first in Flutter with `material_ui` by extending `DashboardScreen` (`lib/screens/dashboard_screen.dart`) with a "Segment filters" card placed between the welcome section and the salary overview. The card reuses the canonical `AppCard`, `AppButton` and `AppDropdownField` components and adds four frontend filters — Job role, City, Experience and Company size — each with an `All` default option; the selected values are stored as nullable filter state where `null` means `All`, and a Reset button (`dashboard-reset-filters-button`) restores the defaults.
The Recent activity section now renders the filtered sample records: entries are matched against every selected filter (role id, location id, experience minYears, company size id), the record count in the section subtitle updates accordingly, and the activity item keys follow the filtered list. With no filter selected, all sample records remain visible, so existing behavior is preserved.
Added `test/dashboard_screen_test.dart` coverage in a new `DashboardScreen segment filters` group (6 tests: filter controls render with `All` selected, role/city/experience/company-size selections update the visible records, and Reset restores the defaults). Pre-commit verification: `flutter analyze` (No issues found), `flutter test` (269/269 passed), `dart run test/models_smoke_test.dart` (passed, 22 sample objects / 8 models).

### Keylogger Report
The newest local log is `2026-12-29__20-03-47.log` (1,312 bytes, last written `2026-12-29 20:59:42 IST`, about 2 minutes and 26 seconds before this commit's `21:02:05 IST` timestamp). Its content is a `[Window: YouTube - at 2026-12-29T20:03:47]` focus marker with a `t` keystroke, `[Window: opencode - final app - Visual Studio Code - at 2026-12-29T20:10:33]` with Ctrl+B modifier bursts, `[Window: SOCS-Elite-WR-2027/25BCS007: Student repository - ARJUN MB - 25BCS007 - Google Chrome - at 2026-12-29T20:13:54]` with `co` and `uho` fragments plus backspaces, `[Window: opencode - final app - Visual Studio Code - at 2026-12-29T20:26:17]` with a `c_[BACKSPACE]ommet[BACKSPACE][BACKSPACE]it` commit-fragment correction, plus since the previous entry a burst of `[LCONTROL]` modifier presses, a `[Window: WhatsApp Beta - at 2026-12-29T20:34:06]` ctrl+c marker, and `[Window: opencode - final app - Visual Studio Code - at 2026-12-29T20:34:09]` ctrl+v and Ctrl+b modifier bursts.
Since the previous M16 changelog entry recorded 650 bytes at `20:26:29 IST`, the file grew by 662 bytes. The previous log `2026-12-29__19-02-54.log` remained unchanged at 2,132 bytes, and the log `2026-12-29__18-01-53.log` remained unchanged at 1,539 bytes.
No keystrokes in the available logs correspond to writing the M17 Dart source or test files, which were written directly by the coding agent; the only commit-related text present is the `commit` fragment matching the user's `commit` request.
Keylogger logs remain local-only and were not staged or committed.

---

## [cbe12f5] - 2026-12-29 20:27:08 IST

- **Progression**: `1c98693` --> `cbe12f5`
- **Old Commit Hash**: `1c98693`
- **New Commit Hash**: `cbe12f5`
- **Timestamp (IST)**: `2026-12-29 20:27:08 IST`
- **Commit Message**: `feat(tips): add negotiation tips screen`

### Progression Summary
Implemented M16 (Create negotiation tips screen) offline-first in Flutter with `material_ui` by adding `NegotiationTipsScreen` (`lib/screens/negotiation_tips_screen.dart`, standalone `Scaffold` + `AppTopBar` with title `Negotiation guide` / `Sample tips, pay bands & preparation`, or `embedded: true` body-only mode, never a sixth bottom-nav destination) plus three reusable widgets exported from `lib/widgets/negotiation_guide_cards.dart` via `lib/widgets/widgets.dart`: `NegotiationGuideTipCard` (category pill, priority label, optional bookmark `AppIconButton`, title, description, suggested script box, optional context note and applicability caption), `NegotiationMarketRangeCard` (segment label, median, `SalaryRangeBar` with the user's marker, full band text, `MarketIndicatorBadge`, estimated percentile and anchor advice, optional FX note) and `NegotiationPreparationCard` (step badge, title, detail, prompt box, optional done toggle).
Added pure-Dart `lib/utils/negotiation_playbook.dart` (no Flutter imports): `NegotiationPlaybook.filterTips` (priority-descending order with stable tie-break, non-mutating, `all`/`research`/`compensation`/`timing`/`saved` categories, `saved` filtered by saved ids, `relevantOnly` applicability filtering by `applicableRoles`), `NegotiationPreparationItem`/`sampleNegotiationPreparation` (six preparation steps), `validateSalary`/`parseValidSalary` salary validation, `convertRange` offline INR/GBP/USD range conversion preserving metadata, `indicatorFor`/`vsMedianLabel`, `ordinal` and `anchorAdvice` posture text; the screen wires role/city/experience/company-size/currency filters, salary input with validation, below/median/above band presets, marker positioning against segment ranges via `SalaryRangeBar`, category chips (`neg-filter-chip-*`, with `Saved (n)`), tip cards with bookmark toggles and `onSavedTipsChanged` snapshot, preparation toggles with progress counter and reset, an offline note, and an `Open benchmark` CTA (label shortened from `Open full benchmark` to fit 320px) — the Benchmark entry-point button label was similarly shortened from `Full negotiation guide` to `Open guide`.
Wired entry points without touching M10's five-tab shell: Home quick actions now push the M16 route through `DashboardScreen` `onOpenNegotiationTips` (standalone `DashboardScreen` still opens its tips sheet), `BenchmarkScreen` gained `onOpenNegotiationTips` with an `Open guide` button, and M16's `Open benchmark` button pops back and switches to the Benchmark tab in the shell.
Added `test/negotiation_tips_screen_test.dart` (33 tests covering pure playbook logic, reusable card rendering and interactions, screen filters/presets/initial values/embedded mode/hooks, Home/Benchmark shell push-pop integration, standalone DashboardSheet preservation and zero-overflow sweeps in light and dark at `320x568`, `360x640`, `640x360`, `840x500`, `1280x800`). Pre-commit verification: `flutter analyze` (No issues found), `flutter test` (263/263 passed), `dart run test/models_smoke_test.dart` (passed, 22 sample objects / 8 models).

### Keylogger Report
The newest local log is `2026-12-29__20-03-47.log` (650 bytes, last written `2026-12-29 20:26:29 IST`, about 39 seconds before this commit's `20:27:08 IST` timestamp). Its content contains a `[Window: YouTube - at 2026-12-29T20:03:47]` focus marker with a `t` keystroke, `[Window: opencode - final app - Visual Studio Code - at 2026-12-29T20:10:33]` with Ctrl+B modifier bursts, `[Window: SOCS-Elite-WR-2027/25BCS007: Student repository - ARJUN MB - 25BCS007 - Google Chrome - at 2026-12-29T20:13:54]` with `co` and `uho` fragments plus backspaces, and `[Window: opencode - final app - Visual Studio Code - at 2026-12-29T20:26:17]` with a `c_[BACKSPACE]ommet[BACKSPACE][BACKSPACE]it` commit-fragment correction.
Since the previous M15 changelog entry recorded 1,262 bytes at `19:42:13 IST`, the previous log `2026-12-29__19-02-54.log` grew by 870 bytes to 2,132 bytes with a `[Window: WhatsApp Beta - at 2026-12-29T19:58:04]` ctrl+c marker and trailing `[BACKSPACE]`/`/mocommit` corrections in the `[Window: opencode - final app - Visual Studio Code - at 2026-12-29T19:43:58]` commit-fragment line; the previous log `2026-12-29__18-01-53.log` remained unchanged at 1,539 bytes.
No keystrokes in the available logs correspond to writing the M16 Dart source or test files, which were written directly by the coding agent; the only commit-related text present is the `commit` fragment matching the user's `commit` request.
Keylogger logs remain local-only and were not staged or committed.

---

## [48754d0] - 2026-12-29 19:43:11 IST

- **Progression**: `43153dc` --> `48754d0`
- **Old Commit Hash**: `43153dc`
- **New Commit Hash**: `48754d0`
- **Timestamp (IST)**: `2026-12-29 19:43:11 IST`
- **Commit Message**: `feat(submission): add anonymous local salary submission form`

### Progression Summary
Implemented M15 (Create anonymous salary submission screen) offline-first in Flutter with `material_ui` by adding `AnonymousSalarySubmissionScreen` (`lib/screens/anonymous_salary_submission_screen.dart`, standalone `Scaffold` + `AppTopBar` or `embedded: true` body-only mode, never a sixth bottom-nav destination). The validated `Form` (`AutovalidateMode.onUserInteraction`, reset via fresh `GlobalKey<FormState>` generation) collects all five required areas — job role, city, experience range, company size and salary information (base salary, optional bonus, currency and yearly/monthly pay period) — and pairs it with an explicit anonymous-submission explanation card (`AppCard.accent`) stating that no name, email, phone, employer name or free-text note fields exist, that entries stay in local app memory for this session only (never uploaded, synced or emailed, cleared on app restart), and that local entries never overwrite bundled sample market medians. Styling reuses navy/teal/white tokens and canonical `AppCard`, `AppButton`, `AppDropdownField`, `AppTextField.currency` and `AppTopBar` components with `package:material_ui/material_ui.dart` imports only, zero new packages and zero network calls.
Added pure-Dart `lib/utils/anonymous_submission.dart` (no Flutter imports): `AnonymousSubmissionValidators` delegating to `BenchmarkFormValidators` for job role, city, company size, experience and salary bounds plus optional bonus (blank = 0, otherwise numeric, `>= 0` and `< 1,000,000,000`), currency (`INR`/`USD`/`GBP`) and annual/monthly pay-period rules, cross-field `areFieldsValid` and annualization helpers; `AnonymousSalarySubmission` value object (`isLocalOnly` always true, `totalCompensation`, `annualBaseSalary`/`annualBonus`/`annualTotalCompensation`, `toSalaryEntry()` annual conversion, defensive `toJson`/`fromJson` with a strict 10-key non-PII payload, `copyWith` and value equality); and session-local in-memory `AnonymousSubmissionStore` (`addSubmission` with defensive validation and unique ID generation plus injectable `clock`, unmodifiable newest-first `entries` snapshot, `removeById`, `clear`, role/city filters).
Screen interactions include two optional offline sample presets from `sampleSalaryEntries`, city-driven native currency auto-selection and fixed offline FX conversion of entered salary and bonus via `MarketBenchmark.convert` (skipped once the user manually overrides currency), a live total-compensation preview with annualized equivalent for monthly pay, navy hero confirmation card with local ID, session-local `Your local submissions` list with per-entry remove and `Clear all`, `Reset` that clears the form without deleting saved entries, optional `initial*` pre-fills, injectable shared `store` and `onSubmitted` callback. Added non-breaking entry point on `ProfileScreen` (`profile-anonymous-card` / `profile-anonymous-submit-button` and live `profile-anonymous-count`, optional `onOpenAnonymousSubmission` and `submissionStore` parameters) that pushes M15 sharing a Profile-owned session store and refreshes the count on return; `MainNavigationScreen` and its five `navItems` (Home, Benchmark, Compare, Trends at index 3, Profile) and M11/M12/M13/M14 screens are untouched.
Added `test/anonymous_salary_submission_screen_test.dart` (26 tests covering pure validators, model JSON/annualization and store invariants, widget rendering and privacy-field absence, validation error matrices, valid submit/callback/local list updates, FX auto-conversion and manual currency override, monthly annualization, presets, remove/clear-all/reset, pre-fills, store isolation, embedded mode, Profile and shell push/pop integration and hook overrides, and zero-overflow sweeps in light and dark at `320x568`, `360x640`, `640x360`, `840x500`, `1280x800` across initial, error and populated states and scrolled positions for M15, Profile and shell Profile). Pre-commit verification: `flutter analyze` (No issues found), `flutter test` (230/230 passed), `dart run test/models_smoke_test.dart` (passed, 22 sample objects / 8 models).

### Keylogger Report
The newest local log is `2026-12-29__19-02-54.log` (1,262 bytes, last written `2026-12-29 19:42:13 IST`, 58 seconds before this entry's `19:43:11 IST` timestamp).
Since the previous M14 changelog entry recorded 990 bytes at `19:26:55 IST`, the file grew by 272 bytes containing `[LCONTROL]v` modifier sequences, a `[LCONTROL]bvc[BACKSPACE][BACKSPACE]commit` fragment followed by `[LCONTROL]b` presses, and a `[Window: WhatsApp Beta - at 2026-12-29T19:42:12]` focus marker with six `[LCONTROL]` presses and a `c` fragment. The previous log `2026-12-29__18-01-53.log` remained unchanged at 1,539 bytes.
No keystrokes in the available logs correspond to writing the M15 Dart source or test files, which were written directly by the coding agent; the only commit-related text present is the `commit` fragment typed around the user's `commit` request.
Keylogger logs remain local-only and were not staged or committed.

---

## [4525050] - 2026-12-29 19:28:01 IST

- **Progression**: `02e49e7` --> `4525050`
- **Old Commit Hash**: `02e49e7`
- **New Commit Hash**: `4525050`
- **Timestamp (IST)**: `2026-12-29 19:28:01 IST`
- **Commit Message**: `feat(charts): add salary changes across experience roles and cities`

### Progression Summary
Implemented M14 (Create salary trends screen) offline-first in Flutter with `material_ui` by upgrading `TrendsScreen` (`lib/screens/trends_screen.dart`, tab index 3 of `MainNavigationScreen`) in place — avoiding a duplicate trends screen and leaving M10's five-tab `MainNavigationScreen` shell (`navItems` = Home, Benchmark, Compare, Trends, Profile) and `CompareScreen` Offer A vs B untouched. All charts use native Flutter components (`CustomPaint`/`CustomPainter`, widget bars, `FittedBox`, `Tooltip`, `Semantics`) with zero new packages and no network calls, styled with navy/teal/white theme tokens and canonical `AppCard`, `AppButton`, `AppDropdownField` and `NegotiationTipCard` components.
Added pure-Dart `lib/utils/salary_trends.dart`: `SalaryTrendDimension` (`experience` = `Experience levels`, `role` = `Job roles`, `city` = `Cities`), `TrendLineValueMode` (`level` = `Pay levels`, `percentChange` = `Change %`), `SalaryTrendFormat` signed `%`/amount helpers, `SalaryTrendSeries` (points, native vs display currency, `changeAmount`/`changePercent`, `percentChangeAt`, `valueFor`, `semanticSummary`), `TrendAxisRange` (clamped `fraction`/`valueAtFraction`, 5 even ticks, padded `fromValues` with `includeZero`/`floorAtZero`), `SalaryTrendComparisonDataset` (`labels`, `periodLabel`, `averageChangePercent`, `fastestGrowing`/`slowestGrowing`, `hasMixedCurrencies`, `axisRangeFor`) and `SalaryTrendData` offline builders (`datasetFor`, `defaultDataset`, `convertSeries`, `axisRangeFor`) over bundled `sample_data.dart` and `MarketBenchmark`. Experience comparisons apply segment-specific illustrative annual growth deltas (entry `+2.8pp`, mid `0pp`, senior `-1.0pp`, lead `-1.8pp`) and per-band phase keys while anchoring each series' last point to `MarketBenchmark.rangeFor` for that segment, so bands are not parallel lines and current pay matches Benchmark/distribution screens. Multi-city comparisons convert every point from its native currency (INR/GBP/USD) into one shared display currency via fixed offline FX (`MarketBenchmark.convert`, `MarketBenchmark.supportedCurrencies`).
Extended `MarketBenchmark` (`lib/utils/market_benchmark.dart`) additively with public `annualGrowthFor` and optional `experience`, `companySize`, `annualRateOverride` and `phaseKey` parameters on `trendSeries`; defaults reproduce the original mid-career large-company series bit-for-bit (asserted by exact point equality in tests).
Built two reusable chart widgets exported from `lib/widgets/widgets.dart`:
- `SalaryTrendLineChart` (`lib/widgets/salary_trend_line_chart.dart`): multi-series lines with `SalaryTrendLinesPainter` (grid, optional `%` zero baseline, selected-period guide, dashed/dotted line styles and distinct point markers, external series highlight muting), level and normalized `% change` modes on a shared axis, tappable legend chips (last visible series protected, `Show all` restore), tappable plot columns and x-axis labels (`onPeriodSelected`), a per-visible-series detail strip, `highlightedSeriesId`, `onDark`, light/dark theming and an explicit empty state.
- `SalaryChangeBarChart` (`lib/widgets/salary_change_bar_chart.dart`): horizontal period-change bars sharing `SalaryTrendLineChart`'s palette slots, showing group label, optional FX badge (`GBP → INR`, `USD → INR`), signed `%` change, magnitude bar fill, signed full currency delta and start → latest compact medians, plus tap selection (`onGroupSelected`, controlled `selectedGroupId` or `initialSelectedId`) and an exact start/latest/change detail strip, `onDark` and an empty state.
Expanded `TrendsScreen` with a `Salary changes by group` section (`Salary changes by experience level` / `job role` / `city`): Break down by pill selector (`trends-dimension-experience` / `-role` / `-city`), a contextual `Experience level` filter (`trends-m14-experience-dropdown`) for role and city comparisons, `Display currency` dropdown (`trends-currency-dropdown`, auto-follows the location's native currency until manually overridden), an offline FX note (`trends-fx-note`), a multi-series line card (`trends-salary-trend-line-chart`) with `Pay levels` / `Change %` mode pills (`trends-line-mode-level` / `trends-line-mode-percentChange`), a period-change bar card (`trends-salary-change-bar-chart`) whose row selection highlights the matching line (`highlightedSeriesId`), and a fastest/slowest/average insights strip (`trends-trend-insights-card`). All existing M10/M13 contracts are preserved (single `TrendBarChart` with `trends-bar-chart` and `trend-bar-*` bars, single `SalaryDistributionBarChart`, `trends-role-dropdown`, `trends-location-dropdown`, `trends-period-selector` with unique `6M`/`1Y`/`3Y` labels, `trends-summary-card`, `trends-current-median`, `trends-change-percent`, `trends-salary-distribution-card`/`chart`/`button` push and hook behavior, `trends-scroll` controller support and the single `Annual GBP` hero subtitle); the static `Annual median growth by role` progress card was replaced by the interactive M14 breakdowns.
Added `test/salary_trends_screen_test.dart` (28 tests covering pure math/FX/bit-identical defaults, both chart widgets including legend toggle/selection/modes/FX badges/empty/`onDark`, screen breakdown/currency/experience/horizon/mode/highlight interactions, preservation of M10/M13 Trends behaviors and CTA hooks, 5-tab shell integration, and zero-overflow sweeps in light and dark at `320x568`, `360x640`, `640x360`, `840x500`, `1280x800` including scrolled positions and long labels). Pre-commit verification: `flutter analyze` (No issues found), `flutter test` (204/204 passed), `dart run test/models_smoke_test.dart` (passed, 22 sample objects / 8 models).

### Keylogger Report
The newest local log is `2026-12-29__19-02-54.log` (990 bytes, last written `2026-12-29 19:26:55 IST`, about 66 seconds before this commit's `19:28:01 IST` timestamp).
Since the previous M13 changelog entry recorded 201 bytes at `19:08:19 IST`, the file grew by 789 bytes with bursts of `[LCONTROL]` modifier presses and `b` / `v` / `c` fragments (Ctrl+B / Ctrl+V / Ctrl+C style chords), `[Window: ...]` focus markers for `WhatsApp Beta` (`19:09:37`, `19:22:21`) and `opencode - final app - Visual Studio Code` (`19:09:45`, `19:22:49`), and trailing `commit` and `bcp[BACKSPACE]ommit` fragments matching the user's `commit` request. The previous log `2026-12-29__18-01-53.log` remained unchanged at 1,539 bytes.
No keystrokes in the available logs correspond to writing the M14 Dart source or test files, which were written directly by the coding agent; the only commit-related text present is the `commit` fragment typed around the user's commit request.
Keylogger logs remain local-only and were not staged or committed.

---

## [c31ed2f] - 2026-12-29 19:09:09 IST

- **Progression**: `6fa220b` --> `c31ed2f`
- **Old Commit Hash**: `6fa220b`
- **New Commit Hash**: `c31ed2f`
- **Timestamp (IST)**: `2026-12-29 19:09:09 IST`
- **Commit Message**: `feat(charts): add min average max salary distribution charts`

### Progression Summary
Implemented M13 (Create salary distribution chart) offline-first in Flutter with `material_ui`, using native Flutter chart components (`CustomPainter`/`CustomPaint`, widget bars, `FittedBox`, `Tooltip` and `Semantics`) with zero new dependencies and no network calls, reusing the navy/teal/white theme tokens and canonical `AppCard`, `AppButton`, `AppDropdownField` and `AppTopBar` components.
Added pure-Dart `lib/utils/salary_distribution.dart`: `SalaryDistributionMetric` (`Minimum`, `Average`, `Maximum` labels plus `Min`/`Avg`/`Max` short labels), `SalaryDistributionDimension` (`experience`, `companySize`, `role`, `city`), `SalaryDistributionPoint` (clamped invariants `0 <= min <= average <= max`, full/compact summaries, FX metadata), `SalaryDistributionDataset` (overall minimum, mean average, maximum and rounded `axisMax`), `SalaryDistributionScale` (`niceAxisMax` 1/1.2/1.5/2/... ceiling and clamped `fraction`/`barFraction`) and `SalaryDistributionData` builders over bundled `sample_data.dart` and `MarketBenchmark.rangeFor`. Average explicitly uses `SalaryRange.average` (`(min + max) / 2`, e.g. `₹17,00,000` for `sampleInrRange`) rather than `median` (`₹16,50,000`), and multi-city comparisons convert every group's min, average and max into the selected location's currency via fixed offline FX rates (`MarketBenchmark.convert`).
Built two reusable chart widgets exported from `lib/widgets/widgets.dart`:
- `SalaryDistributionBarChart` (`lib/widgets/salary_distribution_bar_chart.dart`): grouped min/avg/max columns on a shared rounded scale with `SalaryDistributionGridPainter` gridlines, compact currency y-axis ticks, `FittedBox` x-axis labels, tappable series legend chips (last active series protected, `Show all` restore), tappable/tooltip-enabled groups with full spoken `Semantics` summaries, an exact min/avg/max detail strip, light/dark/`onDark` theming and an empty state.
- `SalaryRangeDistributionChart` (`lib/widgets/salary_range_distribution_chart.dart`): horizontal min–max floating bands with average dot markers and an optional dashed reference-salary guide (`SalaryRangeBandPainter`), legend, scale header, per-row `Minimum`/`Average`/`Maximum` labelled values, native-currency conversion badges (e.g. `GBP → INR`), tooltips, optional row selection callback, light/dark theming and an empty state.
Added `SalaryDistributionScreen` (`lib/screens/salary_distribution_screen.dart`, standalone `AppTopBar` scaffold or `embedded: true`) with role/city/experience/company-size filters and `Reset`, a navy hero card with explicit `Minimum`/`Average`/`Maximum` full currency figures, dimension selector, overall dataset min/average/max strip with offline FX note, both reusable charts together, and a CTA pushing M12 `SalaryComparisonScreen` pre-filled with the segment's average salary (or an `onOpenSalaryComparison` override). Wired entry points without touching M10's five-tab `MainNavigationScreen` shell: an inline min/avg/max distribution card on `TrendsScreen` (`trends-salary-distribution-card` / `trends-salary-distribution-chart` / `trends-salary-distribution-button` plus `onOpenSalaryDistribution` hook, inheriting Trends role and city) and a `Salary distribution chart` button on `BenchmarkScreen` (`benchmark-salary-distribution-button` plus `onOpenSalaryDistribution` hook, pre-filled with current segment and entered pay as reference line). All M10, M11 and M12 keys, single `TrendBarChart` instance and Offer A vs Offer B behavior are preserved.
Added `test/salary_distribution_screen_test.dart` (27 tests covering pure math/invariants/FX, both chart widgets, legend toggling and selection, filters/dimension/reset sync, push/pop integration and hooks, 5-tab shell preservation, and zero-overflow sweeps in light and dark at `320x568`, `360x640`, `640x360`, `840x500`, `1280x800` including long labels and single/zero-spread groups). Pre-commit verification: `flutter analyze` (No issues found), `flutter test` (176/176 passed), `dart run test/models_smoke_test.dart` (passed, 22 sample objects / 8 models).

### Keylogger Report
The newest local log is `2026-12-29__19-02-54.log` (201 bytes, last written `2026-12-29 19:08:19 IST`, 50 seconds before this commit's `19:09:09 IST` timestamp).
Its content is a burst of `[LCONTROL]` modifiers with `b` key fragments (`[LCONTROL]b` followed by thirteen `[LCONTROL]` and `b`, then `commit`), ending with five `[LCONTROL]` presses and `b`. The previous log `2026-12-29__18-01-53.log` grew from 1,445 bytes (recorded in the prior changelog entry) to 1,539 bytes (+94 bytes, last written `2026-12-29 18:54:03 IST`) with one added focus marker `[Window: opencode - final app - Visual Studio Code - at 2026-12-29T18:54:02] [LCONTROL]v` (a paste into the editor terminal).
No keystrokes in the available logs correspond to writing the M13 Dart source or test files, which were written directly by the coding agent; the only commit-related text present is the literal `commit` fragment matching the user's commit request.
Keylogger logs remain local-only and were not staged or committed.

---

## [f726962] - 2026-12-29 18:51:19 IST

- **Progression**: `adebdf6` --> `f726962`
- **Old Commit Hash**: `adebdf6`
- **New Commit Hash**: `f726962`
- **Timestamp (IST)**: `2026-12-29 18:51:19 IST`
- **Commit Message**: `feat(benchmark): add salary benchmark form and market comparison screen`

### Progression Summary
Implemented M11 (Create salary benchmark screen) and M12 (Create salary comparison screen) offline-first in Flutter with `material_ui`, reusing the navy/teal/white theme tokens and canonical `AppCard`, `AppButton`, `AppDropdownField`, `AppTextField.currency`, `SalaryRangeBar`, `AppTopBar` and `MarketBenchmark` components without altering M10's five-tab `MainNavigationScreen` shell or `CompareScreen`'s Offer A vs Offer B behavior.
M11: built the single validated `Form` (`AutovalidateMode.onUserInteraction`) on `BenchmarkScreen` (`lib/screens/benchmark_screen.dart`) with Job role, City, Experience, Company size and Current annual salary fields backed by pure-Dart `BenchmarkFormValidators` (`lib/utils/benchmark_form_validators.dart`, covering required/selection checks, numeric parsing with comma separators, finite and `(0, 1,000,000,000)` bounds), sample preset cards from `sample_data.dart`, offline FX salary conversion when the city currency changes, `Run benchmark`, `Reset form` and preserved local snapshot saving and compare hooks.
M12: added pure-Dart `lib/utils/salary_comparison.dart` (`MarketSalaryIndicator` with exact labels `Below market`, `Market range`, `Above market` classified against `SalaryRange.min`/`max`; `SalaryComparisonDimension`; `MarketRangeComparison`; `SalaryComparisonData` multi-dimension sample range lists normalized via fixed offline FX rates into the entered salary's currency; and continuous clamped 3-zone `SalaryComparisonTrack` math) plus two canonical widgets exported from `widgets.dart`: `MarketIndicatorBadge` (icon + text label + optional % vs median caption, never color alone) and `SalaryComparisonBar` (three labelled zones, median tick and salary marker).
Added `SalaryComparisonScreen` (`lib/screens/salary_comparison_screen.dart`, standalone with `AppTopBar` or `embedded: true`) showing the user's salary with validated input, segment dropdowns, `Sample low` / `Sample mid` / `Sample high` quick fills and `Reset`, navy hero card, three highlighted indicator cards and a compare-across-market-ranges list (by job roles, cities, experience levels or company sizes) with tappable rows and tap-to-focus segment selection. Linked it from `BenchmarkScreen` (`Salary vs market ranges`, pre-filled with entered salary and segment) and `CompareScreen` (`Compare salary vs market ranges`, pre-filled with Offer A salary) via push routes with optional callback overrides.
Added `test/benchmark_screen_test.dart` and `test/salary_comparison_screen_test.dart` and updated `test/main_navigation_screen_test.dart` for the M11 salary validation message (`flutter analyze` clean, all 149 `flutter test` tests passing including all five-tab shell tests, and `dart run test/models_smoke_test.dart` passing with 22 sample objects and 8 models).

### Keylogger Report
The newest local log is `2026-12-29__18-01-53.log` (1,445 bytes, last written `2026-12-29 18:50:38 IST`, about 41 seconds before this commit's `18:51:19 IST` timestamp).
Since the previous M10 changelog entry recorded 662 bytes at `18:27:03 IST`, the file grew to 1,445 bytes with additional `[LCONTROL]` modifier presses, `bcommit` / `bco` / `b` fragments (including one `[BACKSPACE]` pair), `[LCONTROL]c` / `[LCONTROL]v` copy-paste sequences, and `[Window: ...]` focus markers for `WhatsApp Beta` (18:06:36, 18:26:55, 18:35:36, 18:50:38) and `opencode - final app - Visual Studio Code` (18:06:40, 18:27:01, plus Ctrl+V / Ctrl+B activity around 18:38:01). The tail ends with `[Window: WhatsApp Beta - at 2026-12-29T18:50:38]` and five `[LCONTROL]` presses plus `c`.
No keystrokes in the available logs correspond to writing the M11/M12 Dart source or test files, which were written directly by the coding agent; the only commit-related text present is the short `commit` fragments typed around the user's commit request.
Keylogger logs remain local-only and were not staged or committed.

---

## [59e2525] - 2026-12-29 18:27:45 IST

- **Progression**: `43a993f` --> `59e2525`
- **Old Commit Hash**: `43a993f`
- **New Commit Hash**: `59e2525`
- **Timestamp (IST)**: `2026-12-29 18:27:45 IST`
- **Commit Message**: `feat(navigation): add five-tab bottom navigation shell and screens`

### Progression Summary
Added `MainNavigationScreen` (`lib/screens/main_navigation_screen.dart`) as the primary post-login shell owning five destinations — Home, Benchmark, Compare, Trends and Profile — from one shared `navItems` list rendered through `AppBottomNav` on compact screens (`< 840px`) and `AppNavigationRail` on wide screens (rail at `>= 840px`, extended at `>= 1200px`), with one `AppTopBar` per tab.
Used `IndexedStack` with per-tab `ScrollController` instances so selected tab index, scroll offsets, text inputs, dropdown selections, switches and Home's locally added entries all survive tab switches; re-tapping the active tab smoothly scrolls back to top.
Refactored `DashboardScreen` to serve as the embedded Home tab body (plus standalone Home mode) with cross-tab shortcut callbacks to Benchmark, Compare, Trends and Profile, and moved Sign out to the new `ProfileScreen` tab with `pushAndRemoveUntil` reset to a fresh `LoginScreen` in `lib/main.dart`.
Built out the four remaining tabs offline-first with bundled sample data: `BenchmarkScreen` (role/location/experience/size filters, optional pay comparison, `AppCard.hero` + `SalaryRangeBar`, local snapshot save and negotiation tips), `CompareScreen` (Offer A vs Offer B base/bonus/equity editors, offline FX currency conversion, breakdown table, swap and native-currency market range cards), `TrendsScreen` (role/location filters, 6M/1Y/3Y horizons, cross-role growth bars and negotiation timing tip) and `ProfileScreen` (demo identity card, session-local switches, preferred-currency preview, reset defaults, offline-first privacy note and Sign out).
Shared math and widgets without duplication: pure-Dart `MarketBenchmark` (`lib/utils/market_benchmark.dart`) for deterministic sample ranges, percentiles, offline FX and trend series; `NegotiationTipCard` and `TrendBarChart` exported from `widgets.dart`. Updated `AppBottomNav` labels with single-line `FittedBox` scaling so `Benchmark` never wraps mid-word on 320px phones, and widened/made scrollable `AppNavigationRail` labels for compact rails.
Updated `test/dashboard_screen_test.dart` for Home-only `DashboardScreen` and added `test/main_navigation_screen_test.dart` (`flutter analyze` clean, all 118 `flutter test` tests passing, and `test/models_smoke_test.dart` passing).

### Keylogger Report
The newest local log is `2026-12-29__18-01-53.log` (662 bytes, last written `2026-12-29 18:27:03 IST`, about 42 seconds before this commit's `18:27:45 IST` timestamp).
Its contents consist of `[LCONTROL]` modifier presses, `bcommit` / `commit` fragments with backspaces, window-focus markers for `WhatsApp Beta` and `opencode - final app - Visual Studio Code`, and Ctrl+C / Ctrl+V sequences between `18:06:36` and `18:27:01 IST`. Since the previous M9 commit the file grew from 49 to 662 bytes with only these control-key and window-focus entries.
No keystrokes in the available logs correspond to writing the navigation shell, tab screens, shared helpers or test files, which were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [b69f359] - 2026-12-29 18:05:02 IST

- **Progression**: `a1583b7` --> `b69f359`
- **Old Commit Hash**: `a1583b7`
- **New Commit Hash**: `b69f359`
- **Timestamp (IST)**: `2026-12-29 18:05:02 IST`
- **Commit Message**: `feat(dashboard): add main dashboard with sample local data`

### Progression Summary
Added `DashboardScreen` (`lib/screens/dashboard_screen.dart`) built entirely from bundled `sample_data.dart` models with five sections: welcome header (greeting, initials avatar, role/city/sample pills), salary overview (`AppCard.hero` navy median card with position/confidence badges, min–median–max range bar and base pay / market rank stat tiles), quick actions (`Check pay`, `Add salary`, `Get tips`, `Market ranges`), navigation shortcuts (benchmark explorer, negotiation guide, saved salary entries sheet, profile & privacy), and recent activity (tappable sample `SalaryEntry` cards opening a local salary-breakdown bottom sheet with base/bonus/equity, total compensation, range bar and a sample negotiation script).
Chrome reuses `AppTopBar`, `AppLogoMark`, `AppIconButton`, and shared `AppBottomNav` / `AppNavigationRail` driven by one `DashboardScreen.navItems` list (rail at width >= 840px); Explore, Tips and Profile render working local sample tabs with optional callback overrides for every action.
Added pure-Dart `lib/utils/currency_formatter.dart` (`CurrencyFormatter` with INR lakh/crore and western K/M/B formatting, zero dependencies) and reusable `lib/widgets/salary_range_bar.dart` (`SalaryRangeBar` exported from `widgets.dart`) for reuse on future benchmark screens.
Wired `DashboardScreen` as the default post-login destination in `lib/main.dart` (replacing `_PostLoginPlaceholder`, with clean `onSignOut` stack reset to `LoginScreen` using the new route's live context) and added `test/dashboard_screen_test.dart` (`flutter analyze` clean, all 103 `flutter test` tests passing, and `test/models_smoke_test.dart` passing).

### Keylogger Report
The newest local log is `2026-12-29__18-01-53.log` (49 bytes, last written 2026-12-29 18:03:34 IST, which predates this commit's `18:05:02 IST` timestamp).
Its content is unchanged since the previous M8 commit: `[LCONTROL]` modifier presses followed by `bcommit`. No new keystrokes were logged between `18:03:34 IST` and this commit's `18:05:02 IST` timestamp.
No keystrokes in the available logs correspond to writing the dashboard source or test files, which were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [fd373f4] - 2026-12-29 18:04:13 IST

- **Progression**: `f3864cb` --> `fd373f4`
- **Old Commit Hash**: `f3864cb`
- **New Commit Hash**: `fd373f4`
- **Timestamp (IST)**: `2026-12-29 18:04:13 IST`
- **Commit Message**: `feat(forgot-password): add forgot-password screen with demo confirmation`

### Progression Summary
Added `ForgotPasswordScreen` (`lib/screens/forgot_password_screen.dart`) with `AppTextField` email input, shared `AuthValidators.email` validation, one-tap demo email autofill, keyboard Done submission and a frontend-only simulated delay.
On valid submission, switches in place via `AnimatedSwitcher` to a demo confirmation card showing the trimmed email, an explicit offline notice that no email was sent and no network request was made, plus `Edit email` (returns to the form with the email preserved) and `Back to sign in` actions, with optional `onResetRequested`, `onBack` and `onSignIn` hooks.
Reused shared `AuthScreenLayout`, `AppCard`, `AppButton` and theme tokens (no new duplicate layout/card components); narrow 320px button labels were sized to avoid RenderFlex overflow.
Wired Login's `Forgot password?` action in `lib/main.dart` to push `ForgotPasswordScreen` via `AppPageRoutes.fade` (`/forgot-password`), and added `test/forgot_password_screen_test.dart` (`flutter analyze` clean, 84 `flutter test` tests passing, and `test/models_smoke_test.dart` passing).

### Keylogger Report
The newest local log is `2026-12-29__18-01-53.log` (49 bytes, last written 2026-12-29 18:03:34 IST, just before this commit's `18:04:13 IST` timestamp).
Its entire content is `[LCONTROL]` modifier presses followed by `bcommit` (typed around the `commit` request in VS Code). The previous log `2026-12-29__17-31-16.log` also grew from 444 to 1080 bytes since the M7 commit, containing only VS Code and WhatsApp window-focus lines and Ctrl+C / Ctrl+V paste sequences between `17:43:50` and `17:53:22 IST`.
No keystrokes for implementing M8 Dart source or test files appear in the logs (agent file edits/tool calls do not emit OS keyboard events); all M8 source and tests were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [e56da0e] - 2026-12-29 17:43:02 IST

- **Progression**: `57df3c4` --> `e56da0e`
- **Old Commit Hash**: `57df3c4`
- **New Commit Hash**: `e56da0e`
- **Timestamp (IST)**: `2026-12-29 17:43:02 IST`
- **Commit Message**: `feat(register): add account registration screen with validation`

### Progression Summary
Added `RegisterScreen` (`lib/screens/register_screen.dart`) with full name, email, password and confirm password fields built on `AppTextField` (independent password visibility toggles on both password fields), `Form` validation and frontend-only demo submission (simulated loading delay, `onRegistered` callback or `pushReplacement` navigation / snackbar, and no real authentication or network calls).
Extracted shared validation into `lib/utils/auth_validators.dart` (`AuthValidators`: name, email, password, confirm password) and refactored `LoginScreen` to delegate to it; added an optional `Create account` link on `LoginScreen`.
Extracted the shared responsive navy hero + form scaffold into `lib/widgets/app_auth_layout.dart` (`AuthScreenLayout`, exported from `widgets.dart`), removed the duplicated private layout widgets from `login_screen.dart`, and wrapped `AppLogo.horizontal` text in `Flexible`.
Wired Login -> Register -> Login / post-login navigation in `lib/main.dart` and added `test/register_screen_test.dart` (`flutter analyze` clean, `flutter test` 73/73 passing).

### Keylogger Report
The newest local log is `2026-12-29__17-31-16.log` (444 bytes, last written 2026-12-29 17:42:54 IST, just before this commit's `17:43:02 IST` timestamp).
Appended content since the previous commit is limited to VS Code terminal input `commiy[BACKSPACE]t` and a Ctrl+C / Ctrl+V paste of `commit` at 2026-12-29T17:35:50 (from the previous M6 commit request), plus window-focus entries for VS Code and WhatsApp Beta.
No keystrokes for implementing M7 or for the current M7 `commit` prompt appear in the log content (agent file edits/tool calls do not emit OS keyboard events). All M7 source and tests were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [6496d65] - 2026-12-29 17:32:55 IST

- **Progression**: `75482d0` --> `6496d65`
- **Old Commit Hash**: `75482d0`
- **New Commit Hash**: `6496d65`
- **Timestamp (IST)**: `2026-12-29 17:32:55 IST`
- **Commit Message**: `feat(login): add responsive demo login screen with validation`

### Progression Summary
Added `LoginScreen` (`lib/screens/login_screen.dart`) as a responsive frontend-only sign-in UI with email and password fields, `Form`-based validation (empty/invalid email and password length), and the reusable `AppTextField` built-in password visibility toggle.
Included demo-only affordances: one-tap demo credential autofill (`demo@salaryscope.app`), simulated sign-in loading, forgot-password demo feedback, and no backend or network calls.
Implemented responsive layout (wide navy brand panel for tablet/desktop and compact single-column form for phones) with dark-theme-safe styling.
Updated `lib/main.dart` to route Splash → Onboarding → Login (push so Back returns to onboarding) and Login → post-login placeholder via replacement; added `test/login_screen_test.dart` and updated `test/onboarding_screen_test.dart` for the new flow (`flutter analyze` clean, `flutter test` 58/58 passing).

### Keylogger Report
The newest local log is `2026-12-29__17-31-16.log` (171 bytes, last written 2026-12-29 17:32:41 IST), which predates this commit's timestamp (`17:32:55 IST`).
It contains only Windows lock-screen and Microsoft Edge window-focus lines with a short digit sequence (`222008`), with no prompt/code/command keystrokes relevant to this login-screen implementation.
No keystrokes in the available logs correspond to writing the login screen or tests, which were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [b71d6b4] - 2026-12-29 15:36:05 IST

- **Progression**: `cc29d95` --> `b71d6b4`
- **Old Commit Hash**: `cc29d95`
- **New Commit Hash**: `b71d6b4`
- **Timestamp (IST)**: `2026-12-29 15:36:05 IST`
- **Commit Message**: `feat(onboarding): add four-page onboarding flow with navigation`

### Progression Summary
Added `OnboardingScreen` (`lib/screens/onboarding_screen.dart`) with a four-page `PageView` flow covering Salary Scope introduction, salary benchmarking, anonymous salary sharing and main features, plus Next, Back (top bar and swipe), Skip, tappable page indicators and a final Get started CTA.
Added immutable page content in `lib/screens/onboarding/onboarding_page_data.dart` and vector illustrations (`CustomPaint` + `AppCard`) in `lib/screens/onboarding/onboarding_illustrations.dart` with zero image or network dependencies.
Added reusable `AppPageIndicator` (`lib/widgets/app_page_indicator.dart`) and exported it via `lib/widgets/widgets.dart`.
Wired splash to transition to onboarding by default in `lib/main.dart` and updated `test/app_smoke_test.dart` accordingly.
Added `test/onboarding_screen_test.dart` (10 tests) and fixed a horizontal header overflow in the median snapshot card (`flutter analyze` clean and all 44 `flutter test` tests passing).

### Keylogger Report
The newest local log is `2026-12-29__15-04-12.log` (1338 bytes, last written 2026-12-29 15:35:48 IST), which predates this commit's timestamp (`15:36:05 IST`).
Its appended entries capture Ctrl modifier/CapsLock keystrokes, Ctrl+C/Ctrl+V in WhatsApp Beta and VS Code, and the word `COMMIT` typed into the opencode VS Code window.
No keystrokes in the available logs correspond to writing the onboarding, indicator or test Dart files, which were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [eb2cbb5] - 2026-12-29 15:26:49 IST

- **Progression**: `c345e90` --> `eb2cbb5`
- **Old Commit Hash**: `c345e90`
- **New Commit Hash**: `eb2cbb5`
- **Timestamp (IST)**: `2026-12-29 15:26:49 IST`
- **Commit Message**: `feat(splash): add branded splash screen with fade transition`

### Progression Summary
Added `SplashScreen` (`lib/screens/splash_screen.dart`) with a navy gradient backdrop, concentric scope rings, logo entrance animation, tagline, animated teal progress bar and offline/privacy note.
Added reusable `AppLogoMark` and `AppLogo` (`lib/widgets/app_logo.dart`) and exported them via `lib/widgets/widgets.dart` so future screens share the same branding.
Added `AppPageRoutes.fade` (`lib/navigation/app_routes.dart`) for cross-fade route transitions.
Wired splash as the `home` of `SalaryScopeApp` in `lib/main.dart` with optional `postSplashBuilder` and `splashDuration`, supporting both `nextScreenBuilder` route replacement and `onFinished` dynamic onboarding/login selection plus async `initialize` gating.
Added `test/splash_screen_test.dart` and updated `test/app_smoke_test.dart` (`flutter analyze` and `flutter test` with 35 tests passed).

### Keylogger Report
The newest local log is `2026-12-29__15-04-12.log` (1089 bytes, last written 2026-12-29 15:26:34 IST), which predates this checkpoint's commit timestamp.
Its appended entries capture chat prompt typing (the word `commit` in the opencode VS Code window) and Ctrl modifier/CapsLock keystrokes, not Dart source code.
No keystrokes in the available logs correspond to writing the splash screen, logo or route Dart files, which were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [9c40b63] - 2026-12-29 15:21:05 IST

- **Progression**: `cee2dba` --> `9c40b63`
- **Old Commit Hash**: `cee2dba`
- **New Commit Hash**: `9c40b63`
- **Timestamp (IST)**: `2026-12-29 15:21:05 IST`
- **Commit Message**: `feat(widgets): add reusable UI components built on design system`

### Progression Summary
Added a reusable component library under `lib/widgets/` with a barrel export, avoiding duplicate widgets through shared variant enums and named factory constructors.
Implemented `AppButton` and `AppIconButton`, `AppTextField` (including search and currency factories) and `AppDropdownField`, and `AppCard` with standard, elevated, accent, navy hero and outlined variants.
Implemented `AppTopBar` and shared `AppNavItem` destinations driving both `AppBottomNav` and `AppNavigationRail` for mobile and wide layouts.
Implemented loading components: `AppLoadingIndicator` (reused in buttons and overlays), `AppLoadingOverlay`, and reduced-motion-aware `AppSkeleton`.
Added `tealAccentCardDark` to `lib/theme/app_decorations.dart` and 18 widget tests in `test/app_widgets_test.dart` (`flutter analyze` and `flutter test` with 27 total tests passed).

### Keylogger Report
The newest local log is `2026-12-29__15-04-12.log` (580 bytes, last written 2026-12-29 15:20:48 IST), which predates this checkpoint's commit timestamp.
Its entries capture chat prompt typing (the word `commit` typed into the opencode VS Code window) and Ctrl modifier/copy-paste keystrokes, not Dart source code.
No keystrokes in the available logs correspond to writing the Dart widget files, which were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---

## [ba9e848] - 2026-12-29 15:08:59 IST

- **Progression**: `130f97f` --> `ba9e848`
- **Old Commit Hash**: `130f97f`
- **New Commit Hash**: `ba9e848`
- **Timestamp (IST)**: `2026-12-29 15:08:59 IST`
- **Commit Message**: `feat(theme): establish navy, teal and white design system`

### Progression Summary
Added a complete navy blue, teal and white design system under `lib/theme/`.
Defined brand color tokens, light and dark Material 3 color schemes, and typography with tabular figures for salary amounts.
Added 4pt spacing and radius tokens, reusable button styles, and card and input decorations.
Wired `AppTheme.light` and `AppTheme.dark` into `lib/main.dart` and added theme unit and widget tests (`flutter analyze` and `flutter test` both passed).

### Keylogger Report
The newest local log is `2026-12-29__15-04-12.log` (51 bytes, last written 2026-12-29 15:05:17 IST), which predates this checkpoint's commit timestamp.
It holds a single short line of terminal command input with modifier and backspace keystrokes, not theme source code.
No keystrokes in the available logs correspond to writing the Dart theme files, which were written directly by the coding agent.
Keylogger logs remain local-only and were not staged or committed.

---
