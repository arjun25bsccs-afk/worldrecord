# M01 — Project audit & Salary Scope baseline

**Commit:** `chore: inspect the Flutter template and define Salary Scope scope`
**Date:** 2026-12-29
**Repository:** `final app` (root, branch `master`; `Common-Template/` is a nested git repo on `main`)

## 1. Template audit

### File tree (excluding `.git/` and build junk)

```text
Common-Template/
├── .gitignore
├── CHANGELOG.md
├── PROMPT.md
├── README.md
├── opencode.json
├── apk/
│   └── README.md
├── assets/
│   ├── README.md
│   └── screenshots/
│       └── .gitkeep
├── setup/
│   ├── AGENTS.md
│   ├── COMMIT_COMMAND.md
│   ├── README.md
│   ├── .agents/skills/commit-progression-changelog-builder/
│   │   ├── SKILL.md
│   │   └── scripts/update_changelog.py
│   └── keylogger/
│       ├── README.md
│       └── Windows/
│           ├── build.ps1, check.ps1, run.ps1
│           ├── klog_main.cpp
│           ├── klog_main.exe          (untracked local binary)
│           └── logs/
│               ├── .gitkeep
│               └── 2026-12-29__*.log  (untracked local session logs)
└── Source-Code/
    └── README.md
```

### Requested Flutter items — actual state

| Item | Status | Finding |
|---|---|---|
| Flutter project structure | Placeholder only | `Source-Code/` contains only `README.md` with `flutter create . --project-name <your_app> --org com.example --platforms=android,web` instructions; no `lib/`, `pubspec.yaml`, `android/`, `web/`, or `test/` yet |
| `pubspec.yaml` | Missing | Will be generated in M03 when the Flutter project is scaffolded |
| Routes / navigation | Missing | No `MaterialApp`, route table, or bottom navigation yet |
| Theme | Missing | No Material 3 light/dark theme or `ThemeData` defined yet |
| Assets | Ready, empty | `assets/README.md` and `assets/screenshots/.gitkeep` exist; no screenshots captured yet (M01 produces none — no runnable app) |
| Current screens | None | No screens exist; only the template documentation and setup scaffolding are present |

### Tooling check

| Tool | Status | Evidence |
|---|---|---|
| Flutter | PASS | `Flutter 3.50.3 • channel stable`, Dart `3.14.3`, DevTools `2.61.0` |
| Git | PASS | `git version 2.56.1.windows.2` |
| Python | MISSING | Microsoft Store alias only; `python --version` reports "Python was not found" |
| `adb` | MISSING | Not on `PATH`; no Android device/emulator connectivity check possible |
| OpenCode config | PASS | `Common-Template/opencode.json` registers `./setup/.agents/skills`, `setup/AGENTS.md`, and `/commit` |

### Agent wiring check

| Path | Status |
|---|---|
| `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md` | Present |
| `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py` | Present |
| `setup/AGENTS.md`, `setup/COMMIT_COMMAND.md`, `opencode.json` | Present |
| `setup/keylogger/Windows/logs/.gitkeep` | Present |
| Root `.agents/`, `keylogger/`, `.opencode/commands/` | Absent by design (single copy under `setup/`) |

### Git state

- Root repo `final app`: branch `master`, no commits yet, `origin` =
  `https://github.com/arjun25bsccs-afk/final-mobile-app-.git`. `Common-Template` is already
  staged as a gitlink pointing at `050b375`.
- `Common-Template`: branch `main`, `origin` =
  `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`, HEAD `050b375` (`.gitingore update`).
  Untracked local files: `setup/keylogger/Windows/klog_main.exe` and two
  `setup/keylogger/Windows/logs/2026-12-29__*.log` files.
- Note: commit `050b375` removed `*.log` and `klog_main.exe` from `Common-Template/.gitignore`,
  so those local artifacts appear as untracked. They were **not** staged or committed in M01;
  session keystroke logs are local-only data and should stay out of Git.

## 2. Defined scope — Salary Scope

### Purpose and audience

Salary Scope is a private, offline-first salary and compensation tracker for salaried
employees and contractors. It turns payslip numbers into an understandable monthly view:
gross pay, itemised earnings, deductions, and take-home pay, plus trends across months.
No account, server, or network access is required.

### Frontend feature set (proposed baseline for M02 plan)

1. **Overview / Dashboard** — selected month's net pay headline, gross vs deductions,
   compact category breakdown, recent payslips, quick "Add payslip" action.
2. **Payslips** — create/edit/delete monthly salary records with itemised earnings
   (base, bonus, allowance, overtime) and deductions (tax, provident fund, insurance,
   other), pay date, and notes; validation for amounts and month.
3. **Insights** — month-by-month net pay trend, earnings vs deductions split, previous-month
   comparison, year-to-date totals and monthly averages.
4. **Settings** — display currency, theme mode (system/light/dark), local JSON
   export/import, and clear-data confirmation.
5. **Shell & theming** — Material 3 light + dark themes, bottom navigation (Overview,
   Payslips, Insights, Settings), responsive layout for Android and Chrome web preview.

### Data and persistence direction

- Local-only models: `SalaryEntry` (id, month/year, pay date, currency, earnings and
  deduction `PayComponent` lists, notes) and `AppSettings` (currency, theme mode).
- All derived values (gross, total deductions, net, trends) computed from local records.
- Persistence via on-device storage (e.g. `shared_preferences` or a local JSON file in the
  app documents directory); offline-first, no backend, no login.

### Non-goals

Employer/payroll administration, multi-user accounts, cloud sync, bank/payslip-PDF
integrations, and tax filing or legal advice.

### Template conventions preserved

- Four-folder template contract under `Common-Template/`: `Source-Code/`, `setup/`,
  `apk/`, `assets/`; no duplicated `.agents/` or `keylogger/` at the template root.
- `PROMPT.md` five-step workflow, commit checkpoints, numbered screenshots
  (`assets/screenshots/NN-short-name.png`), and `CHANGELOG.md` progression entries.
- Never commit secrets or `android/local.properties`; never force-push; never fabricate
  analyze/test results, screenshots, or keylogger reports.
- M01 changes only root documentation; `Common-Template/` is left unmodified at `050b375`
  so the working template stays intact.

## 3. M01 verification

- [x] Inspected template tree, `PROMPT.md`, `setup/` wiring, `opencode.json`, `.gitignore`, `CHANGELOG.md`.
- [x] Confirmed `Source-Code/` has no `pubspec.yaml`, routes, theme, assets, or screens yet.
- [x] Checked Flutter, Git, Python, `adb`, and OpenCode config; recorded PASS / MISSING above.
- [x] Documented Salary Scope purpose, proposed frontend features, data direction, and non-goals in `README.md` and this file.
- [x] Verified no secrets, local properties, keylogger binaries, or keystroke logs are staged.
- [x] `flutter analyze` / `flutter test`: not run (no Dart project exists yet; first run in M03).

## 4. Next step (M02)

Write `IMPLEMENTATION_PLAN.md` at the repo root from the scope above: screens and bottom
navigation, data model and local persistence, Material 3 light/dark theme, `lib/` folder
structure, milestones M1–M6 with one screenshot each, and verification steps
(`flutter analyze`, `flutter test`).
