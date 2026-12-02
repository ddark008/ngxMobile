import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/core/errors/app_exception.dart';
import 'package:ngx_mobile/core/logging/app_logger.dart';
import 'package:ngx_mobile/domain/models/app_settings.dart';
import 'package:ngx_mobile/services/app_lock_service.dart';
import 'package:ngx_mobile/services/background_service.dart';
import 'package:ngx_mobile/services/update_service.dart';
import 'package:pub_semver/pub_semver.dart';

Map<String, Object?> release(
  String tag, {
  bool prerelease = false,
  bool draft = false,
  String body = '',
  String? name,
}) => {
  'tag_name': tag,
  'name': name ?? tag,
  'body': body,
  'html_url': 'https://github.com/x/y/releases/tag/$tag',
  'prerelease': prerelease,
  'draft': draft,
  'published_at': '2026-11-20T10:00:00Z',
  'assets': [
    {'name': 'ngxMobile-$tag.apk', 'browser_download_url': 'https://example/apk', 'size': 1},
    {'name': 'SHA256SUMS.txt', 'browser_download_url': 'https://example/sums', 'size': 1},
  ],
};

void main() {
  group('UpdateService', () {
    test('parses versions with and without v prefix', () {
      expect(UpdateService.parseVersion('v1.2.3'), Version(1, 2, 3));
      expect(UpdateService.parseVersion('1.0.0-beta.2'), Version.parse('1.0.0-beta.2'));
      expect(UpdateService.parseVersion('latest'), isNull);
    });

    test('picks the highest stable release and ignores drafts', () {
      final releases = UpdateService.parseReleases([
        release('v1.1.0'),
        release('v1.3.0-beta.1', prerelease: true),
        release('v1.2.0'),
        release('v2.0.0', draft: true),
        release('nightly'),
      ]);
      expect(releases.map((r) => r.tagName), ['v1.1.0', 'v1.3.0-beta.1', 'v1.2.0']);
      expect(UpdateService.pickLatest(releases, includePrereleases: false)!.version, Version(1, 2, 0));
      expect(UpdateService.pickLatest(releases, includePrereleases: true)!.version, Version.parse('1.3.0-beta.1'));
    });

    test('semantic version comparison drives update availability', () {
      final latest = UpdateService.parseReleases([release('v1.10.0')]).first;
      expect(
        UpdateCheckResult(current: Version(1, 9, 3), latest: latest, checkedAt: DateTime(2026)).updateAvailable,
        isTrue,
      );
      expect(
        UpdateCheckResult(current: Version(1, 10, 0), latest: latest, checkedAt: DateTime(2026)).updateAvailable,
        isFalse,
      );
      expect(
        UpdateCheckResult(current: Version(1, 10, 1), latest: latest, checkedAt: DateTime(2026)).updateAvailable,
        isFalse,
      );
    });

    test('detects security releases and assets', () {
      final r = UpdateService.parseReleases([
        release('v1.0.1', body: '## Changed\n- x\n### Security\n- Fixed token leak'),
        release('v1.0.2', name: 'v1.0.2 [SECURITY]'),
        release('v1.0.3', body: 'Improved security wording'),
      ]);
      expect(r[0].isSecurityRelease, isTrue);
      expect(r[1].isSecurityRelease, isTrue);
      expect(r[2].isSecurityRelease, isFalse);
      expect(r[0].apk?.url, 'https://example/apk');
      expect(r[0].checksums?.name, 'SHA256SUMS.txt');
    });

    test('offers the universal APK when per-ABI APKs are published too', () {
      final json = release('v1.6.0');
      json['assets'] = [
        for (final abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64'])
          {'name': 'ngxMobile-1.6.0-$abi.apk', 'browser_download_url': 'https://example/$abi', 'size': 1},
        {'name': 'ngxMobile-1.6.0.apk', 'browser_download_url': 'https://example/universal', 'size': 1},
        {'name': 'ngxMobile-1.6.0.aab', 'browser_download_url': 'https://example/aab', 'size': 1},
      ];
      expect(UpdateService.parseReleases([json]).single.apk?.url, 'https://example/universal');
    });

    test('network errors become AppException and do not escape as raw errors', () async {
      final dio = Dio()..httpClientAdapter = _FailingAdapter();
      final service = UpdateService(dio: dio, releasesUrl: 'https://api.github.invalid/releases');
      expect(
        () => service.check(installedVersion: '1.0.0', includePrereleases: false),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.network)),
      );
    });
  });

  group('PinHasher', () {
    test('verifies the right PIN only', () {
      final stored = PinHasher.hash('2468', iterations: 1000);
      expect(stored, startsWith(r'pbkdf2$1000$'));
      expect(PinHasher.verify('2468', stored), isTrue);
      expect(PinHasher.verify('2469', stored), isFalse);
      expect(PinHasher.verify('2468', 'garbage'), isFalse);
    });

    test('uses a random salt', () {
      expect(PinHasher.hash('1234', iterations: 10), isNot(PinHasher.hash('1234', iterations: 10)));
    });

    test('matches the RFC 7914 PBKDF2-HMAC-SHA256 test vector', () {
      // Test vector from RFC 7914 §11 (PBKDF2-HMAC-SHA256, c=1, dkLen=64).
      final out = PinHasher.pbkdf2('passwd'.codeUnits, 'salt'.codeUnits, 1, 64);
      expect(
        out.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc'
        '49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783',
      );
    });
  });

  group('AppLogger', () {
    test('redacts tokens and passwords', () {
      expect(AppLogger.redact('Authorization: Token abc123def'), 'Authorization: Token <redacted>');
      expect(AppLogger.redact('{"password": "hunter2", "user": "a"}'), contains('<redacted>'));
      expect(AppLogger.redact('{"password": "hunter2"}'), isNot(contains('hunter2')));
      expect(AppLogger.redact('token=xyz&page=2'), 'token=<redacted>&page=2');
      expect(AppLogger.redact('GET /api/documents/ → 200'), 'GET /api/documents/ → 200');
    });

    test('keeps a bounded in-memory buffer', () {
      AppLogger.clear();
      for (var i = 0; i < 500; i++) {
        AppLogger.info('t', 'm$i');
      }
      expect(AppLogger.records.length, lessThanOrEqualTo(400));
      expect(AppLogger.records.last.message, 'm499');
    });
  });

  group('AppException mapping', () {
    RequestOptions o() => RequestOptions(path: '/x');
    Response<Object?> r(int code, [Object? data]) => Response(requestOptions: o(), statusCode: code, data: data);

    test('maps HTTP status codes', () {
      AppErrorKind kind(int code) =>
          AppException.from(DioException.badResponse(statusCode: code, requestOptions: o(), response: r(code))).kind;
      expect(kind(401), AppErrorKind.unauthorized);
      expect(kind(403), AppErrorKind.forbidden);
      expect(kind(404), AppErrorKind.notFound);
      expect(kind(406), AppErrorKind.unsupportedServer);
      expect(kind(500), AppErrorKind.server);
    });

    test('extracts validation details', () {
      final e = AppException.from(
        DioException.badResponse(
          statusCode: 400,
          requestOptions: o(),
          response: r(400, {
            'title': ['may not be blank'],
          }),
        ),
      );
      expect(e.kind, AppErrorKind.validation);
      expect(e.details, {
        'title': ['may not be blank'],
      });
      expect(e.message, 'may not be blank');
    });

    test('timeouts and connection errors are connectivity problems', () {
      expect(
        AppException.from(DioException.connectionTimeout(timeout: Duration.zero, requestOptions: o()))
            .isConnectivityProblem,
        isTrue,
      );
      expect(
        AppException.from(DioException.connectionError(requestOptions: o(), reason: 'x')).isConnectivityProblem,
        isTrue,
      );
      expect(
        AppException.from(DioException.requestCancelled(requestOptions: o(), reason: null)).kind,
        AppErrorKind.cancelled,
      );
    });
  });

  test('BackgroundScheduler interval respects the 15 minute minimum', () {
    expect(
      BackgroundScheduler.intervalFor(
        const AppSettings(autoSync: true, syncIntervalMinutes: 60, notifyNewDocuments: true, checkIntervalMinutes: 15),
      ),
      const Duration(minutes: 15),
    );
    expect(
      BackgroundScheduler.intervalFor(const AppSettings(autoSync: true, syncIntervalMinutes: 5)),
      const Duration(minutes: 15),
    );
    expect(
      BackgroundScheduler.intervalFor(const AppSettings(autoSync: true, syncIntervalMinutes: 180)),
      const Duration(minutes: 180),
    );
  });
}

class _FailingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) =>
      throw DioException.connectionError(requestOptions: options, reason: 'no network');

  @override
  void close({bool force = false}) {}
}
