import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/json.dart';

/// Per-server TLS settings: client certificate (mutual TLS), an additional
/// trusted CA and a pinned, explicitly trusted server certificate (for
/// self-signed certificates).
///
/// Stored as one JSON value in secure storage – it contains the private key
/// of the client certificate and its password.
@immutable
class TlsConfig {
  const TlsConfig({
    this.clientCertificate,
    this.clientCertificatePassword,
    this.clientCertificateName,
    this.caCertificate,
    this.caCertificateName,
    this.trustedFingerprints = const [],
    this.keyChainAlias,
    this.trustSystemCertificates = true,
  });

  factory TlsConfig.fromJson(Map<String, Object?> json) {
    Uint8List? bytes(String key) {
      final v = asString(json[key]);
      if (v == null || v.isEmpty) return null;
      try {
        return base64Decode(v);
      } on FormatException {
        return null;
      }
    }

    final fingerprints = json['trustedFingerprints'];
    return TlsConfig(
      clientCertificate: bytes('clientCertificate'),
      clientCertificatePassword: asString(json['clientCertificatePassword']),
      clientCertificateName: asString(json['clientCertificateName']),
      caCertificate: bytes('caCertificate'),
      caCertificateName: asString(json['caCertificateName']),
      trustedFingerprints: fingerprints is List
          ? fingerprints.whereType<String>().map(normalizeFingerprint).toList()
          : const [],
      keyChainAlias: asString(json['keyChainAlias']),
      trustSystemCertificates: json['trustSystemCertificates'] is bool
          ? json['trustSystemCertificates']! as bool
          : true,
    );
  }

  static TlsConfig? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return TlsConfig.fromJson(asMap(jsonDecode(raw)));
    } on FormatException {
      return null;
    }
  }

  static const none = TlsConfig();

  /// PKCS#12 (`.p12` / `.pfx`) or PEM bundle with certificate chain and
  /// private key.
  final Uint8List? clientCertificate;
  final String? clientCertificatePassword;

  /// File name of the client certificate, for display.
  final String? clientCertificateName;

  /// Additional trusted root (PEM or DER), e.g. of a private CA.
  final Uint8List? caCertificate;
  final String? caCertificateName;

  /// SHA-256 fingerprints (upper-case hex, colon separated) of server
  /// certificates the user explicitly trusted although they failed
  /// validation (self-signed, unknown CA, expired …).
  final List<String> trustedFingerprints;

  /// Client certificate installed in the Android credential store (alias as
  /// chosen in the system dialog). Its key never leaves Android; connections
  /// go through the native TLS tunnel.
  final String? keyChainAlias;

  /// Accept server certificates trusted by the system's CA list. Off: only
  /// the own CA and explicitly trusted (pinned) certificates are accepted.
  final bool trustSystemCertificates;

  /// An imported client certificate file.
  bool get hasClientCertificate => clientCertificate != null && clientCertificate!.isNotEmpty;
  bool get usesKeyChain => keyChainAlias != null && keyChainAlias!.isNotEmpty;

  /// Any client certificate (file or Android credential store).
  bool get hasAnyClientCertificate => hasClientCertificate || usesKeyChain;
  bool get hasCaCertificate => caCertificate != null && caCertificate!.isNotEmpty;
  bool get isEmpty =>
      !hasClientCertificate &&
      !usesKeyChain &&
      !hasCaCertificate &&
      trustedFingerprints.isEmpty &&
      trustSystemCertificates;

  bool trusts(String fingerprint) => trustedFingerprints.contains(normalizeFingerprint(fingerprint));

  TlsConfig withTrusted(String fingerprint) => trusts(fingerprint)
      ? this
      : copyWith(trustedFingerprints: [...trustedFingerprints, normalizeFingerprint(fingerprint)]);

  static const _unset = Object();

  TlsConfig copyWith({
    Object? clientCertificate = _unset,
    Object? clientCertificatePassword = _unset,
    Object? clientCertificateName = _unset,
    Object? caCertificate = _unset,
    Object? caCertificateName = _unset,
    List<String>? trustedFingerprints,
    Object? keyChainAlias = _unset,
    bool? trustSystemCertificates,
  }) => TlsConfig(
    clientCertificate: identical(clientCertificate, _unset) ? this.clientCertificate : clientCertificate as Uint8List?,
    clientCertificatePassword: identical(clientCertificatePassword, _unset)
        ? this.clientCertificatePassword
        : clientCertificatePassword as String?,
    clientCertificateName: identical(clientCertificateName, _unset)
        ? this.clientCertificateName
        : clientCertificateName as String?,
    caCertificate: identical(caCertificate, _unset) ? this.caCertificate : caCertificate as Uint8List?,
    caCertificateName: identical(caCertificateName, _unset) ? this.caCertificateName : caCertificateName as String?,
    trustedFingerprints: trustedFingerprints ?? this.trustedFingerprints,
    keyChainAlias: identical(keyChainAlias, _unset) ? this.keyChainAlias : keyChainAlias as String?,
    trustSystemCertificates: trustSystemCertificates ?? this.trustSystemCertificates,
  );

  TlsConfig withoutClientCertificate() => copyWith(
    clientCertificate: null,
    clientCertificatePassword: null,
    clientCertificateName: null,
    keyChainAlias: null,
  );

  TlsConfig withoutCaCertificate() => copyWith(caCertificate: null, caCertificateName: null);

  Map<String, Object?> toJson() => {
    if (hasClientCertificate) 'clientCertificate': base64Encode(clientCertificate!),
    if (clientCertificatePassword != null) 'clientCertificatePassword': clientCertificatePassword,
    if (clientCertificateName != null) 'clientCertificateName': clientCertificateName,
    if (hasCaCertificate) 'caCertificate': base64Encode(caCertificate!),
    if (caCertificateName != null) 'caCertificateName': caCertificateName,
    if (trustedFingerprints.isNotEmpty) 'trustedFingerprints': trustedFingerprints,
    if (usesKeyChain) 'keyChainAlias': keyChainAlias,
    if (!trustSystemCertificates) 'trustSystemCertificates': false,
  };

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is TlsConfig &&
      listEquals(other.clientCertificate, clientCertificate) &&
      other.clientCertificatePassword == clientCertificatePassword &&
      other.clientCertificateName == clientCertificateName &&
      listEquals(other.caCertificate, caCertificate) &&
      other.caCertificateName == caCertificateName &&
      listEquals(other.trustedFingerprints, trustedFingerprints) &&
      other.keyChainAlias == keyChainAlias &&
      other.trustSystemCertificates == trustSystemCertificates;

  @override
  int get hashCode => Object.hash(
    clientCertificateName,
    clientCertificatePassword,
    caCertificateName,
    clientCertificate?.length,
    caCertificate?.length,
    Object.hashAll(trustedFingerprints),
    keyChainAlias,
    trustSystemCertificates,
  );
}

/// `AB:CD:…` (upper-case, colon separated) from any common notation.
String normalizeFingerprint(String value) {
  final hex = value.replaceAll(RegExp('[^0-9a-fA-F]'), '').toUpperCase();
  final parts = <String>[];
  for (var i = 0; i + 1 < hex.length; i += 2) {
    parts.add(hex.substring(i, i + 2));
  }
  return parts.join(':');
}

/// SHA-256 fingerprint of a DER encoded certificate.
String sha256Fingerprint(List<int> der) => normalizeFingerprint(sha256.convert(der).toString());

/// Describes a server certificate that failed validation, so the user can
/// decide whether to trust it.
@immutable
class CertificateInfo {
  const CertificateInfo({
    required this.host,
    required this.fingerprint,
    this.subject,
    this.issuer,
    this.validFrom,
    this.validUntil,
  });

  final String host;
  final String fingerprint;
  final String? subject;
  final String? issuer;
  final DateTime? validFrom;
  final DateTime? validUntil;

  bool get selfSigned => subject != null && subject == issuer;

  bool isExpired([DateTime? now]) => validUntil != null && validUntil!.isBefore(now ?? DateTime.now());
}

/// Converts a DER certificate to PEM (Dart's `SecurityContext` only reads PEM
/// and PKCS#12). PEM input is returned unchanged.
Uint8List ensurePem(Uint8List bytes) {
  final text = latin1.decode(bytes, allowInvalid: true);
  if (text.contains('-----BEGIN')) return bytes;
  final b64 = base64Encode(bytes);
  final lines = StringBuffer('-----BEGIN CERTIFICATE-----\n');
  for (var i = 0; i < b64.length; i += 64) {
    lines.writeln(b64.substring(i, i + 64 > b64.length ? b64.length : i + 64));
  }
  lines.writeln('-----END CERTIFICATE-----');
  return Uint8List.fromList(ascii.encode(lines.toString()));
}
