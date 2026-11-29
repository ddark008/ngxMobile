import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/features/settings/changelog_page.dart';

void main() {
  test('parses Keep a Changelog sections', () {
    const md = '''
# Changelog

Intro text.

## [Unreleased]

## [1.1.0] - 2026-11-29

### Added
- Single sign-on: the app detects providers and
  signs in through the server.

### Fixed
- Connection test.

## [1.0.0] - 2026-11-01
- First release.

[1.1.0]: https://example.com/compare
''';
    final entries = parseChangelog(md);
    expect(entries.map((e) => e.version), ['1.1.0', '1.0.0'], reason: 'empty Unreleased is dropped');
    expect(entries.first.date, DateTime(2026, 11, 29));
    expect(
      entries.first.body,
      contains('- Single sign-on: the app detects providers and signs in through the server.'),
    );
    expect(entries.first.body, contains('### Fixed'));
    expect(entries.last.body, '- First release.');
  });

  test('the bundled CHANGELOG.md is parseable', () {
    final entries = parseChangelog(File('CHANGELOG.md').readAsStringSync());
    expect(entries.where((e) => !e.isUnreleased), isNotEmpty);
    expect(entries.any((e) => e.version == '1.0.0'), isTrue);
  });
}
