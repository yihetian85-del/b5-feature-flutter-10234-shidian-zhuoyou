# Verification log · B5-FEATURE-FLUTTER-10234

- **Date**: 2026-12-27 (Asia/Shanghai)
- **Environment**: Windows 11 cloud PC `4c8gdef01-00298`
  (4 cores / 8 GB), accessed over SSH from the phone workspace
- **Dart/Flutter execution**: all tests, analysis and builds on the cloud PC;
  the phone assembled and checksummed the package
- **Scope**: Flutter analyze, visible tests, independent hidden verifier and Web
  release builds; no Android/iOS device build

## 1. Toolchain

```text
Flutter 3.50.4 • channel stable • https://github.com/flutter/flutter.git
Framework • revision fd84ba6db8 (8 days ago) • 2026-12-18 15:50:26 -0800
Engine • hash 6aa67838bbe1e919781ec2a6ce134be17d726f7e (revision 9cd60c2018)
Tools • Dart 3.14.4 • DevTools 2.61.0
Dart SDK version: 3.14.4 (stable) on "windows_x64"
```

Resolved dependency: `material_ui 1.14.0` from the China mirror
(`PUB_HOSTED_URL=https://pub.flutter-io.cn`,
`FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`). The app declares only
Flutter SDK, `material_ui` and SDK `flutter_test`. No HTTP, database,
state-management, router, offline, image, font or paid package is used.

The final package was extracted cleanly to
`D:\workspace\tmp\b5-flutter-10234-final`; no `.dart_tool` or `build` directory
was present in the archive. Final logs were written under
`D:\workspace\logs\b5x-score-final-20261227\`.

## 2. Clean analyze and visible-test runs

For each runnable package, from the fresh extraction:

```bash
flutter pub get
flutter analyze
flutter test --reporter expanded
```

Observed results:

| Package | `flutter pub get` | `flutter analyze` | Visible tests | Result |
|---|---|---|---:|---:|
| `app/` starter | succeeded | `No issues found!` | 16 | **4 passed, 12 failed** |
| `solutions/reference` | succeeded | `No issues found!` | 16 | **16 passed, 0 failed** |
| `solutions/alt` | succeeded | `No issues found!` | 16 | **16 passed, 0 failed** |
| `negative/incomplete` | succeeded | `No issues found!` | 16 | **12 passed, 4 failed** |
| `negative/hardcoded` | succeeded | `No issues found!` | 16 | **13 passed, 3 failed** |

Final progress lines:

```text
starter:               00:08 +4  -12: Some tests failed.
reference:             00:11 +16: All tests passed!
alt:                   00:10 +16: All tests passed!
negative-incomplete:   00:13 +12 -4: Some tests failed.
negative-hardcoded:    00:12 +13 -3: Some tests failed.
```

Starter passes only the two local-repository tests, game-library search/filter
and loading/error retry. Its remaining twelve failures are feature gaps, not
compile errors. Reference and alt both pass all sixteen visible tests.

Negative-incomplete fails four visible tests: existing-history ranking,
low-score game, tied leaders and undo. Negative-hardcoded passes 13 visible
tests (which use the public sample) but fails loading/error, empty-state
injection and persistence checks.

## 3. Independent hidden verifier

From the final extraction:

```bash
dart verifier/run.dart \
  --flutter D:\workspace\tools\flutter\bin\flutter.bat \
  --report verifier-report.json
```

The runner created fresh scratch projects for each candidate's `lib/`,
`pubspec.yaml` and `pubspec.lock`, installed only the 15 hidden tests, ran
`flutter pub get`, and executed `flutter test --no-pub --reporter json`.
Candidate-visible tests were not copied. The runner exited **0** with:

```text
Hidden tests : 15 tests

starter                FAIL  tests=15 passed=3  failed=12 expected=FAIL OK
reference              PASS  tests=15 passed=15 failed=0  expected=PASS OK
alt                    PASS  tests=15 passed=15 failed=0  expected=PASS OK
negative-incomplete    FAIL  tests=15 passed=12 failed=3  expected=FAIL OK
negative-hardcoded     FAIL  tests=15 passed=0  failed=15 expected=FAIL OK

Matrix: PASS
```

The final machine-readable report is retained at
`D:\workspace\logs\b5x-score-final-20261227\verifier-report.json`. Its report
timestamp is `2026-12-27T06:51:35.870968Z`.

The hidden `HiddenScoreRepository` uses 6 games (`HGM-19247-*`), 1 finished
session (`HGS-19247-001`), independent players/scores/timestamps and load
gating/failure injection. Hidden tests import only
`package:shidian_score/scoreboard_app.dart` and the support double.

### Negative failure sets

`negative-incomplete` fails:

- `hidden: low-score game orders lower totals first`
- `hidden: tied leaders share rank and skip the next rank`
- `hidden: undo restores totals and removes the last round`

`negative-hardcoded` fails all 15 hidden tests. Its local public sample cannot
satisfy hidden IDs, hidden data, injected delays/failures, empty injection or
repository persistence.

`starter` fails 12 hidden feature tests and passes game-library, game-detail and
loading/error checks.

## 4. Platform scaffolding and Web builds

The Android/iOS/Web scaffold was generated with Flutter 3.50.4:

```bash
flutter create --no-pub --platforms=android,ios,web \
  --project-name shidian_score <scratch-directory>
```

Only the generated `android/`, `ios/`, `web/` and project metadata files were
carried into `app/`; environment-specific `android/local.properties` and an IDE
`.iml` file were removed. Display metadata was localized to “拾点桌游角” in the
Android manifest, iOS Info.plist and Web title/manifest.

The final clean package was used to build both targets:

```bash
flutter build web --release
```

- Starter (`app/lib`): **`STARTER_WEB_BUILD_EXIT=0`**, compile took 75.6 s.
- Reference (`solutions/reference/lib`): **`REFERENCE_WEB_BUILD_EXIT=0`**, compile
  took 78.4 s.
- Both reports included `Wasm dry run succeeded`.

Generated Web output was written to scratch directories and is not included in
the package. This proves Web compilation; it is not a browser interaction test.

No Android emulator, physical Android device, iOS Simulator, Xcode build,
`flutter build apk`, `flutter build ipa`, Gradle release or app-store packaging
was run. Android/iOS directory structure is standard Flutter 3.50.4 template
output; release signing and native customization are out of scope.

## 5. Packaging checks

The package tree was frozen after the runs above (apart from this record and
checksums). Packaging checks:

```bash
cd <extracted-package-root>
sha256sum -c checksums.txt

# release ZIP hash, from the parent workspace
sha256sum -c B5-FEATURE-FLUTTER-10234.zip.sha256
```

`checksums.txt` is generated from the final tree excluding itself. The release
ZIP at `/root/workspace/projects/B5-FEATURE-FLUTTER-10234.zip` contains the
single top-level directory `B5-FEATURE-FLUTTER-10234/`. The SHA-256 sidecar is
`/root/workspace/projects/B5-FEATURE-FLUTTER-10234.zip.sha256`. No `.dart_tool`,
`build`, `.git`, pub cache, logs, screenshots, ZIP or report is included in the
package tree or release ZIP.

The final packaging check was run from a fresh extraction of the release ZIP:
all manifest entries verified and the ZIP SHA-256 sidecar matched. The ZIP
contains only files under the single top-level package directory; the package
tree contains no build artifacts, caches, logs or report.

## 6. What was not verified

- No Android emulator/device, iOS Simulator, Xcode, APK/IPA, Gradle release,
  browser interaction or app-store packaging was run.
- No screenshot-based visual regression or pixel/theme comparison is claimed.
- There is no separate performance benchmark or numeric latency/memory budget.
- The repository is in-memory and process-local. The persistence tests save and
  reload through an injected repository instance; there is no durable device
  storage. No HTTP, offline sync, real-time multiplayer, authentication, network,
  database, push, location, camera or payment behavior exists.
- The Web builds prove compilation. A real browser keyboard/accessibility soak
  test was not performed.
