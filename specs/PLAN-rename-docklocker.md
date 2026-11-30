# PLAN — Rename "Big DockLocker" to "DockLocker"

## Problem

The product is advertised as **Big DockLocker** everywhere a user sees it:
the `/Applications` bundle (`BigDockLocker-arm64.app`), the Spotlight/Launchpad
label (truncated to `BigDockLocker-…` because of the `-arch` suffix in the
filename), the Dashboard window title (`Big DockLocker Dashboard`), and the
DMG filename (`BigDockLocker-apple-silicon-mac.dmg`).

The user wants a single, arch-independent, "Big"-less identity:

- Bundle in `/Applications`:  **`DockLocker.app`**  (one name for arm64 and intel)
- Display name everywhere:    **`DockLocker`**
- DMG:                        **`DockLocker-apple-silicon-mac.dmg`** / **`DockLocker-intel-mac.dmg`**

Scope is the whole product identity, not only the display label — see
decision log below.

## Decisions (approved)

1. **Rename everything to `DockLocker`**, including the internal bundle
   identifier `com.danielvm.BigDockLocker` → `com.danielvm.DockLocker`.
   - Consequence: the Accessibility TCC grant will NOT carry over. The user
     must re-add `DockLocker.app` to System Settings → Privacy & Security
     → Accessibility after the first install of the renamed build.
   - Consequence: the unified-log subsystem becomes
     `com.danielvm.DockLocker`; `log show --predicate` queries against the
     old subsystem won't match past sessions of the renamed build.
   - Consequence: the heartbeat/events files live under
     `~/Library/Logs/DockLocker/` from this build forward. No automatic
     migration — the user already cleared `~/Library/Logs/BigDockLocker/`
     before this change.
2. **Ship via branch → PR → semantic-release.** This becomes a **MAJOR**
   bump because existing installs lose their Accessibility grant and log
   history is not migrated. `.releaserc.json` uses the default (angular)
   preset, which only reads the `BREAKING CHANGE:` footer — a `!` in the
   header is not parsed — so headers carry no `!` and the footer goes on
   the identity commit.
3. **Repo name on GitHub stays `big-dock-locker`.** External link hygiene;
   out of scope. A follow-up can rename it if desired.

## Inventory — what the rename touches

### App identity (visible on screen)

| Where                                | From                                    | To                                |
|--------------------------------------|-----------------------------------------|-----------------------------------|
| `Info.plist` `CFBundleIdentifier`    | `com.danielvm.BigDockLocker`            | `com.danielvm.DockLocker`         |
| `Info.plist` `CFBundleName`          | `Big DockLocker`                        | `DockLocker`                      |
| `Info.plist` `CFBundleExecutable`    | `BigDockLocker`                         | `DockLocker`                      |
| `Info.plist` `NSAccessibilityUsageDescription` | "Big DockLocker needs…"       | "DockLocker needs…"               |
| `BigDockLocker.swift` window title   | `Big DockLocker Dashboard`              | `DockLocker Dashboard`            |
| `BigDockLocker.swift` menu-bar icon  | `accessibilityDescription: "Big DockLocker"` | `"DockLocker"`                |
| `DashboardView.swift` header `Text`  | `"Big DockLocker"`                      | `"DockLocker"`                    |
| `DashboardView.swift` permission copy| "Big DockLocker needs permission…"      | "DockLocker needs permission…"    |

### Source layout (compile units)

| From                                    | To                                |
|-----------------------------------------|-----------------------------------|
| `Package.swift` target `"BigDockLocker"` | target `"DockLocker"`             |
| `Package.swift` test target `"BigDockLockerTests"` | `"DockLockerTests"`     |
| `Sources/BigDockLocker/`                | `Sources/DockLocker/`             |
| `Sources/BigDockLocker/BigDockLocker.swift`      | `Sources/DockLocker/DockLocker.swift`       |
| `Sources/BigDockLocker/BigDockLockerEngine.swift` | `Sources/DockLocker/DockLockerEngine.swift` |
| `Sources/BigDockLocker/BigDockLockerViewModel.swift` | `Sources/DockLocker/DockLockerViewModel.swift` |
| `Tests/BigDockLockerTests/`             | `Tests/DockLockerTests/`          |
| `Tests/BigDockLockerTests/BigDockLockerTests.swift` | `Tests/DockLockerTests/DockLockerTests.swift` |
| `Tests/BigDockLockerTests/BigDockLockerEngineTests.swift` | `Tests/DockLockerTests/DockLockerEngineTests.swift` |

Inside sources:

- `struct BigDockLockerApp` → `struct DockLockerApp`
- `class BigDockLockerEngine` → `class DockLockerEngine`
- `class BigDockLockerViewModel` → `class DockLockerViewModel`
- `@testable import BigDockLocker` → `@testable import DockLocker`
- `DockLog` subsystem constant: `"com.danielvm.BigDockLocker"` →
  `"com.danielvm.DockLocker"`
- `DockLog` log-directory constant:
  `.appendingPathComponent("BigDockLocker", …)` →
  `.appendingPathComponent("DockLocker", …)`
- `DockLog` dispatch-queue label:
  `"com.danielvm.BigDockLocker.log"` → `"com.danielvm.DockLocker.log"`
- NSError domain `"BigDockLockerEngine"` → `"DockLockerEngine"`

### Build & release

| File                     | Change                                                                 |
|--------------------------|------------------------------------------------------------------------|
| `scripts/build-app.sh`   | `APP_NAME="BigDockLocker-$ARCH.app"` → `APP_NAME="DockLocker.app"` (arch suffix dropped). Binary path, copy target, codesign `--identifier` and designated requirement all switch to `com.danielvm.DockLocker`. |
| `scripts/create-dmg.sh`  | `DMG_NAME="BigDockLocker-$DMG_LABEL.dmg"` → `DockLocker-$DMG_LABEL.dmg`; `APP_NAME` updated accordingly. Because both architectures now build into the same `DockLocker.app`, the script checks `lipo -archs` against `--arch` before packaging. |
| `scripts/health-check.sh`, `scripts/collect-diagnostics.sh` | Log paths `~/Library/Logs/BigDockLocker` → `~/Library/Logs/DockLocker`; unified-log predicate `com.danielvm.BigDockLocker` → `com.danielvm.DockLocker`. |
| `scripts/fix-quarantine.sh` | Bundle filename updated. |
| `run.sh`, `open_binary_folder.sh` | Bundle filename, binary name, codesign identifier, designated requirement. |
| `.releaserc.json`        | Asset `path` and `label` for both DMGs. |
| `.github/workflows/test-build-release.yml` | "Verify binary" step looks for the `DockLocker` binary. |
| `.gitignore`             | Ignore `DockLocker.app/` and `DockLocker.zip`. |

### Docs (user-visible)

`README.md`, `CLAUDE.md`, `GEMINI.md`, and the living product specs
(`specs/BCP-*.md`). `CHANGELOG.md` is left to semantic-release. Historical
plans (`specs/PLAN-*.md`, `DIAGNOSIS.md`, `IMPACT.md`, `RELEASE-PLAN.md`)
stay unchanged: they record what was true when they were written.

The previous DockLock → Big DockLocker rename also rewrote the name of the
external product that inspired the app. It is **DockLock Pro**
(docklockpro.com), so those mentions are restored rather than renamed.

## Phases (commits)

Each phase is a single atomic commit. Conventional Commits format so
semantic-release picks it up.

1. `docs(rename): plan DockLocker rename`
   — this file.
2. `refactor(rename): move sources to DockLocker module`
   — `git mv Sources/BigDockLocker Sources/DockLocker`,
     `git mv Tests/BigDockLockerTests Tests/DockLockerTests`,
     `git mv` each `BigDockLocker*.swift` → `DockLocker*.swift`,
     content substitutions, `Package.swift` target names.
3. `feat(rename): switch bundle identity to DockLocker`
   — `Info.plist` all keys; UI strings in Swift; log subsystem, directory,
     queue labels; NSError domain.
   — BREAKING CHANGE footer explaining Accessibility must be re-granted
     and the log directory moved.
4. `build(rename): emit DockLocker.app and DockLocker-*.dmg`
   — `scripts/build-app.sh`, `scripts/create-dmg.sh`,
     `scripts/health-check.sh`, `scripts/collect-diagnostics.sh`,
     `scripts/fix-quarantine.sh`, `run.sh`, `open_binary_folder.sh`,
     `.releaserc.json`, the CI workflow, `.gitignore`.
5. `docs(rename): update README and project docs to DockLocker`
   — `README.md`, `CLAUDE.md`, `GEMINI.md`, `specs/BCP-*.md`, this plan.

Only phase 3 carries the BREAKING CHANGE footer; one is enough for
semantic-release to cut a major.

## Verification

Before push:

```bash
swiftlint --strict
swift build
swift test
actionlint .github/workflows/*.yml
./scripts/build-app.sh --arch arm64
./scripts/create-dmg.sh --arch arm64
```

Then local smoke test:

- `/Applications/DockLocker.app` appears with the display name "DockLocker".
- Launching writes `~/Library/Logs/DockLocker/events-YYYY-MM-DD.log`.
- `log stream --predicate 'subsystem == "com.danielvm.DockLocker"' --info`
  emits lines.
- System Settings → Privacy & Security → Accessibility lists `DockLocker`
  (not `BigDockLocker`). Grant the toggle; verify
  `events-*.log` logs `TAP_CREATE ok=1 enabled=1 trusted=1`.
- `codesign -d -r- /Applications/DockLocker.app` reports
  `designated => identifier "com.danielvm.DockLocker"`.

After merge, CI runs `test-build-release.yml`; semantic-release reads the
`feat!:` / `BREAKING CHANGE` and publishes **v2.0.0** with
`DockLocker-apple-silicon-mac.dmg` and `DockLocker-intel-mac.dmg`.

## Non-goals

- Renaming the GitHub repository (`big-dock-locker`).
- Migrating `~/Library/Logs/BigDockLocker/` contents (already cleared by the
  user; cold-start accepted).
- Adding a compatibility shim for the old bundle id. If a user still has
  `BigDockLocker-arm64.app` installed, they remove it manually (the previous
  reinstall step already did that).
