# Salary Scope

Salary Scope is an offline-first Flutter mobile app for tracking personal salary and
compensation. It helps salaried employees and contractors understand their monthly
take-home pay, see how gross earnings split into components, and follow deductions and
pay trends over time.

> M01 baseline: no app code exists yet. The purpose and features below define the
> scope to be confirmed and broken into milestones in `IMPLEMENTATION_PLAN.md` (M02).

## App purpose

- **Statement:** A personal salary tracker for people who want a clear, private view of
  what they earn, what is deducted, and how their take-home pay changes month to month.
- **Outcome:** Open the app to see the current month's net pay at a glance, record or
  edit a payslip in a few taps, and browse monthly history and breakdowns — entirely
  offline, with no account or login required.

## Proposed frontend features

| Area | Feature |
|---|---|
| Overview | Current-month net/take-home pay, gross vs deductions summary, month selector, recent entries |
| Payslips | Add, edit and delete salary records with earnings items (base, bonus, allowance, overtime) and deductions (tax, provident fund, insurance, other), plus date and notes |
| Insights | Month-by-month take-home trend, earnings/deduction category breakdown, comparison with the previous month, year-to-date totals and averages |
| Settings | Display currency, theme mode (system/light/dark), local data export/import and reset |
| Chrome/Android | Material 3 light + dark themes, responsive layout, bottom navigation (Overview, Payslips, Insights, Settings) |

## Non-goals

No login, cloud sync, employer/payroll administration, bank integrations, or tax filing.
All data stays on the device (offline-first).

## Template conventions

The reusable Flutter template lives in [`Common-Template/`](Common-Template/) and is
kept intact as a nested repository:

| Folder | Role |
|---|---|
| `Common-Template/Source-Code/` | Flutter project; all `flutter` commands run from here |
| `Common-Template/setup/` | Commit-progression agent, `AGENTS.md`, `COMMIT_COMMAND.md`, Windows keylogger |
| `Common-Template/assets/screenshots/` | Numbered development screenshots (`NN-short-name.png`) |
| `Common-Template/apk/` | Release `.apk` / `.aab` copied here after build (generated, not hand-edited) |

`Common-Template/PROMPT.md` defines the five-step build workflow: audit → implementation
plan → structure and first push → milestone implementation with analyze/test/screenshots →
release artifacts and final report. `Common-Template/opencode.json` wires the nested
commit skill and `/commit` command without duplicating `.agents/` at the template root.

## Quick start (after M03 scaffolds the app)

```powershell
cd Common-Template\Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run                     # connected Android device / emulator
```

## Milestones

| Milestone | Status | Scope |
|---|---|---|
| M01 | Done | Audit template, tooling and git state; define Salary Scope purpose and frontend scope |
| M02 | Planned | Write `IMPLEMENTATION_PLAN.md` (screens, data model, theme, milestones, verification) |
| M03–M06 | Planned | Scaffold and implement the Flutter app incrementally per `Common-Template/PROMPT.md` |

See [docs/M01-PROJECT-AUDIT.md](docs/M01-PROJECT-AUDIT.md) for the full audit record.
