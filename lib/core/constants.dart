/// Application-wide constants.
///
/// Values that identify the project (repository, names) live here so that a
/// fork only has to change a single file.
abstract final class AppConstants {
  static const String appName = 'ngxMobile';

  /// GitHub repository (`owner/name`) used for update checks and support links.
  static const String githubRepository = 'kzg-software/ngxMobile';

  static const String githubUrl = 'https://github.com/$githubRepository';
  static const String issuesUrl = '$githubUrl/issues';
  static const String securityPolicyUrl = '$githubUrl/security/policy';
  static const String releasesApiUrl = 'https://api.github.com/repos/$githubRepository/releases';

  /// Paperless-ngx REST API versions this client understands.
  ///
  /// The client negotiates `min(serverMax, maxApiVersion)`. Servers older than
  /// [minApiVersion] (Paperless-ngx < 2.0) are rejected with a clear message.
  static const int minApiVersion = 5;
  static const int maxApiVersion = 10;

  /// Android WorkManager refuses periodic intervals below 15 minutes.
  static const Duration minBackgroundInterval = Duration(minutes: 15);
}
