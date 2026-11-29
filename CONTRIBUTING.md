# Contributing

Thanks for helping! Please read [docs/development.md](docs/development.md) for setup.

1. Open an issue first for larger changes.
2. Fork, create a branch, keep changes focused.
3. Before pushing, run:
   ```sh
   dart format lib test integration_test tool
   flutter analyze --fatal-infos
   flutter test --exclude-tags live
   ```
4. Add tests for new behaviour; new UI text goes into `lib/l10n/*.arb` (English **and** German).
5. Update `CHANGELOG.md` under *Unreleased*.
6. Open a pull request; CI must be green.

Rules: no hard-coded credentials, no fake/placeholder data in production code, every button
must do something, new dependencies need a compatible licence (`dart run tool/check_licenses.dart`).
Contributions are licensed under Apache-2.0.
