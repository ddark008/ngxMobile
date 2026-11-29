import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/logging/app_logger.dart';
import '../domain/models/tls_config.dart';

/// Android integrations implemented in `MainActivity.kt`: native single
/// sign-on with client certificates and the file-picker documents provider.
/// Every call is a no-op where the platform side does not exist (tests,
/// other platforms).
abstract final class PlatformIntegration {
  static const _channel = MethodChannel('io.github.ngxmobile/platform');
  static const _tag = 'Platform';

  static bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<T?> _invoke<T>(String method, [Map<String, Object?>? args]) async {
    if (!isAndroid) return null;
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      AppLogger.warning(_tag, '$method failed', e.message);
      return null;
    }
  }

  /// Signs in through the server's SSO page in a native WebView that can
  /// present the client certificate. Returns the raw result message
  /// (`{"token": …}` / `{"error": …}`, see `parseSsoMessage`) or `null`.
  static Future<String?> ssoLogin({required String baseUrl, required String loginPath, required TlsConfig tls}) =>
      _invoke<String>('ssoLogin', {
        'baseUrl': baseUrl,
        'loginPath': loginPath,
        'tls': {
          'clientCertificate': tls.clientCertificate,
          'clientCertificatePassword': tls.clientCertificatePassword,
          'caCertificate': tls.caCertificate,
          'trustedFingerprints': tls.trustedFingerprints,
          'keyChainAlias': tls.keyChainAlias,
          'trustSystem': tls.trustSystemCertificates,
        },
      });

  /// Opens Android's certificate chooser (certificates installed under
  /// Settings → Security → Encryption & credentials) and returns the chosen
  /// alias. The app only gets permission to *use* the key; it is never
  /// exported.
  /// Opens Android's certificate installer, with [pkcs12] preloaded when
  /// given. Returns whether a certificate was installed.
  static Future<bool> installKeyChainCertificate({Uint8List? pkcs12, String? name}) async =>
      await _invoke<bool>('keychain.install', {'pkcs12': pkcs12, 'name': name}) ?? false;

  static Future<String?> chooseKeyChainAlias({String? host, int? port, String? current}) =>
      _invoke<String>('keychain.choose', {'host': host, 'port': port, 'alias': current});

  /// Shows or hides ngxMobile in other apps' file pickers and hands over the
  /// roots and lock settings (see `filePickerConfig`).
  static Future<void> configureFilePicker(Map<String, Object?> config) =>
      _invoke<void>('filePicker.configure', {'enabled': config['enabled'], 'config': jsonEncode(config)});

  /// Tells the documents provider whether the app is currently locked.
  static Future<void> reportLockState({required bool locked}) =>
      _invoke<void>('filePicker.lockState', {'locked': locked});
}
