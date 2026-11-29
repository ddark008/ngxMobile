// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get aboutApp => 'Über ngxMobile';

  @override
  String get aboutSync => 'So funktioniert die Synchronisierung';

  @override
  String get accentColor => 'Akzentfarbe';

  @override
  String get account => 'Konto';

  @override
  String get active => 'Aktiv';

  @override
  String get addFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get addNote => 'Notiz hinzufügen';

  @override
  String get addServer => 'Server hinzufügen';

  @override
  String get added => 'Hinzugefügt';

  @override
  String get allow => 'Erlauben';

  @override
  String get alreadyArchived => 'Nicht im Posteingang.';

  @override
  String get apiToken => 'API-Token';

  @override
  String get apiTokenHint => 'Dein Token findest du in Paperless-ngx unter „Mein Profil“ → „API-Auth-Token“.';

  @override
  String get app => 'App';

  @override
  String get appLock => 'App-Sperre';

  @override
  String get appLockEnabled => 'App-Sperre aktiviert';

  @override
  String get appLockOff => 'App-Sperre ist aus';

  @override
  String get appLockOn => 'App-Sperre ist aktiv';

  @override
  String get appLockSubtitle => 'PIN zum Öffnen der App verlangen';

  @override
  String get appLocked => 'ngxMobile ist gesperrt';

  @override
  String get appTagline => 'Nativer mobiler Client für Paperless-ngx';

  @override
  String get appTitle => 'ngxMobile';

  @override
  String get appearance => 'Darstellung';

  @override
  String get appearanceSubtitle => 'Design, Farben, Listenansicht';

  @override
  String get apply => 'Übernehmen';

  @override
  String get archive => 'Archivieren (Posteingang entfernen)';

  @override
  String archived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente archiviert',
      one: 'Dokument archiviert',
    );
    return '$_temp0';
  }

  @override
  String get archivedFile => 'Archivversion';

  @override
  String get asn => 'Archivnummer (ASN)';

  @override
  String get authPassword => 'Passwort';

  @override
  String get authToken => 'API-Token';

  @override
  String get autoOfflineFavorites => 'Favoriten offline verfügbar halten';

  @override
  String get autoOfflineFavoritesSubtitle => 'Lädt die Dateien favorisierter Dokumente automatisch herunter';

  @override
  String get autoSync => 'Automatische Synchronisierung';

  @override
  String autoSyncEvery(int minutes) {
    return 'Automatische Synchronisierung alle $minutes Min.';
  }

  @override
  String get autoSyncOff => 'Automatische Synchronisierung ist aus';

  @override
  String get autoSyncSubtitle => 'Bei geöffneter App und regelmäßig im Hintergrund';

  @override
  String get autoUpdateCheck => 'Automatisch nach Updates suchen';

  @override
  String get autoUpdateCheckSubtitle => 'Höchstens einmal täglich; kontaktiert nur api.github.com';

  @override
  String get automatic => 'Automatisch';

  @override
  String get backgroundLimitations =>
      'Die Hintergrundsynchronisierung nutzt Android WorkManager bzw. iOS-Hintergrundaktualisierung. Wann sie läuft, entscheidet das Betriebssystem (höchstens alle 15 Minuten, im Energiesparmodus oft seltener; unter iOS meist nur wenige Male am Tag). Sie erfolgt daher nicht in Echtzeit.';

  @override
  String get biometricNotEnrolled => 'Kein Fingerabdruck oder Gesicht auf diesem Gerät eingerichtet';

  @override
  String get biometricUnlock => 'Mit Biometrie entsperren';

  @override
  String get biometricUnlockSubtitle => 'Fingerabdruck oder Face ID; die PIN bleibt als Rückfallebene';

  @override
  String get biometricUnsupported => 'Auf diesem Gerät nicht unterstützt';

  @override
  String get blockScreenshots => 'Screenshots blockieren';

  @override
  String get blockScreenshotsSubtitle => 'Verhindert Screenshots und Bildschirmaufnahmen der App';

  @override
  String get cacheCleared => 'Cache geleert';

  @override
  String get cacheLimit => 'Cache-Grenze';

  @override
  String get cached => 'Cache';

  @override
  String get camera => 'Kamera';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get changeDelete => 'Löschen';

  @override
  String get changeLayout => 'Ansicht wechseln';

  @override
  String get changePin => 'PIN ändern';

  @override
  String get channelNewDocuments => 'Neue Dokumente';

  @override
  String get channelSync => 'Synchronisierung';

  @override
  String get channelUpdates => 'App-Updates';

  @override
  String get channelUploads => 'Uploads';

  @override
  String get checkForUpdates => 'Nach Updates suchen';

  @override
  String get checkInterval => 'Prüfintervall';

  @override
  String get checkingForUpdates => 'Suche nach Updates…';

  @override
  String get checksum => 'Prüfsumme (MD5)';

  @override
  String get chooseFiles => 'Dateien';

  @override
  String get clear => 'Leeren';

  @override
  String get clearCache => 'Cache leeren';

  @override
  String get clearCacheMessage =>
      'Entfernt zwischengespeicherte Dateien und Vorschaubilder. Für offline markierte Dokumente bleiben erhalten.';

  @override
  String get clearDateFilter => 'Datumsfilter entfernen';

  @override
  String get clearFinished => 'Erledigte entfernen';

  @override
  String get clearHistory => 'Löschen';

  @override
  String get clearLog => 'Protokoll leeren';

  @override
  String get clearSelection => 'Auswahl aufheben';

  @override
  String get color => 'Farbe';

  @override
  String get confirmBiometric => 'Bestätigen, um biometrisches Entsperren zu aktivieren';

  @override
  String get conflictResolved => 'Konflikt gelöst';

  @override
  String get conflicts => 'Konflikte';

  @override
  String get conflictsExplanation =>
      'Diese Dokumente wurden auf dem Server geändert, nachdem du sie offline bearbeitet hast. Nichts wurde überschrieben – wähle, welche Version gelten soll.';

  @override
  String conflictsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Konflikte erfordern deine Entscheidung',
      one: '1 Konflikt erfordert deine Entscheidung',
    );
    return '$_temp0';
  }

  @override
  String get connect => 'Verbinden';

  @override
  String connectionDetails(String version, int api, String user) {
    return 'Paperless-ngx $version · API v$api · angemeldet als $user';
  }

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get connectionOk => 'Verbindung erfolgreich';

  @override
  String get copied => 'In die Zwischenablage kopiert';

  @override
  String get copy => 'Kopieren';

  @override
  String get copyContent => 'Inhalt kopieren';

  @override
  String get copyReport => 'Bericht kopieren';

  @override
  String get correspondent => 'Korrespondent';

  @override
  String get correspondents => 'Korrespondenten';

  @override
  String createLabel(String name) {
    return '„$name“ erstellen';
  }

  @override
  String createLabelTitle(String kind) {
    return 'Neu: $kind';
  }

  @override
  String get createNew => 'Neu erstellen';

  @override
  String get createShareLink => 'Freigabelink erstellen';

  @override
  String get created => 'Erstellt';

  @override
  String get customRange => 'Zeitraum wählen…';

  @override
  String get dashboard => 'Startbildschirm';

  @override
  String get dashboardSectionsHint => 'Wähle die Bereiche des Startbildschirms und ordne sie an.';

  @override
  String get dataAndSync => 'Daten & Synchronisierung';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Tage', one: '1 Tag');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Tagen', one: 'vor 1 Tag');
    return '$_temp0';
  }

  @override
  String get defaultInboxOnly => 'Standardmäßig nur Posteingang';

  @override
  String get defaultInboxOnlySubtitle => 'Der Dokumente-Tab öffnet mit dem Posteingangsfilter';

  @override
  String get defaultSort => 'Standardsortierung';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteAnyway => 'Trotzdem löschen';

  @override
  String deleteConflictMessage(String time) {
    return 'Dieses Dokument wurde auf dem Server geändert ($time), nachdem du es offline gelöscht hast.';
  }

  @override
  String deleteDocumentsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Dokumente werden auf dem Server in den Papierkorb verschoben.',
      one: 'Das Dokument wird auf dem Server in den Papierkorb verschoben.',
    );
    return '$_temp0';
  }

  @override
  String deleteDocumentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente löschen?',
      one: 'Dokument löschen?',
    );
    return '$_temp0';
  }

  @override
  String get deleteLabelMessage =>
      'Die Zuordnung wird von allen Dokumenten entfernt. Die Dokumente selbst bleiben erhalten.';

  @override
  String deleteLabelTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteNote => 'Notiz löschen?';

  @override
  String get deleteNoteMessage => 'Dies kann nicht rückgängig gemacht werden.';

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String deletePermanentlyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente werden endgültig gelöscht. Dies kann nicht rückgängig gemacht werden.',
      one: 'Das Dokument wird endgültig gelöscht. Dies kann nicht rückgängig gemacht werden.',
    );
    return '$_temp0';
  }

  @override
  String deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente gelöscht',
      one: 'Dokument gelöscht',
    );
    return '$_temp0';
  }

  @override
  String deletedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente werden gelöscht, sobald du online bist',
      one: 'Wird gelöscht, sobald du online bist',
    );
    return '$_temp0';
  }

  @override
  String deletedPermanently(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente endgültig gelöscht',
      one: 'Endgültig gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get diagnostics => 'Diagnose';

  @override
  String get diagnosticsExplanation =>
      'Technische Informationen zur Fehlersuche. Das Protokoll existiert nur im Arbeitsspeicher, ist bereinigt (keine Tokens oder Passwörter) und wird nie automatisch gesendet.';

  @override
  String get disable => 'Deaktivieren';

  @override
  String get disableAppLock => 'App-Sperre deaktivieren?';

  @override
  String get disableAppLockMessage => 'Dann kann jeder mit Zugriff auf dieses Gerät deine Dokumente öffnen.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get discardChange => 'Diese Änderung verwerfen?';

  @override
  String get discardChangeMessage => 'Die Serverversion wird auf diesem Gerät wiederhergestellt.';

  @override
  String get discardChanges => 'Änderungen verwerfen?';

  @override
  String get discardChangesMessage => 'Deine Änderungen gehen verloren.';

  @override
  String documentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente',
      one: '1 Dokument',
      zero: 'Keine Dokumente',
    );
    return '$_temp0';
  }

  @override
  String get documentId => 'Dokument-ID';

  @override
  String get documentList => 'Dokumentliste';

  @override
  String get documentNotFound => 'Dokument nicht gefunden';

  @override
  String get documentNotFoundMessage => 'Es wurde möglicherweise gelöscht oder du hast keine Berechtigung.';

  @override
  String get documentType => 'Dokumenttyp';

  @override
  String get documentTypes => 'Dokumenttypen';

  @override
  String get documents => 'Dokumente';

  @override
  String get downloadApk => 'APK herunterladen';

  @override
  String downloadProgress(int percent) {
    return 'Wird geladen… $percent %';
  }

  @override
  String get downloading => 'Wird heruntergeladen';

  @override
  String get dynamicColor => 'Dynamische Farben';

  @override
  String get dynamicColorSubtitle => 'Farben aus dem Hintergrundbild verwenden';

  @override
  String get dynamicColorUnsupported => 'Erfordert Android 12 oder neuer';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get editDocument => 'Dokument bearbeiten';

  @override
  String get editLabelTitle => 'Bearbeiten';

  @override
  String get editOfflineHint =>
      'Du bist offline. Änderungen werden lokal gespeichert und automatisch synchronisiert; Konflikte mit neueren Serverdaten werden erkannt.';

  @override
  String get editServer => 'Server bearbeiten';

  @override
  String get editTags => 'Tags bearbeiten';

  @override
  String get emptyTrash => 'Papierkorb leeren';

  @override
  String get enterPin => 'Gib deine PIN ein';

  @override
  String get errorCancelled => 'Abgebrochen.';

  @override
  String get errorCertificate =>
      'Das Serverzertifikat ist nicht vertrauenswürdig. Verwende ein gültiges Zertifikat oder installiere deine CA auf dem Gerät.';

  @override
  String get errorForbidden => 'Dir fehlt die Berechtigung für diese Aktion.';

  @override
  String get errorLocal => 'Ein Fehler beim lokalen Speichern ist aufgetreten.';

  @override
  String get errorNetwork => 'Der Server ist nicht erreichbar. Prüfe deine Verbindung.';

  @override
  String get errorNotFound => 'Auf dem Server nicht gefunden.';

  @override
  String get errorNotPaperless => 'Unter dieser Adresse wurde keine Paperless-ngx-API gefunden.';

  @override
  String errorServer(String code) {
    return 'Serverfehler (HTTP $code).';
  }

  @override
  String get errorTimeout => 'Der Server hat zu lange nicht geantwortet.';

  @override
  String get errorUnauthorized => 'Das API-Token ist ungültig oder abgelaufen.';

  @override
  String get errorUnknown => 'Ein unerwarteter Fehler ist aufgetreten.';

  @override
  String errorUnsupportedServer(String details) {
    return 'Nicht unterstützter Server: $details';
  }

  @override
  String get errorUnsupportedServerGeneric => 'Diese Serverversion wird nicht unterstützt.';

  @override
  String errorValidation(String details) {
    return 'Der Server hat die Eingabe abgelehnt: $details';
  }

  @override
  String get errorValidationGeneric => 'Der Server hat die Eingabe abgelehnt.';

  @override
  String get errorWrongCredentials => 'Benutzername oder Passwort ist falsch.';

  @override
  String get exitFullscreen => 'Vollbild beenden';

  @override
  String get failedChanges => 'Fehlgeschlagen';

  @override
  String get favoriteAdded => 'Zu Favoriten hinzugefügt';

  @override
  String get favoriteRemoved => 'Aus Favoriten entfernt';

  @override
  String get fieldRequired => 'Dieses Feld ist erforderlich';

  @override
  String get fileNotOffline => 'Die Datei ist nicht offline verfügbar.';

  @override
  String get filterDate => 'Datum';

  @override
  String get fullSync => 'Vollständig abgleichen';

  @override
  String get fullscreen => 'Vollbild';

  @override
  String get gallery => 'Galerie';

  @override
  String get general => 'Allgemein';

  @override
  String get generalSubtitle => 'Sprache, Startseite, Sortierung, Startbildschirm';

  @override
  String get go => 'Los';

  @override
  String get goToPage => 'Gehe zu Seite';

  @override
  String get hide => 'Verbergen';

  @override
  String get hideInAppSwitcher => 'Inhalt im App-Umschalter verbergen';

  @override
  String get hideInAppSwitcherSubtitle =>
      'Zeigt in der Übersicht der letzten Apps eine Abdeckung statt deiner Dokumente';

  @override
  String get historyCreated => 'Erstellt';

  @override
  String get historyDeleted => 'Gelöscht';

  @override
  String get historyUnavailable => 'Verlauf nicht verfügbar';

  @override
  String get historyUnavailableMessage =>
      'Das Audit-Log ist auf dem Server deaktiviert oder dir fehlt die Berechtigung.';

  @override
  String get historyUpdated => 'Geändert';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Stunden', one: '1 Stunde');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Stunden', one: 'vor 1 Stunde');
    return '$_temp0';
  }

  @override
  String get httpWarning =>
      'Unverschlüsselte Verbindung: Token und Dokumente werden im Klartext übertragen. Verwende HTTP nur in vertrauenswürdigen lokalen Netzen oder per VPN.';

  @override
  String get httpWarningShort => 'Unverschlüsselte Verbindung (HTTP)';

  @override
  String get inbox => 'Posteingang';

  @override
  String get inboxEmpty => 'Dein Posteingang ist leer.';

  @override
  String get inboxTag => 'Posteingangs-Tag';

  @override
  String get inboxTagHint => 'Neue Dokumente erhalten diesen Tag automatisch.';

  @override
  String get includePrereleases => 'Vorabversionen einbeziehen';

  @override
  String get info => 'Informationen';

  @override
  String get invalidUrl => 'Gib eine gültige http(s)-Adresse ein';

  @override
  String get iosUpdateHint => 'Unter iOS werden Updates über den App Store oder TestFlight installiert.';

  @override
  String get justNow => 'gerade eben';

  @override
  String get keepMine => 'Meine Version behalten';

  @override
  String get keepServer => 'Serverversion behalten';

  @override
  String get labelDeleted => 'Gelöscht';

  @override
  String get language => 'Sprache';

  @override
  String get last30Days => 'Letzte 30 Tage';

  @override
  String get last3Months => 'Letzte 3 Monate';

  @override
  String lastErrorDetail(String error) {
    return 'Fehler: $error';
  }

  @override
  String lastSynced(String time) {
    return 'Zuletzt synchronisiert: $time';
  }

  @override
  String get lastYear => 'Letzte 12 Monate';

  @override
  String get layoutComfortable => 'Komfortabel (mit Vorschau)';

  @override
  String get layoutCompact => 'Kompakt';

  @override
  String get layoutGrid => 'Raster';

  @override
  String get legalese =>
      '© 2026 ngxMobile-Mitwirkende · Apache License 2.0\nPaperless-ngx ist ein unabhängiges Projekt; ngxMobile steht in keiner Verbindung dazu.';

  @override
  String get licenses => 'Open-Source-Lizenzen';

  @override
  String get listLayout => 'Ansicht';

  @override
  String get loading => 'Wird geladen…';

  @override
  String get loadingDocument => 'Dokument wird geladen…';

  @override
  String get lockImmediately => 'Sofort beim Verlassen der App';

  @override
  String get lockTimeout => 'Sperren nach';

  @override
  String logEntries(int count) {
    return 'Protokoll ($count Einträge)';
  }

  @override
  String loggedInAs(String name) {
    return 'Angemeldet als $name';
  }

  @override
  String get makeAvailableOffline => 'Offline verfügbar machen';

  @override
  String get makingOffline => 'Wird für Offline-Nutzung geladen';

  @override
  String get manageServers => 'Server verwalten';

  @override
  String get manageStorage => 'Speicher verwalten';

  @override
  String get mergeChanges => 'Nur konfliktfreie Änderungen übernehmen';

  @override
  String get metadataOptional => 'Metadaten (optional)';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Minuten', one: '1 Minute');
    return '$_temp0';
  }

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Minuten', one: 'vor 1 Minute');
    return '$_temp0';
  }

  @override
  String get modified => 'Geändert';

  @override
  String get moreActions => 'Weitere Aktionen';

  @override
  String get motion => 'Bewegung';

  @override
  String get name => 'Name';

  @override
  String get navDocuments => 'Dokumente';

  @override
  String get navFavorites => 'Favoriten';

  @override
  String get navHome => 'Start';

  @override
  String get navMore => 'Mehr';

  @override
  String get navSearch => 'Suche';

  @override
  String get never => 'Nie';

  @override
  String get newDocumentNotificationsOff => 'Benachrichtigungen für neue Dokumente aus';

  @override
  String get newDocumentNotificationsOn => 'Benachrichtigungen für neue Dokumente an';

  @override
  String get newPin => 'Neue PIN (4–8 Ziffern)';

  @override
  String get noContent => 'Kein Textinhalt';

  @override
  String get noContentMessage => 'Paperless-ngx hat in diesem Dokument keinen Text erkannt.';

  @override
  String get noDocuments => 'Keine Dokumente';

  @override
  String get noDocumentsForFilter => 'Keine Dokumente entsprechen den aktuellen Filtern.';

  @override
  String get noDocumentsMessage => 'Lade dein erstes Dokument hoch oder scanne es.';

  @override
  String get noFavorites => 'Noch keine Favoriten';

  @override
  String get noFavoritesMessage =>
      'Tippe bei einem Dokument auf den Stern. Favoriten werden auf diesem Gerät gespeichert und können automatisch offline verfügbar gemacht werden.';

  @override
  String get noFavoritesShort => 'Markiere Dokumente mit einem Stern, um sie hier zu finden.';

  @override
  String get noFilesSelected => 'Scanne ein Dokument oder wähle Dateien, Fotos oder Bilder aus.';

  @override
  String get noHistory => 'Keine Verlaufseinträge';

  @override
  String get noInboxTags => 'Auf dem Server ist kein Posteingangs-Tag konfiguriert.';

  @override
  String get noLabelsFound => 'Nichts gefunden';

  @override
  String get noNotes => 'Keine Notizen';

  @override
  String get noNotesMessage => 'Notizen werden auf dem Server gespeichert und sind für alle mit Zugriff sichtbar.';

  @override
  String get noOfflineDocuments => 'Noch keine Dateien gespeichert.';

  @override
  String get noPendingChanges => 'Keine ausstehenden Änderungen – alles ist auf dem Server.';

  @override
  String get noRecentDocuments => 'Hier erscheinen Dokumente, die du öffnest.';

  @override
  String get noResults => 'Keine Treffer';

  @override
  String get noResultsMessage => 'Versuche andere Begriffe, einen anderen Suchmodus oder weniger Filter.';

  @override
  String get noServer => 'Kein Server';

  @override
  String get noTags => 'Keine Tags';

  @override
  String nonConflictingFields(String fields) {
    return 'Ohne Konflikt ebenfalls geändert: $fields';
  }

  @override
  String get noneSelected => 'Keine Auswahl';

  @override
  String get notAssigned => 'Nicht zugewiesen';

  @override
  String get notesOffline => 'Notizen können nur online hinzugefügt werden';

  @override
  String get notificationLimitations =>
      'ngxMobile nutzt keinen Push-Dienst und sendet keine Daten an Dritte. Neue Dokumente werden durch regelmäßige Hintergrundprüfungen erkannt, die das Betriebssystem plant. Benachrichtigungen können daher verzögert sein – unter iOS oder bei aggressiver Akku-Optimierung teils um Stunden. Nimm ngxMobile von der Akku-Optimierung aus, um zuverlässigere Prüfungen zu erhalten.';

  @override
  String get notificationNewDocument => 'Neues Dokument';

  @override
  String get notificationNewDocumentGeneric => 'Ein neues Dokument ist in Paperless-ngx verfügbar';

  @override
  String notificationNewDocuments(String count) {
    return '$count neue Dokumente';
  }

  @override
  String get notificationPermissionDenied =>
      'Die Berechtigung für Benachrichtigungen wurde verweigert. Du kannst sie in den Systemeinstellungen erteilen.';

  @override
  String get notificationPreview => 'Dokumenttitel anzeigen';

  @override
  String get notificationPreviewSample => 'Beispieldokument';

  @override
  String get notificationPreviewSubtitle =>
      'Aus: Benachrichtigungen melden nur, dass ein neues Dokument eingegangen ist';

  @override
  String get notificationSound => 'Ton';

  @override
  String get notificationSyncFailed => 'Synchronisierung fehlgeschlagen';

  @override
  String notificationSyncFailedBody(String reason) {
    return 'Einige Änderungen konnten nicht synchronisiert werden ($reason). Öffne ngxMobile für Details.';
  }

  @override
  String notificationUpdateAvailable(String version) {
    return 'ngxMobile $version ist verfügbar';
  }

  @override
  String get notificationUploadDone => 'Upload abgeschlossen';

  @override
  String get notificationUploadFailed => 'Upload fehlgeschlagen';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get notificationsBlocked => 'Benachrichtigungen sind blockiert';

  @override
  String get notificationsBlockedSubtitle => 'Erlaube Benachrichtigungen, damit ngxMobile dich informieren kann.';

  @override
  String get notifyNewDocuments => 'Neue Dokumente';

  @override
  String get notifyNewDocumentsSubtitle => 'Prüft den Server regelmäßig und meldet seitdem hinzugefügte Dokumente';

  @override
  String get notifySyncErrors => 'Synchronisierungsfehler';

  @override
  String get notifyUploads => 'Upload abgeschlossen oder fehlgeschlagen';

  @override
  String offlineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente offline verfügbar',
      one: 'Offline verfügbar',
    );
    return '$_temp0';
  }

  @override
  String get offlineBanner =>
      'Offline – lokal gespeicherte Daten werden angezeigt. Änderungen werden später synchronisiert.';

  @override
  String get offlineContent => 'OCR-Text einbeziehen';

  @override
  String get offlineContentSubtitle => 'Ermöglicht Offline-Inhaltssuche; benötigt mehr Speicher';

  @override
  String get offlineData => 'Offline-Daten';

  @override
  String get offlineDocuments => 'Dateien auf diesem Gerät';

  @override
  String get offlineMirror => 'Metadaten aller Dokumente offline halten';

  @override
  String get offlineMirrorSubtitle => 'Gesamtes Archiv ohne Verbindung durchsuchen, filtern und ansehen';

  @override
  String offlineRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Offline-Kopien sind jetzt normaler Cache',
      one: 'Offline-Kopie ist jetzt normaler Cache',
    );
    return '$_temp0';
  }

  @override
  String get offlineSettings => 'Offline-Einstellungen';

  @override
  String get offlineStorage => 'Offline-Speicher';

  @override
  String get ok => 'OK';

  @override
  String onDocuments(int count, int total) {
    return 'Bei $count von $total';
  }

  @override
  String get open => 'Öffnen';

  @override
  String get openDocument => 'Dokument öffnen';

  @override
  String get openInBrowser => 'Im Browser öffnen';

  @override
  String get openWithOtherApp => 'Mit anderer App öffnen';

  @override
  String get organize => 'Organisieren';

  @override
  String get originalFile => 'Originaldatei';

  @override
  String get owner => 'Eigentümer';

  @override
  String pageOf(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get pageOverview => 'Seitenübersicht';

  @override
  String pageRange(int count) {
    return '1 – $count';
  }

  @override
  String get pages => 'Seiten';

  @override
  String get paperlessDisclaimer =>
      'ngxMobile ist ein unabhängiges Open-Source-Projekt und steht in keiner Verbindung zum Paperless-ngx-Projekt. „Paperless-ngx“ wird nur zur Beschreibung der Kompatibilität verwendet.';

  @override
  String get password => 'Passwort';

  @override
  String get passwordNotStoredHint =>
      'Dein Passwort wird nur einmalig zum Abrufen eines API-Tokens verwendet und nie gespeichert.';

  @override
  String get pathTemplate => 'Pfadvorlage';

  @override
  String get pendingChanges => 'Ausstehende Änderungen';

  @override
  String get pendingConflict => 'Konflikt: Dieses Dokument wurde auch auf dem Server geändert. Tippen zum Lösen.';

  @override
  String get pendingFailed => 'Eine Änderung konnte nicht gespeichert werden. Tippen für Details.';

  @override
  String get pendingSync => 'Lokale Änderungen warten auf Synchronisierung.';

  @override
  String get pinChanged => 'PIN geändert';

  @override
  String pinCooldown(int seconds) {
    return 'Zu viele Versuche. Erneut möglich in $seconds s.';
  }

  @override
  String pinDigitsEntered(int count) {
    return '$count Ziffern eingegeben';
  }

  @override
  String get pinLength => 'Die PIN muss 4 bis 8 Ziffern haben.';

  @override
  String get pinMismatch => 'Die PINs stimmen nicht überein.';

  @override
  String get pinTooSimple => 'Diese PIN ist zu leicht zu erraten.';

  @override
  String get pinWrong => 'Falsche PIN';

  @override
  String get pinnedOffline => 'Offline';

  @override
  String get prerelease => 'Vorabversion';

  @override
  String get previewUnavailable => 'Keine Vorschau verfügbar';

  @override
  String get previewUnavailableMessage => 'Dieser Dateityp kann in der App nicht angezeigt werden.';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get privacyText =>
      'ngxMobile kommuniziert ausschließlich mit den von dir eingerichteten Paperless-ngx-Servern und – sofern die Update-Prüfung aktiviert ist – mit api.github.com, um neue Versionen abzufragen.\n\nKeine Analyse, keine Telemetrie, keine Werbung, keine Absturzberichte an Dritte. Dokumentinhalte verlassen dein Gerät nur in Richtung deines eigenen Servers oder wenn du sie ausdrücklich teilst.\n\nAuf dem Gerät gespeichert werden: Serverprofile (das API-Token im Android Keystore bzw. iOS-Schlüsselbund), Dokumentmetadaten und optional OCR-Text, heruntergeladene Dateien, Vorschaubilder, Favoriten, Suchverlauf und ausstehende Änderungen. Beim Entfernen eines Serverprofils werden alle zugehörigen lokalen Daten gelöscht; beim Deinstallieren der App alles.\n\nDer Dokumentenscanner nutzt den Systemscanner (Google ML Kit unter Android, VisionKit unter iOS), der die Bilder auf dem Gerät verarbeitet.';

  @override
  String get profileNameOptional => 'Profilname (optional)';

  @override
  String get recentSearches => 'Letzte Suchen';

  @override
  String get recentlyAdded => 'Neu hinzugefügt';

  @override
  String get recentlyOpened => 'Zuletzt angesehen';

  @override
  String get reduceMotion => 'Animationen reduzieren';

  @override
  String get reduceMotionSubtitle => 'Deaktiviert Seitenübergänge und dekorative Animationen';

  @override
  String releasedOn(String date) {
    return 'Veröffentlicht am $date';
  }

  @override
  String get remove => 'Entfernen';

  @override
  String get removeFavorite => 'Aus Favoriten entfernen';

  @override
  String get removeOffline => 'Offline-Kopie entfernen';

  @override
  String get removeServerMessage =>
      'Token und alle auf diesem Gerät gespeicherten Daten dieses Servers (Offline-Dateien, Favoriten, ausstehende Änderungen) werden gelöscht. Auf dem Server wird nichts gelöscht.';

  @override
  String removeServerTitle(String name) {
    return '„$name“ entfernen?';
  }

  @override
  String get repeatPin => 'PIN wiederholen';

  @override
  String get reportBug => 'Fehler melden';

  @override
  String get reportBugSubtitle => 'Öffnet GitHub Issues mit technischen Angaben (ohne Serveradresse oder Benutzername)';

  @override
  String get reportVulnerability => 'Sicherheitslücke melden';

  @override
  String get reportVulnerabilitySubtitle => 'Bitte vertraulich melden – siehe Sicherheitsrichtlinie';

  @override
  String get resetFilters => 'Zurücksetzen';

  @override
  String get resolve => 'Lösen';

  @override
  String get resolveConflict => 'Konflikt lösen';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente wiederhergestellt',
      one: 'Dokument wiederhergestellt',
    );
    return '$_temp0';
  }

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get save => 'Speichern';

  @override
  String get saveOriginal => 'Originaldatei speichern';

  @override
  String get saveSearch => 'Suche speichern';

  @override
  String get saveToDevice => 'Auf Gerät speichern';

  @override
  String get saved => 'Gespeichert';

  @override
  String get savedOffline => 'Lokal gespeichert – wird synchronisiert';

  @override
  String get savedSearches => 'Gespeicherte Suchen';

  @override
  String get savedToDevice => 'Datei gespeichert';

  @override
  String get scan => 'Scannen';

  @override
  String get scannerUnavailable =>
      'Der Dokumentenscanner ist auf diesem Gerät nicht verfügbar. Verwende stattdessen die Kamera.';

  @override
  String get searchDocuments => 'Dokumente durchsuchen';

  @override
  String get searchFullTextHint => 'Volltextsuche';

  @override
  String searchLabels(String kind) {
    return '$kind durchsuchen';
  }

  @override
  String get searchMode => 'Suchmodus';

  @override
  String get searchModeFullText => 'Volltext (nach Relevanz)';

  @override
  String get searchModeTitle => 'Nur Titel';

  @override
  String get searchModeTitleContent => 'Titel & Inhalt';

  @override
  String get searchSaved => 'Suche gespeichert';

  @override
  String get searchTips => 'Suchtipps';

  @override
  String get searchTipsBody =>
      'Die Volltextsuche unterstützt die Paperless-Suchsyntax, z. B. „Rechnung correspondent:stadtwerke“, „tag:steuer created:[2025 to 2026]“, Phrasen in Anführungszeichen und Platzhalter wie „versich*“. Offline werden Titel und gespeicherte Inhalte durchsucht.';

  @override
  String seconds(int count) {
    return '$count Sekunden';
  }

  @override
  String get sectionOverview => 'Übersicht & Synchronisierungsstatus';

  @override
  String get sectionQuickActions => 'Schnellzugriff';

  @override
  String get security => 'Sicherheit';

  @override
  String get securityExplanation =>
      'API-Tokens werden im Android Keystore bzw. iOS-Schlüsselbund gespeichert. Die PIN wird nur als gesalzener PBKDF2-Hash abgelegt. Dokumente und Datenbank liegen im privaten App-Speicher, geschützt durch die Dateiverschlüsselung des Betriebssystems.';

  @override
  String get securityUpdateHint => 'Dieses Update behebt Sicherheitslücken. Bitte installiere es bald.';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get selectedFiles => 'Ausgewählte Dateien';

  @override
  String get sendTestNotification => 'Testbenachrichtigung senden';

  @override
  String serverInfoDetails(String version, int serverApi, int usedApi, String user) {
    return 'Paperless-ngx $version\nAPI-Version des Servers: $serverApi\nVerwendete API-Version: $usedApi\nBenutzer: $user';
  }

  @override
  String get serverRemoved => 'Server entfernt';

  @override
  String get serverUrl => 'Serveradresse';

  @override
  String get serverVersion => 'Server';

  @override
  String get servers => 'Server';

  @override
  String get setCorrespondent => 'Korrespondent setzen';

  @override
  String get setDocumentType => 'Dokumenttyp setzen';

  @override
  String get setPin => 'PIN festlegen';

  @override
  String get setStoragePath => 'Speicherort setzen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get share => 'Teilen';

  @override
  String get shareLinkCopied => 'Freigabelink in die Zwischenablage kopiert';

  @override
  String get shareLinkExpiry => 'Link läuft ab nach';

  @override
  String get show => 'Anzeigen';

  @override
  String get showAll => 'Alle anzeigen';

  @override
  String get showingOfflineCopy => 'Server nicht erreichbar – Offline-Kopie wird angezeigt.';

  @override
  String get somethingWentWrong => 'Etwas ist schiefgelaufen';

  @override
  String get sort => 'Sortieren';

  @override
  String get sortAdded => 'Eingangsdatum';

  @override
  String get sortAscending => 'Aufsteigend';

  @override
  String get sortCreated => 'Erstellungsdatum';

  @override
  String get sortDescending => 'Absteigend';

  @override
  String get sortModified => 'Zuletzt geändert';

  @override
  String get sortRelevance => 'Relevanz';

  @override
  String get sortTitle => 'Titel';

  @override
  String get sourceCode => 'Quellcode';

  @override
  String get ssoAvailable => 'Single Sign-on verfügbar';

  @override
  String get ssoChecking => 'Anmeldeoptionen werden geprüft…';

  @override
  String ssoFailed(String reason) {
    return 'Die Anmeldung konnte nicht abgeschlossen werden ($reason). Bitte versuche es erneut.';
  }

  @override
  String get ssoHint =>
      'Du meldest dich auf der Anmeldeseite deines Servers an. ngxMobile sieht dein SSO-Passwort nie – es erhält nur dein Paperless-API-Token.';

  @override
  String get ssoOnlyHint =>
      'Dieser Server erlaubt nur Single Sign-on. ngxMobile sieht dein SSO-Passwort nie – es erhält nur dein Paperless-API-Token.';

  @override
  String ssoSignInWith(String provider) {
    return 'Mit $provider anmelden';
  }

  @override
  String get startPage => 'Startseite';

  @override
  String get storageCache => 'Dokument-Cache';

  @override
  String get storageDatabase => 'Datenbank';

  @override
  String storageDatabaseCount(int count) {
    return 'Datenbank ($count Dokumente)';
  }

  @override
  String storageOffline(int count) {
    return 'Offline-Dokumente ($count)';
  }

  @override
  String get storagePath => 'Speicherort';

  @override
  String get storagePaths => 'Speicherorte';

  @override
  String get storageThumbnails => 'Vorschaubilder';

  @override
  String get storageUsedTotal => 'auf diesem Gerät belegt';

  @override
  String get support => 'Support';

  @override
  String get switchServer => 'Server wechseln';

  @override
  String get switchTo => 'Wechseln';

  @override
  String switchedTo(String name) {
    return 'Gewechselt zu $name';
  }

  @override
  String get syncAndOffline => 'Synchronisierung & Offline';

  @override
  String get syncExplanation =>
      'Änderungen werden zuerst lokal gespeichert und gesendet, sobald der Server erreichbar ist. Vorher vergleicht die App jedes Feld mit der aktuellen Serverversion: Nur von dir geänderte Felder werden übernommen, Tag-Änderungen zusammengeführt, und wurde dasselbe Feld auf dem Server anders geändert, entscheidest du. Neuere Serverdaten werden nie unbemerkt überschrieben.';

  @override
  String get syncFailedShort => 'Letzte Synchronisierung fehlgeschlagen';

  @override
  String get syncInterval => 'Synchronisierungsintervall';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncSettings => 'Synchronisierungseinstellungen';

  @override
  String get syncStepFiles => 'Offline-Dateien werden aktualisiert…';

  @override
  String get syncStepLabels => 'Tags und Korrespondenten werden aktualisiert…';

  @override
  String get syncStepMirror => 'Offline-Daten werden aktualisiert…';

  @override
  String get syncStepPush => 'Änderungen werden gesendet…';

  @override
  String get synchronization => 'Synchronisierung';

  @override
  String get syncing => 'Wird synchronisiert…';

  @override
  String get systemLanguage => 'Systemsprache';

  @override
  String get tabContent => 'Inhalt';

  @override
  String get tabDetails => 'Details';

  @override
  String get tabHistory => 'Verlauf';

  @override
  String get tabNotes => 'Notizen';

  @override
  String get tag => 'Tag';

  @override
  String get tags => 'Tags';

  @override
  String get testConnection => 'Verbindung testen';

  @override
  String get theme => 'Design';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeSystem => 'System';

  @override
  String get title => 'Titel';

  @override
  String get titleFromFile => 'Wird aus dem Dateinamen übernommen';

  @override
  String get trash => 'Papierkorb';

  @override
  String get trashEmpty => 'Papierkorb ist leer';

  @override
  String get trashEmptyMessage =>
      'Gelöschte Dokumente bleiben eine Zeit lang auf dem Server, bevor sie endgültig entfernt werden.';

  @override
  String get trashUnsupported => 'Dieser Server hat keinen Papierkorb (Paperless-ngx 2.10 oder neuer erforderlich).';

  @override
  String get undo => 'Rückgängig';

  @override
  String get unlock => 'Entsperren';

  @override
  String get unlockReason => 'ngxMobile entsperren';

  @override
  String get untitled => 'Ohne Titel';

  @override
  String get upToDate => 'Aktuell';

  @override
  String upToDateVersion(String version) {
    return 'ngxMobile $version ist aktuell';
  }

  @override
  String updateAvailableVersion(String version) {
    return 'Version $version ist verfügbar';
  }

  @override
  String get updateBadge => 'Update';

  @override
  String updateCheckFailed(String error) {
    return 'Update-Prüfung fehlgeschlagen: $error';
  }

  @override
  String get updateNotChecked => 'Updates werden über GitHub Releases geprüft.';

  @override
  String updatedDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente aktualisiert',
      one: 'Dokument aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String get upload => 'Hochladen';

  @override
  String get uploadDone => 'Fertig';

  @override
  String get uploadFailed => 'Fehlgeschlagen';

  @override
  String uploadFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien hochladen',
      one: '1 Datei hochladen',
    );
    return '$_temp0';
  }

  @override
  String get uploadOcrHint =>
      'Paperless-ngx führt die Texterkennung durch und wendet seine Zuordnungsregeln auf dem Server an. Leere Felder werden automatisch befüllt.';

  @override
  String get uploadProcessing => 'Wird auf dem Server verarbeitet (OCR)…';

  @override
  String get uploadQueue => 'Upload-Warteschlange';

  @override
  String get uploadQueueEmpty => 'Keine Uploads';

  @override
  String get uploadQueueEmptyMessage => 'Hochgeladene Dokumente und ihr Verarbeitungsstatus erscheinen hier.';

  @override
  String uploadQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Uploads gestartet',
      one: 'Upload gestartet',
    );
    return '$_temp0';
  }

  @override
  String uploadQueuedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien in Warteschlange – werden hochgeladen, sobald du online bist',
      one: 'In Warteschlange – wird hochgeladen, sobald du online bist',
    );
    return '$_temp0';
  }

  @override
  String get uploadQueuedState => 'Wartet';

  @override
  String uploadUploading(int percent) {
    return 'Wird hochgeladen $percent %';
  }

  @override
  String get uploadWaitingRetry => 'Wartet auf Verbindung';

  @override
  String get uploadsShort => 'Uploads';

  @override
  String get useBiometrics => 'Biometrie verwenden';

  @override
  String get username => 'Benutzername';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get viewRelease => 'Release ansehen';

  @override
  String get welcomeMessage =>
      'Melde dich an deinem eigenen Paperless-ngx-Server an. Deine Dokumente bleiben auf deinem Server und diesem Gerät.';

  @override
  String get welcomeTitle => 'Mit Paperless-ngx verbinden';

  @override
  String get wifiOnly => 'Nur über WLAN';

  @override
  String get wifiOnlySubtitle =>
      'Automatische Synchronisierung nutzt keine mobilen Daten. Manuell ist sie immer möglich.';

  @override
  String get yesterday => 'gestern';

  @override
  String get yourChange => 'Deine Änderung';
}
