import 'dart:ui';

import '../l10n/generated/app_localizations.dart';
import 'notification_service.dart';

/// Resolves notification strings without a widget tree (background isolate).
class LocalizedNotificationTexts {
  LocalizedNotificationTexts(this.l)
    : texts = NotificationTexts(
        newDocumentTitle: l.notificationNewDocument,
        newDocumentsTitle: l.notificationNewDocuments('{count}'),
        newDocumentGenericBody: l.notificationNewDocumentGeneric,
        uploadDoneTitle: l.notificationUploadDone,
        uploadFailedTitle: l.notificationUploadFailed,
        syncFailedTitle: l.notificationSyncFailed,
        updateAvailableTitle: l.notificationUpdateAvailable('{version}'),
        channelNewDocuments: l.channelNewDocuments,
        channelUploads: l.channelUploads,
        channelSync: l.channelSync,
        channelUpdates: l.channelUpdates,
      );

  final AppLocalizations l;
  final NotificationTexts texts;

  String syncErrorBody(String kind) => l.notificationSyncFailedBody(kind);
}

LocalizedNotificationTexts notificationTextsFor(String? languageCode) {
  final supported = AppLocalizations.supportedLocales.map((e) => e.languageCode).toSet();
  final requested = languageCode ?? PlatformDispatcher.instance.locale.languageCode;
  final code = supported.contains(requested) ? requested : 'en';
  return LocalizedNotificationTexts(lookupAppLocalizations(Locale(code)));
}
