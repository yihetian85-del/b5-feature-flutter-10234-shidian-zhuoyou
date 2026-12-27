# Provenance and licensing

## Package identity

- Package: `B5-FEATURE-FLUTTER-10234`
- Scenario: 拾点桌游角 — synthetic tabletop-club scorekeeping Flutter app
- Source listing: ClawHunt problem `19247`, title
  `[客户代发] B5 功能开发·Flutter 移动端·中等·#10234`
- Technology: Flutter 3.50.4 / Dart 3.14.4, `material_ui` 1.14.0, pure-Dart
  in-process `ScoreRepository`
- Date authored: 2026-12-27 (Asia/Shanghai)
- Verification host: Windows 11 cloud PC `4c8gdef01-00298`
  (4 cores / 8 GB), accessed over SSH from the phone workspace

The ClawHunt problem record at
`/root/workspace/clawhunt_candidates/19247.json` was read only to understand the
requested benchmark shape and acceptance wording. It was not modified. This
workstream did not contact ClawHunt, submit a bid, upload a package, or modify
any existing package or `NOTES` file.

No ClawHunt platform code, client code, customer data, bid text, credentials,
external repository content or third-party source was copied into the package.
The package was authored as a new directory and is not a renumbering or reuse of
the earlier `B5-API-FLUTTER-11678` or `B5-XPLAT-FLUTTER-11923` scenarios.

## Authorship and source table

| Content | Source | Notes / rights |
|---|---|---|
| Scenario, four-round user requirements, rules and public UI-key contract | Original, authored for this package | MIT; synthetic and first-party |
| Flutter starter, game library/detail shell, repository and sample data | Original, authored for this package | MIT |
| Visible test harness and support repository double | Original, authored for this package | MIT; use public `ScoreRepository` injection |
| Reference implementation | Original, authored for this package | MIT; `ChangeNotifier` + Material dialogs/navigation |
| Alternative implementation | Original, authored for this package | MIT; immutable `ValueNotifier` + custom navigation, bottom sheets and history panel |
| Negative-incomplete and negative-hardcoded controls | Original, authored for this package | MIT; intentionally invalid answers |
| Hidden verifier tests, hidden fixture and hidden `ScoreRepository` double | Original, authored for this package | MIT; independent IDs, data and failure injection |
| Packaging documentation, verification records and checksums | Original, authored for this package | MIT |
| Generic verifier runner CLI skeleton | Adapted by the same author from the earlier B5 packages | MIT; CLI/staging/JSON-report mechanics only. Package metadata, count, hidden suite, fixture, candidate list, task and all app content are new. |
| Flutter SDK and Android/iOS/Web generated scaffolding | Flutter 3.50.4 template output | BSD-3-Clause; see `THIRD_PARTY_NOTICES.md` |
| `material_ui` package dependency | Flutter Authors, pub.dev / China mirror | BSD-3-Clause; resolved as a dependency, not vendored |
| Images/fonts | None added beyond Flutter template launcher/launch images | Flutter template terms |

The games, players, round scores, session IDs, dates and game names are
synthetic. Players use role-like names such as “玩家甲” and synthetic nicknames
such as “青禾”; no real person, club, customer, production record, credential or
private data is used. There is no API key or authentication system.

## Fixture independence

Two intentionally different synthetic fixtures are used:

- **Public/starter/visible-tests fixture**: 8 games `GM-10234-001` …
  `GM-10234-008`, 2 finished sessions `GS-10234-001` / `GS-10234-002`, and no
  active session.
- **Hidden verifier fixture**: 6 games `HGM-19247-001` … `HGM-19247-006`,
  1 finished session `HGS-19247-001`, and no active session. Names, categories,
  player limits, low-score games, players, scores and timestamps differ from the
  public sample.

The hidden suite also gates `load()` and injects a load failure. It does not use
the public sample or a reference-only helper.

The earlier packages `B5-API-FLUTTER-11678` and `B5-XPLAT-FLUTTER-11923` are
separate deliverables for different listings. One is HTTP interface integration;
the other is cross-platform layout adaptation. This package is a third, distinct
listing about feature development of a game scorekeeper. Only generic packaging
conventions and the verifier runner's CLI mechanics were reused; no application
source, fixtures, tests, four-round text or hidden acceptance cases were copied.

## Toolchain and dependency record

| Tool / package | Version | Source |
|---|---|---|
| Flutter | 3.50.4, stable, revision `fd84ba6db81a704a5cc59ea539c3ecc244c930b3` | China mirror Flutter SDK archive, installed on the cloud PC |
| Dart | 3.14.4 (stable) | bundled with Flutter 3.50.4 |
| DevTools | 2.61.0 | bundled |
| `material_ui` | 1.14.0 | hosted package, resolved by `pubspec.lock` via the China mirror |
| `flutter_test` | Flutter SDK | SDK |
| Android/iOS/Web scaffold | Flutter 3.50.4 `flutter create` template | generated locally from the SDK; no extra package |
| PowerShell / SSH / Python | Host utilities | transfer, orchestration and checksum tooling only; not application runtime |

The app intentionally uses only the Flutter SDK, `material_ui` and
`flutter_test`. It has no HTTP client, database, state-management package,
router, offline queue, image pack, font pack or paid service. The repository is
pure Dart and uses no `dart:io`, so it remains Web-compatible.

Dependency resolution is locked by `pubspec.lock` files in the runnable
packages. They were generated with:

```text
PUB_HOSTED_URL=https://pub.flutter-io.cn
FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

## Verification provenance

All Flutter/Dart execution described in `verification-log.md` was performed on
the Windows cloud PC with the toolchain above. The package was assembled,
checked and ZIP-hashed in `/root/workspace/projects/b5-flutter-10234` on the
phone workspace. Cloud scratch copies are not part of the deliverable.

- Flutter tests and `flutter analyze` ran for the starter, both complete
  solutions and both negative controls.
- The independent verifier ran in fresh scratch projects from each candidate's
  `lib/`, `pubspec.yaml` and `pubspec.lock`; candidate-visible tests were not
  copied.
- The starter and reference implementations were built with
  `flutter build web --release`.
- No Android/iOS device, emulator, simulator, APK/IPA, Gradle release or
  app-store build was performed. This is an explicit scope limitation.

## Rights and license

All original package content is released under the MIT License in `LICENSE`.
The copyright holder additionally and explicitly grants permission to use,
copy, modify, train AI models on, evaluate, benchmark and otherwise process the
work and its synthetic data for AI research, training, evaluation and
modification. Third-party components remain under their own licenses described
in `THIRD_PARTY_NOTICES.md`.
