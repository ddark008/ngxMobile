import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/utils/json.dart';

/// Settings that refer to labels of one server (label ids differ between
/// servers): how letters and receipts are filed.
@immutable
class ProfileOptions {
  const ProfileOptions({
    this.letterTagIds = const [],
    this.letterDocumentTypeId,
    this.letterInbox = false,
    this.receiptTagIds = const [],
    this.receiptDocumentTypeId,
    this.receiptAutoUpload = false,
  });

  factory ProfileOptions.fromJson(Map<String, Object?> j) => ProfileOptions(
    letterTagIds: asIntList(j['letterTags']),
    letterDocumentTypeId: asInt(j['letterType']),
    letterInbox: asBool(j['letterInbox']),
    receiptTagIds: asIntList(j['receiptTags']),
    receiptDocumentTypeId: asInt(j['receiptType']),
    receiptAutoUpload: asBool(j['receiptAuto']),
  );

  static ProfileOptions decode(String? raw) {
    if (raw == null || raw.isEmpty) return const ProfileOptions();
    try {
      return ProfileOptions.fromJson(asMap(jsonDecode(raw)));
    } on FormatException {
      return const ProfileOptions();
    }
  }

  /// Tags for filed letters.
  final List<int> letterTagIds;
  final int? letterDocumentTypeId;

  /// Keep filed letters in the inbox (Paperless adds inbox tags to every
  /// new document; off = they are removed after consumption).
  final bool letterInbox;

  /// Tags and document type for digital receipts.
  final List<int> receiptTagIds;
  final int? receiptDocumentTypeId;

  /// File receipts right after downloading, without the upload form.
  final bool receiptAutoUpload;

  static const _unset = Object();

  ProfileOptions copyWith({
    List<int>? letterTagIds,
    Object? letterDocumentTypeId = _unset,
    bool? letterInbox,
    List<int>? receiptTagIds,
    Object? receiptDocumentTypeId = _unset,
    bool? receiptAutoUpload,
  }) => ProfileOptions(
    letterTagIds: letterTagIds ?? this.letterTagIds,
    letterDocumentTypeId: identical(letterDocumentTypeId, _unset)
        ? this.letterDocumentTypeId
        : letterDocumentTypeId as int?,
    letterInbox: letterInbox ?? this.letterInbox,
    receiptTagIds: receiptTagIds ?? this.receiptTagIds,
    receiptDocumentTypeId: identical(receiptDocumentTypeId, _unset)
        ? this.receiptDocumentTypeId
        : receiptDocumentTypeId as int?,
    receiptAutoUpload: receiptAutoUpload ?? this.receiptAutoUpload,
  );

  String encode() => jsonEncode({
    'letterTags': letterTagIds,
    'letterType': ?letterDocumentTypeId,
    'letterInbox': letterInbox,
    'receiptTags': receiptTagIds,
    'receiptType': ?receiptDocumentTypeId,
    'receiptAuto': receiptAutoUpload,
  });
}
