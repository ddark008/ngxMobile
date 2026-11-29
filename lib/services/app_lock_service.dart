import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../core/logging/app_logger.dart';
import '../data/repositories/secure_store.dart';

/// PBKDF2-HMAC-SHA256 hashing for the app PIN.
///
/// Stored format: `pbkdf2$<iterations>$<base64 salt>$<base64 hash>`.
/// The hash itself lives in secure storage; hashing additionally protects
/// the PIN if the keystore were ever compromised.
abstract final class PinHasher {
  static const defaultIterations = 120000;

  static String hash(String pin, {int iterations = defaultIterations, Uint8List? salt}) {
    final s = salt ?? _randomBytes(16);
    final derived = pbkdf2(utf8.encode(pin), s, iterations, 32);
    return 'pbkdf2\$$iterations\$${base64Encode(s)}\$${base64Encode(derived)}';
  }

  static bool verify(String pin, String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != 'pbkdf2') return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null) return false;
    final salt = base64Decode(parts[2]);
    final expected = base64Decode(parts[3]);
    final actual = pbkdf2(utf8.encode(pin), salt, iterations, expected.length);
    return _constantTimeEquals(actual, expected);
  }

  static Uint8List pbkdf2(List<int> password, List<int> salt, int iterations, int length) {
    final hmac = Hmac(sha256, password);
    final blocks = (length / 32).ceil();
    final out = BytesBuilder();
    for (var block = 1; block <= blocks; block++) {
      final blockBytes = Uint8List(4)..buffer.asByteData().setUint32(0, block);
      var u = hmac.convert([...salt, ...blockBytes]).bytes;
      final t = Uint8List.fromList(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      out.add(t);
    }
    return Uint8List.fromList(out.takeBytes().sublist(0, length));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(length, (_) => random.nextInt(256)));
  }
}

enum BiometricAvailability { available, notEnrolled, unsupported }

/// PIN storage/verification, biometric authentication and brute-force
/// throttling for the app lock.
class AppLockService {
  AppLockService({required this.secure, LocalAuthentication? localAuth}) : _auth = localAuth ?? LocalAuthentication();

  final SecureStore secure;
  final LocalAuthentication _auth;

  static const _tag = 'AppLock';
  static const _channel = MethodChannel('io.github.ngxmobile/security');

  int _failedAttempts = 0;
  DateTime? _lockedUntil;

  Future<bool> hasPin() async => (await secure.readPinHash()) != null;

  Future<void> setPin(String pin) async {
    final hashed = await Isolate.run(() => PinHasher.hash(pin));
    await secure.writePinHash(hashed);
  }

  Future<void> removePin() => secure.deletePinHash();

  /// Remaining wait time after too many wrong attempts.
  Duration get cooldown {
    final until = _lockedUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  /// Verifies the PIN. After 5 failures, every further failure doubles the
  /// waiting time (30 s, 60 s, 120 s … max 1 h).
  Future<bool> verifyPin(String pin) async {
    if (cooldown > Duration.zero) return false;
    final stored = await secure.readPinHash();
    if (stored == null) return false;
    final ok = await Isolate.run(() => PinHasher.verify(pin, stored));
    if (ok) {
      _failedAttempts = 0;
      _lockedUntil = null;
    } else {
      _failedAttempts++;
      if (_failedAttempts >= 5) {
        final seconds = min(3600, 30 * pow(2, _failedAttempts - 5).toInt());
        _lockedUntil = DateTime.now().add(Duration(seconds: seconds));
      }
    }
    return ok;
  }

  int get failedAttempts => _failedAttempts;

  Future<BiometricAvailability> biometricAvailability() async {
    try {
      if (!await _auth.isDeviceSupported()) return BiometricAvailability.unsupported;
      final types = await _auth.getAvailableBiometrics();
      return types.isEmpty ? BiometricAvailability.notEnrolled : BiometricAvailability.available;
    } catch (e) {
      AppLogger.warning(_tag, 'Biometric check failed', e);
      return BiometricAvailability.unsupported;
    }
  }

  Future<List<BiometricType>> biometricTypes() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> authenticateBiometric(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true);
    } catch (e) {
      AppLogger.warning(_tag, 'Biometric authentication error', e);
      return false;
    }
  }

  /// Android only: FLAG_SECURE blocks screenshots/recording; the recents
  /// thumbnail is hidden separately via `setRecentsScreenshotEnabled`
  /// (Android 13+). iOS uses the in-app privacy overlay instead.
  static Future<void> applyWindowSecurity({required bool blockScreenshots, required bool hidePreview}) async {
    try {
      await _channel.invokeMethod<void>('configure', {'secure': blockScreenshots, 'hideRecents': hidePreview});
    } on MissingPluginException {
      // Not available on this platform.
    } on PlatformException catch (e) {
      AppLogger.warning(_tag, 'Window security not applied', e.message);
    }
  }
}
