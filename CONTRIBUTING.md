# Contributing

MAXX uses semantic versioning. The app version is `pubspec.yaml` `version:`.

## Checks

```bash
dart format .
flutter analyze
flutter test --coverage
```

`flutter analyze` must report no issues. `very_good_analysis` is the lint set.

Do not commit secrets. Configuration is `--dart-define` only. See `docs/ENGINEERING_STANDARDS.md`.

## Pull requests

Open the PR against `flutter-rebuild`, not `main`, unless Ziad asks otherwise. Fill in the pull request template. One concern per PR when you can.
