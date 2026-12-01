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
  String activeUploads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Uploads laufen',
      one: '1 Upload läuft',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Hinzufügen';

  @override
  String get addCustomField => 'Feld hinzufügen';

  @override
  String get addDocument => 'Dokument hinzufügen';

  @override
  String get addDocumentSubtitle => 'Wie soll das Dokument zu Paperless kommen?';

  @override
  String get addFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get addFile => 'Datei hochladen';

  @override
  String get addFileSubtitle => 'PDF, Bilder oder andere Dateien vom Gerät';

  @override
  String get addHomeWidget => 'Widget zum Startbildschirm hinzufügen';

  @override
  String get addHomeWidgetSubtitle => 'Anzahl im Posteingang mit Knöpfen zum Scannen und Hochladen';

  @override
  String get addNote => 'Notiz hinzufügen';

  @override
  String get addReceiptSubtitle => 'QR-Code eines Kassenbons auslesen';

  @override
  String get addScanner => 'Scanner';

  @override
  String get addScannerSubtitle => 'Seiten mit der Kamera erfassen – Ränder werden erkannt';

  @override
  String get addServer => 'Server hinzufügen';

  @override
  String get added => 'Hinzugefügt';

  @override
  String get addressBook => 'Adressbuch';

  @override
  String get addressBookEmpty => 'Keine Kontakte';

  @override
  String get addressBookEmptyHint => 'Füge eine Adresse hinzu, um sie wiederzuverwenden.';

  @override
  String get addressBookSubtitle => 'Absender- und Empfängeradressen verwalten';

  @override
  String get addressCity => 'Ort';

  @override
  String get addressCompany => 'Firma';

  @override
  String get addressCompanyOptional => 'Firma (optional)';

  @override
  String get addressCountry => 'Land';

  @override
  String get addressDepartment => 'Abteilung';

  @override
  String get addressEmail => 'E-Mail';

  @override
  String get addressExtraLine => 'Adresszusatz';

  @override
  String get addressFirstName => 'Vorname';

  @override
  String get addressFurtherDetails => 'Weitere Angaben';

  @override
  String get addressIncomplete => 'Bitte mindestens Name und Anschrift eingeben';

  @override
  String get addressLastName => 'Nachname';

  @override
  String get addressPhone => 'Telefon';

  @override
  String get addressPostalCode => 'PLZ';

  @override
  String get addressSalutation => 'Anrede';

  @override
  String get addressState => 'Bundesstaat / Provinz';

  @override
  String get addressStreet => 'Straße und Hausnummer';

  @override
  String get addressTitle => 'Titel';

  @override
  String get allDocuments => 'Alle Dokumente';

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
  String get applyTemplateMessage => 'Betreff und Text des aktuellen Briefes werden ersetzt.';

  @override
  String applyTemplateTitle(String name) {
    return '$name anwenden?';
  }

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
  String asnInvalid(String value) {
    return 'Ungültige ASN: $value';
  }

  @override
  String get asnNotFoundMessage => 'Es wurde kein passendes Dokument gefunden.';

  @override
  String get asnNotFoundOffline => 'Im Offline-Spiegel ist kein passendes Dokument vorhanden.';

  @override
  String asnNotFoundTitle(int asn) {
    return 'Kein Dokument für ASN $asn';
  }

  @override
  String get asnPrefix => 'ASN-Präfix';

  @override
  String get asnPrefixHint =>
      'Wie PAPERLESS_CONSUMER_ASN_BARCODE_PREFIX auf deinem Server (Standard: ASN). Aufkleber nur mit der Nummer werden ebenfalls erkannt.';

  @override
  String get asnStickers => 'ASN-Aufkleber';

  @override
  String get asnUploadWith => 'Mit dieser ASN hochladen';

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
  String get caCertificate => 'Eigenes CA-Zertifikat';

  @override
  String get caCertificateHint =>
      'Serverzertifikate, die von dieser Zertifizierungsstelle ausgestellt wurden, gelten für diesen Server als vertrauenswürdig.';

  @override
  String get caCertificateNone => 'Keins – tippen, um eine PEM- oder DER-Datei zu importieren';

  @override
  String get cacheCleared => 'Cache geleert';

  @override
  String get cacheLimit => 'Cache-Grenze';

  @override
  String get cached => 'Cache';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraPermissionDenied => 'Kameraberechtigung verweigert';

  @override
  String get cameraUnavailable => 'Kamera nicht verfügbar';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get cannotDeleteAllPages => 'Mindestens eine Seite muss erhalten bleiben';

  @override
  String get certificateExpired => 'Abgelaufen';

  @override
  String get certificateFingerprint => 'SHA-256-Fingerabdruck';

  @override
  String get certificateInvalid =>
      'Das Zertifikat konnte nicht gelesen werden. Prüfe Passwort und Format (PKCS#12 oder PEM mit privatem Schlüssel).';

  @override
  String get certificateIssuer => 'Ausgestellt von';

  @override
  String get certificatePassword => 'Zertifikatspasswort';

  @override
  String certificatePasswordTitle(String name) {
    return 'Passwort für $name';
  }

  @override
  String get certificateSelfSigned => 'Selbstsigniert';

  @override
  String get certificateSubject => 'Ausgestellt für';

  @override
  String get certificateValidity => 'Gültig';

  @override
  String get certificates => 'Zertifikate';

  @override
  String certificatesConfigured(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zertifikate eingerichtet',
      one: '1 Zertifikat eingerichtet',
    );
    return '$_temp0';
  }

  @override
  String get certificatesSaved => 'Zertifikate gespeichert';

  @override
  String get certificatesSubtitle => 'Client-Zertifikat (mTLS), eigene CA, selbstsignierte Zertifikate';

  @override
  String get cfAddCondition => 'Bedingung hinzufügen';

  @override
  String get cfByValue => 'Wert';

  @override
  String cfConditionContains(String name, String text) {
    return '$name enthält „$text“';
  }

  @override
  String cfConditionExists(String name) {
    return '$name vorhanden';
  }

  @override
  String get cfContains => 'Enthält';

  @override
  String get cfFilterEmpty =>
      'Nach Werten benutzerdefinierter Felder filtern, z. B. einem Betragsbereich oder Fälligkeitsdatum.';

  @override
  String get cfFrom => 'Von';

  @override
  String get cfHasField => 'Feld vorhanden';

  @override
  String cfHasFieldHint(String name) {
    return 'Zeigt Dokumente, die das Feld „$name“ haben – unabhängig vom Wert.';
  }

  @override
  String get cfTo => 'Bis';

  @override
  String get cfTypeBoolean => 'Ja/Nein';

  @override
  String get cfTypeDate => 'Datum';

  @override
  String get cfTypeDocumentLink => 'Dokumentverknüpfung';

  @override
  String get cfTypeInteger => 'Ganzzahl';

  @override
  String get cfTypeLongText => 'Langer Text';

  @override
  String get cfTypeMonetary => 'Geldbetrag';

  @override
  String get cfTypeNumber => 'Zahl';

  @override
  String get cfTypeSelect => 'Auswahl';

  @override
  String get cfTypeText => 'Text';

  @override
  String get cfTypeUrl => 'Link';

  @override
  String get changeDelete => 'Löschen';

  @override
  String get changeLayout => 'Ansicht wechseln';

  @override
  String get changePin => 'PIN ändern';

  @override
  String get changelog => 'Neuigkeiten';

  @override
  String get changelogInstalled => 'Installiert';

  @override
  String get changelogSubtitle => 'Änderungen in jeder Version';

  @override
  String get changelogUnreleased => 'Demnächst';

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
  String get chooseRecipient => 'Empfänger auswählen';

  @override
  String get chooseSender => 'Absender auswählen';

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
  String get clientCertificate => 'Client-Zertifikat (mTLS)';

  @override
  String get clientCertificateFromFile => 'Datei importieren';

  @override
  String get clientCertificateFromFileSubtitle => '.p12 / .pfx oder PEM – wird verschlüsselt in der App gespeichert';

  @override
  String get clientCertificateFromSystem => 'Aus dem Android-Zertifikatsspeicher';

  @override
  String get clientCertificateFromSystemSubtitle =>
      'Ein auf dem Gerät installiertes Zertifikat verwenden. Der Schlüssel bleibt in Android und wird nur genutzt, nie exportiert.';

  @override
  String get clientCertificateHint =>
      'Wird vorgezeigt, wenn der Server oder sein Reverse-Proxy Mutual TLS verlangt – für API, Uploads, Downloads, Hintergrund-Sync und Single Sign-on. Wird verschlüsselt nur auf diesem Gerät gespeichert.';

  @override
  String get clientCertificateNone => 'Keins – tippen, um eine .p12/.pfx- oder PEM-Datei zu importieren';

  @override
  String clientCertificateSystem(String alias) {
    return 'Android-Zertifikatsspeicher: $alias';
  }

  @override
  String get color => 'Farbe';

  @override
  String get configured => 'Eingerichtet';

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
  String get country => 'Land';

  @override
  String get countryNotSpecified => 'Nicht angegeben';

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
  String get currency => 'Währung';

  @override
  String get currencyHint => 'Dreistelliger Code wie EUR oder USD; leer = Standard des Servers';

  @override
  String get customFields => 'Benutzerdefinierte Felder';

  @override
  String get customFieldsShort => 'Felder';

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
  String get defaultTemplates => 'Standardvorlagen';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteAnyway => 'Trotzdem löschen';

  @override
  String deleteConflictMessage(String time) {
    return 'Dieses Dokument wurde auf dem Server geändert ($time), nachdem du es offline gelöscht hast.';
  }

  @override
  String get deleteContactTitle => 'Kontakt löschen?';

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
  String get deleteLetterFiledMessage =>
      'Nur der Brief in der App wird gelöscht. Das in Paperless-ngx abgelegte Dokument bleibt erhalten.';

  @override
  String get deleteLetterMessage => 'Der Entwurf wird endgültig gelöscht.';

  @override
  String get deleteLetterTitle => 'Brief löschen?';

  @override
  String get deleteNote => 'Notiz löschen?';

  @override
  String get deleteNoteMessage => 'Dies kann nicht rückgängig gemacht werden.';

  @override
  String get deleteOriginal => 'Original danach löschen';

  @override
  String get deleteOriginals => 'Originale löschen';

  @override
  String get deleteOriginalsHint => 'Nachdem das neue Dokument erfolgreich erstellt wurde';

  @override
  String get deletePages => 'Seiten löschen';

  @override
  String deletePagesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die $count ausgewählten Seiten werden aus dem Dokument entfernt.',
      one: 'Die ausgewählte Seite wird aus dem Dokument entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get deletePagesHint => 'Zu löschende Seiten antippen';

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
  String get detailsAssignment => 'Zuordnung';

  @override
  String get detailsDates => 'Daten';

  @override
  String get detailsFile => 'Datei';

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
  String get duplicateLetter => 'Brief duplizieren';

  @override
  String get duplicateTemplate => 'Vorlage duplizieren';

  @override
  String get dynamicColor => 'Dynamische Farben';

  @override
  String get dynamicColorSubtitle => 'Farben aus dem Hintergrundbild verwenden';

  @override
  String get dynamicColorUnsupported => 'Erfordert Android 12 oder neuer';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get editContact => 'Kontakt bearbeiten';

  @override
  String get editDocument => 'Dokument bearbeiten';

  @override
  String get editLabelTitle => 'Bearbeiten';

  @override
  String get editLetter => 'Brief bearbeiten';

  @override
  String get editOfflineHint =>
      'Du bist offline. Änderungen werden lokal gespeichert und automatisch synchronisiert; Konflikte mit neueren Serverdaten werden erkannt.';

  @override
  String get editPages => 'Seiten bearbeiten';

  @override
  String get editServer => 'Server bearbeiten';

  @override
  String get editTags => 'Tags bearbeiten';

  @override
  String get editTemplate => 'Vorlage bearbeiten';

  @override
  String get emptyTrash => 'Papierkorb leeren';

  @override
  String get enterAsn => 'ASN eingeben';

  @override
  String get enterPin => 'Gib deine PIN ein';

  @override
  String get errorCaCertificate => 'Das CA-Zertifikat konnte nicht gelesen werden (PEM oder DER erwartet).';

  @override
  String get errorCancelled => 'Abgebrochen.';

  @override
  String get errorCertificate =>
      'Das Serverzertifikat ist nicht vertrauenswürdig. Importiere dein CA-Zertifikat oder vertraue dem Serverzertifikat unter Zertifikate.';

  @override
  String get errorClientCertificate =>
      'Der Server verlangt ein Client-Zertifikat oder hat das eingerichtete abgelehnt. Importiere ein gültiges Client-Zertifikat unter Zertifikate.';

  @override
  String errorClientCertificateDetails(String details) {
    return 'Der Server verlangt ein Client-Zertifikat oder hat das eingerichtete abgelehnt. Importiere ein gültiges Client-Zertifikat unter Zertifikate. ($details)';
  }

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
  String get fileLetter => 'In Paperless ablegen';

  @override
  String fileLetterMessage(String name) {
    return 'Der fertige Brief wird auf $name hochgeladen.';
  }

  @override
  String get fileLetterTitle => 'Brief ablegen?';

  @override
  String get fileNotOffline => 'Die Datei ist nicht offline verfügbar.';

  @override
  String get filePickerLocked => 'ngxMobile ist gesperrt. Öffne die App und entsperre sie, um Dokumente auszuwählen.';

  @override
  String get filterDate => 'Datum';

  @override
  String get flashlight => 'Taschenlampe';

  @override
  String get floatingNavBar => 'Schwebende Navigationsleiste';

  @override
  String get floatingNavBarSubtitle => 'Abgerundete Leiste, die über dem Inhalt schwebt';

  @override
  String get formatBold => 'Fett';

  @override
  String get formatBullet => 'Aufzählung';

  @override
  String get formatItalic => 'Kursiv';

  @override
  String get formatUnderline => 'Unterstrichen';

  @override
  String get fromAddressBook => 'Aus dem Adressbuch';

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
  String get inboxAllDone => 'Alles erledigt – nichts Neues im Posteingang';

  @override
  String get inboxEmpty => 'Dein Posteingang ist leer.';

  @override
  String get inboxTag => 'Posteingangs-Tag';

  @override
  String get inboxTagHint => 'Neue Dokumente erhalten diesen Tag automatisch.';

  @override
  String inboxWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente warten auf dich',
      one: '1 Dokument wartet auf dich',
    );
    return '$_temp0';
  }

  @override
  String get includePrereleases => 'Vorabversionen einbeziehen';

  @override
  String get info => 'Informationen';

  @override
  String get integration => 'Integration';

  @override
  String get invalidNumber => 'Bitte eine gültige Zahl eingeben';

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
  String get keyChainInstall => 'Zertifikat installieren';

  @override
  String get keyChainInstallFailed =>
      'Das Zertifikat wurde nicht in Android installiert. Alternativ kannst du die Datei direkt in die App importieren.';

  @override
  String get keyChainNothingChosenMessage =>
      'Android hat kein Zertifikat zurückgegeben. Meist ist noch kein Client-Zertifikat im Android-Zertifikatsspeicher installiert, oder es wurde als „WLAN-Zertifikat“ installiert (Apps stehen nur „VPN- und App-Nutzerzertifikate“ zur Verfügung).\n\nDu kannst jetzt eine .p12-/.pfx-Datei in den Android-Speicher installieren – Android fragt nach dem Passwort und einem Namen. Lehnt Android die Datei ab, exportiere sie mit Legacy-Verschlüsselung (openssl pkcs12 -export -legacy …) oder importiere sie stattdessen direkt in die App.';

  @override
  String get keyChainNothingChosenTitle => 'Kein Zertifikat ausgewählt';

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
  String get letterAlreadyFiled => 'Dieser Brief wurde bereits abgelegt';

  @override
  String get letterClosing => 'Grußformel';

  @override
  String get letterContent => 'Inhalt';

  @override
  String get letterDate => 'Datum';

  @override
  String get letterDefaults => 'Vorgaben für neue Briefe';

  @override
  String get letterDefaultsHint =>
      'Format, Schrift und Stil gelten für neue Briefe; jeder Brief kann einzeln angepasst werden.';

  @override
  String get letterDrafts => 'Entwürfe';

  @override
  String get letterEnclosures => 'Anlagen';

  @override
  String get letterEnclosuresHint => 'Eine Anlage pro Zeile';

  @override
  String get letterFiled => 'Brief abgelegt';

  @override
  String letterFiling(String name) {
    return 'Ablegen auf $name';
  }

  @override
  String get letterFont => 'Schrift';

  @override
  String get letterFontSans => 'Serifenlos';

  @override
  String get letterFontSerif => 'Mit Serifen';

  @override
  String get letterFontSize => 'Schriftgröße';

  @override
  String get letterFooter => 'Fußzeile';

  @override
  String get letterFooterHint => 'Zum Beispiel Bankverbindung, bis zu drei Zeilen';

  @override
  String get letterFormat => 'Format';

  @override
  String get letterFormatAustria => 'Österreich';

  @override
  String get letterFormatDinA => 'DIN 5008 Form A';

  @override
  String get letterFormatDinB => 'DIN 5008 Form B';

  @override
  String get letterFormatFrance => 'Frankreich';

  @override
  String get letterFormatSwitzerland => 'Schweiz';

  @override
  String get letterFormatUk => 'Großbritannien';

  @override
  String get letterFormatUs => 'US Letter';

  @override
  String get letterIncomplete => 'Absender, Empfänger, Betreff und Text sind erforderlich';

  @override
  String get letterLayout => 'Brieflayout';

  @override
  String get letterMoreOptions => 'Weitere Optionen';

  @override
  String get letterMoreOptionsSubtitle => 'Datum, Bezugszeichen, Anrede, Grußformel, Anlagen und Fußzeile';

  @override
  String get letterOurReference => 'Unser Zeichen';

  @override
  String get letterPaperless => 'Paperless';

  @override
  String get letterPaperlessHint =>
      'Der Brief wird als PDF hochgeladen – mit dem Betreff als Titel, dem Briefdatum, diesem Korrespondenten sowie Dokumenttyp und Tags aus Einstellungen → Briefe.';

  @override
  String get letterPlace => 'Ort (optional)';

  @override
  String get letterQueuedOffline => 'Brief wird später abgelegt';

  @override
  String get letterRecipient => 'Empfänger';

  @override
  String get letterRecipientEmpty => 'Empfänger auswählen';

  @override
  String get letterSalutationLine => 'Anrede im Brief';

  @override
  String get letterSaved => 'Brief gespeichert';

  @override
  String get letterSender => 'Absender';

  @override
  String get letterSenderEmpty => 'Absender auswählen';

  @override
  String get letterSignatureName => 'Name unter der Unterschrift';

  @override
  String get letterStyleClassic => 'Klassisch';

  @override
  String get letterStyleModern => 'Modern';

  @override
  String get letterSubject => 'Betreff';

  @override
  String get letterTemplate => 'Vorlage';

  @override
  String get letterTemplates => 'Vorlagen';

  @override
  String get letterTemplatesSubtitle => 'Standard- und eigene Briefvorlagen';

  @override
  String get letterText => 'Text';

  @override
  String get letterTextHint =>
      'Eine Leerzeile beginnt einen neuen Absatz. „- “ am Zeilenanfang erstellt eine Aufzählung.';

  @override
  String get letterYourMessage => 'Ihre Nachricht vom';

  @override
  String get letterYourReference => 'Ihr Zeichen';

  @override
  String get letters => 'Briefe';

  @override
  String get lettersEmpty => 'Noch keine Briefe';

  @override
  String get lettersEmptyHint => 'Erstelle einen Brief oder starte mit einer Vorlage.';

  @override
  String get lettersFiled => 'Abgelegte Briefe';

  @override
  String get lettersSettingsSubtitle => 'Format, Schrift, Ablage, Vorlagen, Adressbuch';

  @override
  String get lettersToInbox => 'Neue Briefe in den Posteingang';

  @override
  String get lettersToInboxSubtitle =>
      'Paperless versieht neue Dokumente mit Posteingangs-Tags. Aus: Bei abgelegten Briefen werden sie wieder entfernt – du hast sie ja selbst geschrieben.';

  @override
  String get licenses => 'Open-Source-Lizenzen';

  @override
  String get linkDocument => 'Dokument verknüpfen';

  @override
  String linkedDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verknüpfte Dokumente',
      one: '1 verknüpftes Dokument',
    );
    return '$_temp0';
  }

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
  String get merge => 'Zusammenführen';

  @override
  String get mergeChanges => 'Nur konfliktfreie Änderungen übernehmen';

  @override
  String get mergeDocuments => 'Dokumente zusammenführen';

  @override
  String get mergeHint =>
      'Zum Ändern der Reihenfolge ziehen. Das ausgewählte Dokument liefert Titel, Tags und weitere Metadaten.';

  @override
  String get mergeQueued => 'Das zusammengeführte Dokument wird verarbeitet und erscheint gleich';

  @override
  String get metadataOptional => 'Metadaten (optional)';

  @override
  String get metadataSource => 'Metadaten';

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
  String get more => 'Mehr';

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
  String get navigation => 'Navigation';

  @override
  String get never => 'Nie';

  @override
  String get newContact => 'Neuer Kontakt';

  @override
  String get newDocumentNotificationsOff => 'Benachrichtigungen für neue Dokumente aus';

  @override
  String get newDocumentNotificationsOn => 'Benachrichtigungen für neue Dokumente an';

  @override
  String get newLetter => 'Neuer Brief';

  @override
  String get newPin => 'Neue PIN (4–8 Ziffern)';

  @override
  String get newSenderAddress => 'Neue Absenderadresse';

  @override
  String get newTemplate => 'Neue Vorlage';

  @override
  String get no => 'Nein';

  @override
  String get noContent => 'Kein Textinhalt';

  @override
  String get noContentMessage => 'Paperless-ngx hat in diesem Dokument keinen Text erkannt.';

  @override
  String get noCustomFieldsOnServer =>
      'Auf dem Server sind keine benutzerdefinierten Felder angelegt. Sie werden in der Weboberfläche von Paperless-ngx erstellt.';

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
  String get noTemplate => 'Keine Vorlage';

  @override
  String nonConflictingFields(String fields) {
    return 'Ohne Konflikt ebenfalls geändert: $fields';
  }

  @override
  String get none => 'Keine';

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
  String get offlineAllDocuments => 'Alle Dokumente offline verfügbar';

  @override
  String get offlineAllDocumentsConfirm => 'Herunterladen';

  @override
  String offlineAllDocumentsConfirmMessage(int count) {
    return 'Die Dateien aller $count Dokumente werden heruntergeladen und auf diesem Gerät behalten. Das kann viel Speicherplatz und Datenvolumen brauchen. Mit „Nur über WLAN“ läuft der Download nur im WLAN; ein unterbrochener Download wird beim nächsten Sync fortgesetzt.';
  }

  @override
  String get offlineAllDocumentsConfirmTitle => 'Alle Dokumente herunterladen?';

  @override
  String get offlineAllDocumentsSubtitle =>
      'Lädt beim Synchronisieren die Dateien aller Dokumente herunter und hält sie aktuell – ohne Cache-Grenze.';

  @override
  String get offlineAvailable => 'Offline verfügbar';

  @override
  String get offlineBanner =>
      'Offline – lokal gespeicherte Daten werden angezeigt. Änderungen werden später synchronisiert.';

  @override
  String get offlineContent => 'OCR-Text einbeziehen';

  @override
  String get offlineContentSubtitle => 'Ermöglicht Offline-Inhaltssuche; benötigt mehr Speicher';

  @override
  String offlineCoverage(int offline, int total) {
    return '$offline von $total Dokumenten auf diesem Gerät';
  }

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
  String get onboarding1Text =>
      'ngxMobile ist die App für deinen eigenen Paperless-ngx-Server: Archiv durchsuchen, ansehen und bearbeiten – wo immer du bist.';

  @override
  String get onboarding1Title => 'Deine Dokumente immer dabei';

  @override
  String get onboarding2Text =>
      'Briefe mit der Kamera scannen, Kassenbons erfassen oder Dateien aus anderen Apps teilen – die Texterkennung übernimmt Paperless-ngx.';

  @override
  String get onboarding2Title => 'Scannen und hochladen';

  @override
  String get onboarding3Text =>
      'Dein Archiv wird auf dem Gerät gespiegelt. Änderungen ohne Verbindung werden synchronisiert, sobald du wieder online bist.';

  @override
  String get onboarding3Title => 'Funktioniert offline';

  @override
  String get onboarding4Text =>
      'Keine Cloud, kein Tracking: Deine Dokumente gehen nur an deinen eigenen Server. App-Sperre, Client-Zertifikate und ein sicher gespeichertes Zugangstoken schützen deine Daten.';

  @override
  String get onboarding4Title => 'Privat und sicher';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingStart => 'Los geht\'s';

  @override
  String get open => 'Öffnen';

  @override
  String get openDocument => 'Dokument öffnen';

  @override
  String get openInBrowser => 'Im Browser öffnen';

  @override
  String get openWithOtherApp => 'Mit anderer App öffnen';

  @override
  String get optional => 'Optional';

  @override
  String get organize => 'Organisieren';

  @override
  String get originalFile => 'Originaldatei';

  @override
  String get ownAddress => 'Eigene Adresse';

  @override
  String get ownAddressHint => 'Kann als Absender verwendet werden';

  @override
  String get ownTemplates => 'Meine Vorlagen';

  @override
  String get owner => 'Eigentümer';

  @override
  String pageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Seiten', one: '1 Seite');
    return '$_temp0';
  }

  @override
  String pageNumber(int page) {
    return 'Seite $page';
  }

  @override
  String pageOf(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get pageOperationRunning => 'Paperless-ngx bearbeitet das PDF …';

  @override
  String get pageOperationsOnline => 'Seiten bearbeiten geht nur mit Verbindung zum Server';

  @override
  String get pageOverview => 'Seitenübersicht';

  @override
  String pageRange(int count) {
    return '1 – $count';
  }

  @override
  String get pages => 'Seiten';

  @override
  String pagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten ausgewählt',
      one: '1 Seite ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get pagesUpdated => 'Dokument aktualisiert';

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
  String get preview => 'Vorschau';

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
  String get receiptAutoUpload => 'Automatisch hochladen';

  @override
  String get receiptAutoUploadSubtitle =>
      'An: Kassenbons werden sofort mit den Tags oben abgelegt. Aus: Das Upload-Formular öffnet sich, damit du sie vorher prüfen kannst.';

  @override
  String get receiptDownloadFailed => 'Kassenbon konnte nicht geladen werden';

  @override
  String receiptDownloading(String host) {
    return 'Kassenbon von $host wird geladen…';
  }

  @override
  String receiptFiling(String name) {
    return 'Kassenbon-Ablage auf $name';
  }

  @override
  String get receiptNoDocumentFound => 'Auf dieser Seite wurde keine PDF oder kein Bild gefunden.';

  @override
  String receiptNoLinkMessage(String value) {
    return 'Dieser Code wurde nicht als Kassenbon-Link erkannt: $value';
  }

  @override
  String get receiptNoLinkTitle => 'Kein Kassenbon-Link';

  @override
  String get receiptQueued => 'Kassenbon wird abgelegt';

  @override
  String get receiptTseMessage =>
      'Dieser QR-Code ist die TSE-Signatur eines Papierbelegs (Kassensicherungsverordnung), kein Link zu einem digitalen Kassenbon. Scanne oder fotografiere stattdessen den Beleg selbst.';

  @override
  String get receiptTseTitle => 'TSE-Signatur';

  @override
  String get receiptsAndAsn => 'Kassenbons & ASN';

  @override
  String get receiptsAndAsnSubtitle => 'Tags und Dokumenttyp für Kassenbons, Präfix der ASN-Aufkleber';

  @override
  String get recentSearches => 'Letzte Suchen';

  @override
  String get recentlyAdded => 'Neu hinzugefügt';

  @override
  String get recentlyOpened => 'Zuletzt angesehen';

  @override
  String get recommendApp => 'ngxMobile weiterempfehlen';

  @override
  String get recommendAppSubtitle => 'Teile die App mit Freunden und Kollegen';

  @override
  String get recommendSubject => 'ngxMobile – die App für Paperless-ngx';

  @override
  String recommendText(String url) {
    return 'Ich verwalte meine Dokumente mit ngxMobile, der App für Paperless-ngx: $url';
  }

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
  String removeField(String name) {
    return '$name entfernen';
  }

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
  String get rotate => 'Drehen';

  @override
  String get rotate180 => 'Um 180° drehen';

  @override
  String get rotateHint => 'Dreht alle Seiten';

  @override
  String get rotateLeft => 'Nach links drehen';

  @override
  String get rotateRight => 'Nach rechts drehen';

  @override
  String rotationDegrees(int degrees) {
    return 'Um $degrees° drehen';
  }

  @override
  String get salutation => 'Anrede';

  @override
  String get salutationMr => 'Herr';

  @override
  String get salutationMs => 'Frau';

  @override
  String get salutationMx => 'Divers';

  @override
  String get salutationNone => 'Keine';

  @override
  String get save => 'Speichern';

  @override
  String get saveDraft => 'Entwurf speichern';

  @override
  String get saveOriginal => 'Originaldatei speichern';

  @override
  String get saveSearch => 'Suche speichern';

  @override
  String get saveToAddressBook => 'Im Adressbuch speichern';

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
  String get scanAgain => 'Erneut scannen';

  @override
  String get scanAsn => 'ASN-Aufkleber scannen';

  @override
  String get scanAsnHint => 'Den ASN-Aufkleber in den Rahmen halten';

  @override
  String get scanReceipt => 'Kassenbon scannen';

  @override
  String get scanReceiptHint => 'Den QR-Code des Kassenbons in den Rahmen halten';

  @override
  String get scannerUnavailable =>
      'Der Dokumentenscanner ist auf diesem Gerät nicht verfügbar. Verwende stattdessen die Kamera.';

  @override
  String get searchContacts => 'Kontakte durchsuchen';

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
  String get serverSection => 'Server';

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
  String get showInFilePicker => 'In der Dateiauswahl anzeigen';

  @override
  String get showInFilePickerLockHint =>
      'Bei aktiver App-Sperre sind die Dokumente nach dem Entsperren einige Minuten verfügbar.';

  @override
  String get showInFilePickerSubtitle =>
      'Andere Apps können deine Dokumente direkt aus ngxMobile auswählen – z. B. für einen Upload oder einen E-Mail-Anhang –, ohne dass du sie vorher speichern musst.';

  @override
  String get showingOfflineCopy => 'Server nicht erreichbar – Offline-Kopie wird angezeigt.';

  @override
  String get signIn => 'Anmeldung';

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
  String get split => 'Aufteilen';

  @override
  String splitAfterPage(int page) {
    return 'Nach Seite $page teilen';
  }

  @override
  String get splitHint => 'Schere nach einer Seite antippen, um dort zu teilen';

  @override
  String splitParts(int count) {
    return 'Erstellt $count Dokumente';
  }

  @override
  String splitQueued(int count) {
    return '$count neue Dokumente werden verarbeitet und erscheinen gleich';
  }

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
  String syncStepDownload(int current, int total) {
    return 'Dokumente werden heruntergeladen: $current von $total…';
  }

  @override
  String get syncStepFiles => 'Offline-Dateien werden aktualisiert…';

  @override
  String get syncStepLabels => 'Tags und Korrespondenten werden aktualisiert…';

  @override
  String get syncStepMirror => 'Offline-Daten werden aktualisiert…';

  @override
  String get syncStepPush => 'Änderungen werden gesendet…';

  @override
  String get syncedLabel => 'Synchronisiert';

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
  String get templateDisclaimer =>
      'Unverbindliche Muster ohne Gewähr für Richtigkeit, Vollständigkeit und rechtliche Wirksamkeit. Sie ersetzen keine Rechtsberatung. Prüfe Fristen und Formvorgaben im Einzelfall, auch ob eine handschriftliche Unterschrift nötig ist.';

  @override
  String get templateName => 'Vorlagenname';

  @override
  String get templatePlaceholderHint => 'Nutze [eckige Klammern] für Werte, die ersetzt werden sollen.';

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
  String get tools => 'Werkzeuge';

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
  String get trustCertificate => 'Vertrauen';

  @override
  String trustCertificateMessage(String host) {
    return 'Das Zertifikat von $host konnte nicht überprüft werden. Vertraue ihm nur, wenn es das Zertifikat deines Servers ist (z. B. ein selbstsigniertes) – vergleiche den Fingerabdruck mit dem Zertifikat auf deinem Server.';
  }

  @override
  String get trustCertificateTitle => 'Nicht vertrauenswürdiges Zertifikat';

  @override
  String get trustSystemCertificates => 'System-Zertifizierungsstellen vertrauen';

  @override
  String get trustSystemCertificatesOff =>
      'Nur die eigene CA und vertrauenswürdige (gepinnte) Zertifikate werden akzeptiert. Beim nächsten Verbinden wirst du gefragt, ob du dem Serverzertifikat vertraust.';

  @override
  String get trustSystemCertificatesOn => 'Zertifikate öffentlich vertrauenswürdiger CAs werden akzeptiert.';

  @override
  String get trustedCertificates => 'Vertrauenswürdige Serverzertifikate';

  @override
  String get trustedCertificatesHint =>
      'Selbstsignierte oder sonst nicht vertrauenswürdige Zertifikate, die du akzeptiert hast. Genau diese Zertifikate (per SHA-256-Fingerabdruck) werden akzeptiert – die Prüfung wird nie abgeschaltet.';

  @override
  String get trustedCertificatesNone => 'Keine';

  @override
  String get undo => 'Rückgängig';

  @override
  String get unlock => 'Entsperren';

  @override
  String get unlockReason => 'ngxMobile entsperren';

  @override
  String get untitled => 'Ohne Titel';

  @override
  String get untitledLetter => 'Unbenannter Brief';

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
  String get writeLetter => 'Brief schreiben';

  @override
  String get writeLetterSubtitle => 'Brief verfassen und als PDF ablegen';

  @override
  String get yes => 'Ja';

  @override
  String get yesterday => 'gestern';

  @override
  String get yourChange => 'Deine Änderung';
}
