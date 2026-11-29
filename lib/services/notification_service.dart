import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/logging/app_logger.dart';

/// Localised strings needed by notifications. Background isolates have no
/// widget tree, so the texts are resolved by the caller.
class NotificationTexts {
  const NotificationTexts({
    required this.newDocumentTitle,
    required this.newDocumentsTitle,
    required this.newDocumentGenericBody,
    required this.uploadDoneTitle,
    required this.uploadFailedTitle,
    required this.syncFailedTitle,
    required this.updateAvailableTitle,
    required this.channelNewDocuments,
    required this.channelUploads,
    required this.channelSync,
    required this.channelUpdates,
  });

  final String newDocumentTitle;

  /// Contains `{count}`.
  final String newDocumentsTitle;
  final String newDocumentGenericBody;
  final String uploadDoneTitle;
  final String uploadFailedTitle;
  final String syncFailedTitle;
  final String updateAvailableTitle;
  final String channelNewDocuments;
  final String channelUploads;
  final String channelSync;
  final String channelUpdates;
}

/// Payload format: `doc:<profileId>:<documentId>`, `uploads`, `sync`, `update`.
typedef NotificationTapHandler = void Function(String payload);

class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _tag = 'Notifications';
  static const channelNewDocuments = 'new_documents';
  static const channelNewDocumentsSilent = 'new_documents_silent';
  static const channelUploads = 'uploads';
  static const channelSync = 'sync';
  static const channelUpdates = 'updates';

  static const _groupNewDocuments = 'io.github.ngxmobile.NEW_DOCUMENTS';

  Future<void> initialize({NotificationTapHandler? onTap}) async {
    if (_initialized) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && onTap != null) onTap(payload);
        },
      );
      _initialized = true;
    } catch (e) {
      AppLogger.warning(_tag, 'Initialisation failed', e);
    }
  }

  /// Payload of the notification that launched the app, if any.
  Future<String?> launchPayload() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp ?? false) {
        return details!.notificationResponse?.payload;
      }
    } catch (e) {
      AppLogger.warning(_tag, 'Launch details unavailable', e);
    }
    return null;
  }

  /// Asks for the notification permission (Android 13+, iOS).
  Future<bool> requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
    return false;
  }

  Future<bool> permissionGranted() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.areNotificationsEnabled() ?? false;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      final options = await ios?.checkPermissions();
      return options?.isEnabled ?? false;
    }
    return false;
  }

  NotificationDetails _details(
    String channel,
    String channelName, {
    bool sound = true,
    String? group,
    bool summary = false,
    Importance importance = Importance.defaultImportance,
  }) => NotificationDetails(
    android: AndroidNotificationDetails(
      sound ? channel : '${channel}_silent',
      channelName,
      importance: importance,
      priority: Priority.defaultPriority,
      playSound: sound,
      groupKey: group,
      setAsGroupSummary: summary,
      category: AndroidNotificationCategory.status,
      visibility: NotificationVisibility.private,
    ),
    iOS: DarwinNotificationDetails(presentSound: sound, threadIdentifier: group),
  );

  /// Notifies about new documents. With more than three documents a single
  /// summary notification is shown instead of one per document.
  Future<void> showNewDocuments({
    required int profileId,
    required List<(int id, String title)> documents,
    required NotificationTexts texts,
    required bool preview,
    required bool sound,
  }) async {
    if (documents.isEmpty) return;
    final details = _details(channelNewDocuments, texts.channelNewDocuments, sound: sound, group: _groupNewDocuments);
    if (documents.length > 3) {
      await _show(
        _id('summary-$profileId'),
        texts.newDocumentsTitle.replaceAll('{count}', '${documents.length}'),
        preview ? documents.map((d) => d.$2).take(5).join(', ') : texts.newDocumentGenericBody,
        _details(
          channelNewDocuments,
          texts.channelNewDocuments,
          sound: sound,
          group: _groupNewDocuments,
          summary: true,
        ),
        'documents',
      );
      return;
    }
    for (final (id, title) in documents) {
      await _show(
        _id('doc-$profileId-$id'),
        texts.newDocumentTitle,
        preview ? title : texts.newDocumentGenericBody,
        details,
        'doc:$profileId:$id',
      );
    }
  }

  Future<void> showUploadResult({
    required int profileId,
    required int jobId,
    required bool success,
    required String body,
    int? documentId,
    required NotificationTexts texts,
  }) => _show(
    _id('upload-$profileId-$jobId'),
    success ? texts.uploadDoneTitle : texts.uploadFailedTitle,
    body,
    _details(channelUploads, texts.channelUploads, sound: false),
    documentId != null ? 'doc:$profileId:$documentId' : 'uploads',
  );

  Future<void> showSyncError({required String body, required NotificationTexts texts}) => _show(
    _id('sync-error'),
    texts.syncFailedTitle,
    body,
    _details(channelSync, texts.channelSync, sound: false, importance: Importance.low),
    'sync',
  );

  Future<void> showUpdate({required String version, required String body, required NotificationTexts texts}) => _show(
    _id('update-$version'),
    texts.updateAvailableTitle.replaceAll('{version}', version),
    body,
    _details(channelUpdates, texts.channelUpdates, sound: false, importance: Importance.low),
    'update',
  );

  Future<void> _show(int id, String title, String body, NotificationDetails details, String payload) async {
    try {
      await _plugin.show(id: id, title: title, body: body, notificationDetails: details, payload: payload);
    } catch (e) {
      AppLogger.warning(_tag, 'Could not show notification', e);
    }
  }

  /// Stable 31-bit id derived from a key, so re-notifying replaces instead of
  /// stacking notifications.
  static int _id(String key) {
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
