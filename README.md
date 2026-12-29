<<<<<<< HEAD
# Salary Scope

Salary Scope is an offline-first Flutter app for **salary benchmarking and negotiation
insights**. It lets users enter their compensation, compare it against market ranges for
their job role, location, experience and company size, and see practical negotiation tips.

> M02 status: core Dart models are implemented in `lib/models/`; the Flutter UI
> (screens, routes, theme) is scaffolded in later milestones.

## App purpose

- **Statement:** A private salary benchmarking companion for employees and contractors
  who want to know how their pay compares to the market for their role, location,
  experience and company size, and how to negotiate effectively.
- **Outcome:** Open the app, enter or select a salary entry, see the market range,
  percentile and difference from the median for that slice, and read prioritized
  negotiation tips — entirely offline, with no account or login required.

## Frontend features (proposed)

| Area | Feature |
|---|---|
| Benchmark | Compare a `SalaryEntry` against a `SalaryRange` for a `JobRole`, `Location`, `ExperienceRange` and `CompanySize`; show percentile, median difference and confidence |
| Salary entry | Add/edit base salary, bonus and equity, currency and pay period with safe numeric parsing |
| Insights | Earnings breakdown, market position (below market / competitive / above market), sample size and data freshness |
| Negotiation tips | Role-aware, priority-ordered `NegotiationTip` cards with suggested scripts |
| Shell & theming | Material 3 light + dark themes, responsive layout for Android and Chrome web preview, bottom navigation |

## Non-goals

No login, cloud sync, employer/payroll administration, bank integrations, or tax filing.
Sample benchmark figures are illustrative offline data until a dataset is bundled.

## Data models (`lib/models/`)

| Model | Responsibility |
|---|---|
| `SalaryEntry` | A compensation observation: role, location, experience, company size, base/bonus/equity, currency, period, notes |
| `JobRole` | Job title, family, seniority level and description |
| `Location` | City, country, region, cost-of-living index, remote-friendliness |
| `ExperienceRange` | Years-of-experience bucket with label and containment check |
| `CompanySize` | Employee-count band with label and containment check |
| `SalaryRange` | Min/max/median, currency, period, sample size, timestamp |
| `BenchmarkResult` | Entry vs range outcome: percentile, difference, market position, confidence and tips |
| `NegotiationTip` | Role-aware guidance with category, priority and suggested script |

All models are pure Dart with zero external dependencies, defensive `fromJson` parsing,
sensible defaults, `toJson`, `copyWith`, value equality and sample objects in
`lib/models/sample_data.dart`.

## Template conventions

The reusable Flutter template lives in [`Common-Template/`](Common-Template/) and is
kept intact as a nested repository:

| Folder | Role |
|---|---|
| `Common-Template/Source-Code/` | Template Flutter project; all `flutter` commands run from here |
| `Common-Template/setup/` | Commit-progression agent, `AGENTS.md`, `COMMIT_COMMAND.md`, Windows keylogger |
| `Common-Template/assets/screenshots/` | Numbered development screenshots (`NN-short-name.png`) |
| `Common-Template/apk/` | Release `.apk` / `.aab` copied here after build (generated, not hand-edited) |

`Common-Template/PROMPT.md` defines the five-step build workflow: audit → implementation
plan → structure and first push → milestone implementation with analyze/test/screenshots →
release artifacts and final report. `Common-Template/opencode.json` wires the nested
commit skill and `/commit` command without duplicating `.agents/` at the template root.

App-specific source code lives at the repository root (`lib/`, `test/`, `pubspec.yaml`)
so it is versioned in the Salary Scope repository while the template stays reusable.

## Quick start (after UI scaffolding)

```powershell
flutter pub get
dart analyze
dart run test/models_smoke_test.dart
flutter run -d chrome --web-port=8080
flutter run                     # connected Android device / emulator
```

## Milestones

| Milestone | Status | Scope |
|---|---|---|
| M01 | Done | Audit template, tooling and git state; define initial scope |
| M02 | Done | Define pure-Dart benchmarking models with safe parsing, defaults and sample objects |
| M03+ | Planned | Flutter project UI, routes, theme and incremental feature milestones per `Common-Template/PROMPT.md` |

See [docs/M01-PROJECT-AUDIT.md](docs/M01-PROJECT-AUDIT.md) and
[docs/M02-DART-MODELS.md](docs/M02-DART-MODELS.md) for details.
=======
# final-mobile-app-
>>>>>>> 012c031048a1a0517f1f178c206e45c5a484cceb
