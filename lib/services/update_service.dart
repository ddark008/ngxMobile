import 'package:dio/dio.dart';
import 'package:pub_semver/pub_semver.dart';

import '../core/constants.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/json.dart';

class ReleaseAsset {
  const ReleaseAsset({required this.name, required this.url, required this.size});

  final String name;
  final String url;
  final int size;
}

class ReleaseInfo {
  const ReleaseInfo({
    required this.version,
    required this.tagName,
    required this.name,
    required this.body,
    required this.htmlUrl,
    required this.prerelease,
    this.publishedAt,
    this.assets = const [],
  });

  final Version version;
  final String tagName;
  final String name;
  final String body;
  final String htmlUrl;
  final bool prerelease;
  final DateTime? publishedAt;
  final List<ReleaseAsset> assets;

  /// Releases fixing vulnerabilities are marked with `[security]` in the
  /// title or contain a `Security` heading (Keep a Changelog section).
  bool get isSecurityRelease =>
      name.toLowerCase().contains('[security]') ||
      RegExp(r'^#{2,4}\s*security\b', caseSensitive: false, multiLine: true).hasMatch(body);

  /// The universal APK. Releases also carry APKs for single ABIs
  /// (`ngxMobile-1.6.0-arm64-v8a.apk`), which only run on matching devices;
  /// older releases only have the universal one.
  ReleaseAsset? get apk {
    final apks = assets.where((a) => a.name.toLowerCase().endsWith('.apk')).toList();
    return apks.where((a) => !_abiApk.hasMatch(a.name)).firstOrNull ?? apks.firstOrNull;
  }

  static final _abiApk = RegExp(r'-(arm64-v8a|armeabi-v7a|x86_64|x86)\.apk$', caseSensitive: false);

  ReleaseAsset? get checksums => assets.where((a) => a.name.toLowerCase().contains('sha256')).firstOrNull;
}

class UpdateCheckResult {
  const UpdateCheckResult({required this.current, this.latest, required this.checkedAt});

  final Version current;
  final ReleaseInfo? latest;
  final DateTime checkedAt;

  bool get updateAvailable => latest != null && latest!.version > current;
}

/// Checks GitHub Releases for newer versions. Anonymous requests only – no
/// device or usage data is sent besides what any HTTP request contains.
/// Network errors never propagate beyond [check]'s returned exception, so
/// the app keeps working offline.
class UpdateService {
  UpdateService({Dio? dio, this.releasesUrl = AppConstants.releasesApiUrl})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              headers: {
                'Accept': 'application/vnd.github+json',
                'X-GitHub-Api-Version': '2022-11-28',
                'User-Agent': 'ngxMobile',
              },
            ),
          );

  final Dio _dio;
  final String releasesUrl;

  static Version? parseVersion(String tag) {
    var value = tag.trim();
    if (value.startsWith('v') || value.startsWith('V')) value = value.substring(1);
    try {
      return Version.parse(value);
    } on FormatException {
      return null;
    }
  }

  /// Picks the highest release; drafts are ignored, pre-releases only when
  /// [includePrereleases] is set.
  static ReleaseInfo? pickLatest(List<ReleaseInfo> releases, {required bool includePrereleases}) {
    final candidates = releases.where((r) => includePrereleases || (!r.prerelease && !r.version.isPreRelease)).toList()
      ..sort((a, b) => b.version.compareTo(a.version));
    return candidates.firstOrNull;
  }

  static List<ReleaseInfo> parseReleases(Object? data) {
    if (data is! List) return const [];
    final releases = <ReleaseInfo>[];
    for (final item in data) {
      final json = asMap(item);
      if (asBool(json['draft'])) continue;
      final tag = asString(json['tag_name']) ?? '';
      final version = parseVersion(tag);
      if (version == null) continue;
      final assets = json['assets'] is List
          ? (json['assets']! as List).map((a) {
              final m = asMap(a);
              return ReleaseAsset(
                name: asString(m['name']) ?? '',
                url: asString(m['browser_download_url']) ?? '',
                size: asInt(m['size']) ?? 0,
              );
            }).toList()
          : const <ReleaseAsset>[];
      releases.add(
        ReleaseInfo(
          version: version,
          tagName: tag,
          name: asString(json['name']) ?? tag,
          body: asString(json['body']) ?? '',
          htmlUrl: asString(json['html_url']) ?? '${AppConstants.githubUrl}/releases',
          prerelease: asBool(json['prerelease']),
          publishedAt: asDateTime(json['published_at']),
          assets: assets,
        ),
      );
    }
    return releases;
  }

  Future<UpdateCheckResult> check({required String installedVersion, required bool includePrereleases}) async {
    final current = parseVersion(installedVersion) ?? Version.none;
    try {
      final response = await _dio.get<Object?>(releasesUrl, queryParameters: {'per_page': 20});
      final releases = parseReleases(response.data);
      return UpdateCheckResult(
        current: current,
        latest: pickLatest(releases, includePrereleases: includePrereleases),
        checkedAt: DateTime.now(),
      );
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
