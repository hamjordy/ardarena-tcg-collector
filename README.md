# CardArena TCG Collector

Standalone Flutter app for multilingual trading-card scanning and collection management.

## Features

- Camera-based card scanning with autofocus
- Multilingual OCR recognition
- Visual card matching and local catalog
- Collection and wishlist management
- Set completion and missing-card tracking
- Collection statistics and indicative Cardmarket pricing
- JSON backup/restore and CSV export

## Latest Android test build

The latest verified CI build is [workflow run 46307104598](https://github.com/hamjordy/ardarena-tcg-collector/actions/runs/46307104598).

To obtain the APK:
1. Open the successful workflow run.
2. Download the `cardarena-tcg-collector-apk` artifact.
3. Extract the downloaded ZIP and install the APK on an Android test device.

This is a release-candidate test build. Automated checks passed, but manual Android device acceptance testing is still required before public release.

## Release preparation

- [Release notes and APK installation instructions](RELEASE_NOTES.md)
- [Android device acceptance checklist](RELEASE_CHECKLIST.md)

## Development

Run `flutter pub get`, `flutter analyze`, and `flutter test` from the repository root.
