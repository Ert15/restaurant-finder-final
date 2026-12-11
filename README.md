# Restaurant Finder

A student in Almaty finds restaurants, records visits with the bill and rating,
and sees visit counts and ratings for each restaurant.

## Screenshots and demo

| | |
|---|---|
| ![Screenshot 1](docs/Screenshot_1.png) | ![Screenshot 2](docs/Screenshot_2.png) |
| ![Screenshot 3](docs/Screenshot_3.png) | ![Screenshot 4](docs/Screenshot_4.png) |

## Run and test

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true                    # demo, no network
flutter run --dart-define-from-file=env/prod.json           # real APIs (Android)
flutter test
flutter analyze
```

Chrome always uses the fake repositories. Real mode needs the MockAPI host in
`env/prod.json`; the catalogue is the Sandyq API. Certificate verification
stays enabled.

Build a signed Android release after configuring `android/key.properties`:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.0+1 --dart-define-from-file=env/prod.json
```

## Architecture

1. `screen → controller (ChangeNotifier) → repository interface → ApiClient → network`.
2. `core/api` owns HTTP and maps failures to the sealed `ApiException` hierarchy.
3. Each API resource has `Http...` and deterministic `Fake...` repository implementations.
4. `main.dart` is the composition root and selects fake or real repositories.
5. Tokens use secure storage; settings use preferences; the catalogue cache uses a file.

## Verification

- Tests: `flutter test` passes 42 tests in under 15 seconds in this environment.
- `flutter analyze`, `dart format .`, and `tool/check_layers.sh` must all pass.
- The final checklist below is intentionally not marked complete until each item has evidence.

## Team

| Name | Feature/area ownership | Reviewer |
|---|---|---|
| Ert15 | all features, core/, tests, release | (solo) |

See [TEAM.md](TEAM.md) for backend URLs, ownership, reviews, and contribution requirements.

## Decisions

See [docs/decisions.md](docs/decisions.md). 

## Final release checklist

- [x] 1. `flutter analyze` reports zero issues.
- [x] 2. `dart format .` makes no changes.
- [x] 3. 42 tests pass offline in under 15 seconds.
- [x] 4. `tool/check_layers.sh` prints nothing.
- [x] 5. The app runs end-to-end with `USE_FAKES=true` and no API network.
- [ ] 6. GitHub Releases include v1.0.0 and v1.1.0 or later, with a version bump.
- [x] 7. Application ID, app name, icon, and splash screen are final.
- [x] 8. Release signing is configured without committing key files.
- [ ] 9. Signing-certificate proof is archived in `docs/`.
- [x] 10. Required INTERNET and camera permissions/privacy text are present.
- [ ] 11. Signed arm64 APK is built with obfuscation and archived symbols.
- [ ] 12. APK is installed on a real phone over mobile data.
- [ ] 13. About-screen release screenshot is in `docs/`.
- [ ] 14. Four screenshots and a two-minute screen recording are included.
