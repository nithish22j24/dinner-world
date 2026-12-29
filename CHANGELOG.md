# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [93177f2] - 2026-12-29 15:50:03 IST

- **Progression**: `63c3330` --> `7604fdc` --> `93177f2`
- **Old Commit Hash**: `63c3330` (changelog commit: `7604fdc`)
- **New Commit Hash**: `93177f2`
- **Timestamp (IST)**: `2026-12-29 15:50:03 IST`
- **Commit Message**: `fix(test): account for off-screen meal plan items`

### Progression Summary
Adjusted test expectations to account for lazy rendering of off-screen list items.
Removed a test tap on a meal-plan control that was not built in the viewport.
Kept coverage for saved meal data, dish removal, and clearing persisted data.

### Keylogger Report
No `.log` file was present in `setup/keylogger/Windows/logs/`.
No keylogger data was available to compare against this commit.
This commit only changes Flutter widget tests.

---

## [63c3330] - 2026-12-29 15:43:48 IST

- **Progression**: `5b96bf9` --> `05716e3` --> `63c3330`
- **Old Commit Hash**: `5b96bf9` (changelog commit: `05716e3`)
- **New Commit Hash**: `63c3330`
- **Timestamp (IST)**: `2026-12-29 15:43:48 IST`
- **Commit Message**: `fix(ui): keep dish form state through dialog dismissal`

### Progression Summary
Removed the external text controller from the dish dialog.
The validated form now saves its value before dismissal.
This avoids disposing dialog input state during the closing animation.

### Keylogger Report
No `.log` file was present in `setup/keylogger/Windows/logs/`.
No keylogger data was available to compare against this commit.
This commit only changes the dish editing dialog.

---

## [5b96bf9] - 2026-12-29 15:40:38 IST

- **Progression**: `77a51a6` --> `94500f2` --> `5b96bf9`
- **Old Commit Hash**: `77a51a6` (changelog commit: `94500f2`)
- **New Commit Hash**: `5b96bf9`
- **Timestamp (IST)**: `2026-12-29 15:40:38 IST`
- **Commit Message**: `fix(test): use project Material exports`

### Progression Summary
Replaced the deprecated Flutter Material test import with the project's `material_ui` package.
Kept Material widget types available for test finder references.
Addressed the deprecation error that halted analysis before tests and APK builds.

### Keylogger Report
No `.log` file was present in `setup/keylogger/Windows/logs/`.
No keylogger data was available to compare against this commit.
This commit only changes the widget test import.

---

## [77a51a6] - 2026-12-29 15:38:08 IST

- **Progression**: `ed42625` --> `f52cbad` --> `77a51a6`
- **Old Commit Hash**: `ed42625` (changelog commit: `f52cbad`)
- **New Commit Hash**: `77a51a6`
- **Timestamp (IST)**: `2026-12-29 15:38:08 IST`
- **Commit Message**: `fix(test): use valid Flutter widget finders`

### Progression Summary
Updated widget tests to find form inputs using Flutter's supported widget finder.
Imported Material widgets for form and dropdown type references.
Addressed six analyzer errors so CI can proceed to the test and build steps.

### Keylogger Report
No `.log` file was present in `setup/keylogger/Windows/logs/`.
No keylogger data was available to compare against this commit.
This commit only changes Flutter widget tests.

---

## [ed42625] - 2026-12-29 15:35:09 IST

- **Progression**: `dfdee1a` --> `24cf360` --> `ed42625`
- **Old Commit Hash**: `dfdee1a` (changelog commit: `24cf360`)
- **New Commit Hash**: `ed42625`
- **Timestamp (IST)**: `2026-12-29 15:35:09 IST`
- **Commit Message**: `fix(ci): quote cache settings in workflow`

### Progression Summary
Quoted the Flutter cache key and path values to correct the invalid workflow YAML.
Kept the analysis, test, web build, release APK build, and artifact upload steps.
This fixes the workflow parsing error that prevented any job from starting.

### Keylogger Report
No `.log` file was present in `setup/keylogger/Windows/logs/`.
No keylogger data was available to compare against this commit.
This commit only changes GitHub Actions workflow configuration.

---

## [dfdee1a] - 2026-12-29 14:43:01 IST

- **Progression**: `e30188f` --> `0d58425` --> `dfdee1a`
- **Old Commit Hash**: `e30188f` (changelog commit: `0d58425`)
- **New Commit Hash**: `dfdee1a`
- **Timestamp (IST)**: `2026-12-29 14:43:01 IST`
- **Commit Message**: `feat: add dinner planner and APK build workflow`

### Progression Summary
Replaced the RainWater starter with the Dinner Idea Wheel Flutter app.
Added validated favourites, random dinner picks, and a Monday-Sunday plan with local persistence.
Added widget tests, app branding, and GitHub Actions checks.
Actions now builds the release APK and uploads it as a downloadable artifact.

### Keylogger Report
No `.log` file was present in `setup/keylogger/Windows/logs/`.
No keylogger data was available to compare against this commit.
The committed changes cover Flutter app code, documentation, and GitHub Actions.

---

## [e30188f] - 2026-12-29 12:09:10 IST

- **Progression**: `66c7859` --> `d0e0a08` --> `e30188f`
- **Old Commit Hash**: `d0e0a08`
- **New Commit Hash**: `e30188f`
- **Timestamp (IST)**: `2026-12-29 12:09:10 IST`
- **Commit Message**: `feat(ui): add app shell and navigation`

### Progression Summary
Created the Flutter Android and web scaffold for the RainWater Calculator.
Added a Material 3 app shell with bottom navigation and light/dark theme foundations.
Captured the first working dashboard state and added a navigation widget test.

### Keylogger Report
No keylogger log file is currently available in setup/keylogger/Windows/logs/.
No keylogger activity could be compared with this M1 app-shell checkpoint.
The keylogger remains source-only and is not being reported as running or logging.

---

## [66c7859] - 2026-12-29 12:09:10 IST

- **Progression**: `050b375` --> `66c7859`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `66c7859`
- **Timestamp (IST)**: `2026-12-29 12:09:10 IST`
- **Commit Message**: `docs: add RainWater Calculator implementation plan`

### Progression Summary
Defined the RainWater Calculator goal, screens, navigation, and offline persistence model.
Added milestones for the app shell, calculator, history, dashboard, guide, settings, and verification.
Recorded the target six screenshots and identified Flutter SDK and Android toolchain as setup risks.

### Keylogger Report
No keylogger log file is currently available in setup/keylogger/Windows/logs/.
No keylogger activity could be compared with this documentation-only checkpoint.
The keylogger remains source-only and is not being reported as running or logging.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
