// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutApp => 'About ngxMobile';

  @override
  String get aboutSync => 'How synchronization works';

  @override
  String get accentColor => 'Accent color';

  @override
  String get account => 'Account';

  @override
  String get active => 'Active';

  @override
  String activeUploads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uploads in progress',
      one: '1 upload in progress',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Add';

  @override
  String get addCustomField => 'Add field';

  @override
  String get addDocument => 'Add document';

  @override
  String get addDocumentSubtitle => 'How should the document get into Paperless?';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get addFile => 'Upload file';

  @override
  String get addFileSubtitle => 'PDF, images or other files from this device';

  @override
  String get addHomeWidget => 'Add widget to home screen';

  @override
  String get addHomeWidgetSubtitle => 'Inbox count with buttons for scanning and uploading';

  @override
  String get addNote => 'Add a note';

  @override
  String get addReceiptSubtitle => 'Read the QR code of a receipt';

  @override
  String get addScanner => 'Scanner';

  @override
  String get addScannerSubtitle => 'Capture pages with the camera – edges are detected';

  @override
  String get addServer => 'Add server';

  @override
  String get added => 'Added';

  @override
  String get addressBook => 'Address book';

  @override
  String get addressBookEmpty => 'No contacts';

  @override
  String get addressBookEmptyHint => 'Add an address to use it repeatedly.';

  @override
  String get addressBookSubtitle => 'Manage sender and recipient addresses';

  @override
  String get addressCity => 'City';

  @override
  String get addressCompany => 'Company';

  @override
  String get addressCompanyOptional => 'Company (optional)';

  @override
  String get addressCountry => 'Country';

  @override
  String get addressDepartment => 'Department';

  @override
  String get addressEmail => 'Email';

  @override
  String get addressExtraLine => 'Address supplement';

  @override
  String get addressFirstName => 'First name';

  @override
  String get addressFurtherDetails => 'Further details';

  @override
  String get addressIncomplete => 'Please enter at least a name and address';

  @override
  String get addressLastName => 'Last name';

  @override
  String get addressPhone => 'Phone';

  @override
  String get addressPostalCode => 'Postal code';

  @override
  String get addressSalutation => 'Salutation';

  @override
  String get addressState => 'State / province';

  @override
  String get addressStreet => 'Street and house number';

  @override
  String get addressTitle => 'Title';

  @override
  String get allDocuments => 'All documents';

  @override
  String get allow => 'Allow';

  @override
  String get alreadyArchived => 'Not in the inbox.';

  @override
  String get apiToken => 'API token';

  @override
  String get apiTokenHint => 'Find your token in Paperless-ngx under “My Profile” → “API Auth Token”.';

  @override
  String get app => 'App';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockEnabled => 'App lock enabled';

  @override
  String get appLockOff => 'App lock is off';

  @override
  String get appLockOn => 'App lock is on';

  @override
  String get appLockSubtitle => 'Require a PIN to open the app';

  @override
  String get appLocked => 'ngxMobile is locked';

  @override
  String get appTagline => 'Native mobile client for Paperless-ngx';

  @override
  String get appTitle => 'ngxMobile';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSubtitle => 'Theme, colours, list layout';

  @override
  String get apply => 'Apply';

  @override
  String get applyTemplateMessage => 'This replaces the subject and text of the current letter.';

  @override
  String applyTemplateTitle(String name) {
    return 'Apply $name?';
  }

  @override
  String get archive => 'Archive (remove inbox tags)';

  @override
  String archived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents archived',
      one: 'Document archived',
    );
    return '$_temp0';
  }

  @override
  String get archivedFile => 'Archived version';

  @override
  String get asn => 'Archive serial number';

  @override
  String asnInvalid(String value) {
    return 'Invalid ASN: $value';
  }

  @override
  String get asnNotFoundMessage => 'No matching document was found.';

  @override
  String get asnNotFoundOffline => 'No matching document is available in the offline mirror.';

  @override
  String asnNotFoundTitle(int asn) {
    return 'No document for ASN $asn';
  }

  @override
  String get asnPrefix => 'ASN prefix';

  @override
  String get asnPrefixHint =>
      'As PAPERLESS_CONSUMER_ASN_BARCODE_PREFIX on your server (default ASN). Stickers with just the number are recognised too.';

  @override
  String get asnStickers => 'ASN stickers';

  @override
  String get asnUploadWith => 'Upload with this ASN';

  @override
  String get authPassword => 'Password';

  @override
  String get authToken => 'API token';

  @override
  String get autoOfflineFavorites => 'Keep favorites offline';

  @override
  String get autoOfflineFavoritesSubtitle => 'Downloads the files of favorite documents automatically';

  @override
  String get autoSync => 'Automatic synchronization';

  @override
  String autoSyncEvery(int minutes) {
    return 'Automatic sync every $minutes min';
  }

  @override
  String get autoSyncOff => 'Automatic sync is off';

  @override
  String get autoSyncSubtitle => 'While the app is open and periodically in the background';

  @override
  String get autoUpdateCheck => 'Check for updates automatically';

  @override
  String get autoUpdateCheckSubtitle => 'At most once a day; only contacts api.github.com';

  @override
  String get automatic => 'Automatic';

  @override
  String get backgroundLimitations =>
      'Background sync uses Android WorkManager and iOS Background App Refresh. The operating system decides when it runs (at most every 15 minutes, often less in battery saver or Doze mode; on iOS typically a few times per day). It is therefore not real-time.';

  @override
  String get biometricNotEnrolled => 'No fingerprint or face registered on this device';

  @override
  String get biometricUnlock => 'Unlock with biometrics';

  @override
  String get biometricUnlockSubtitle => 'Fingerprint or Face ID; the PIN remains as fallback';

  @override
  String get biometricUnsupported => 'Not supported on this device';

  @override
  String get blockScreenshots => 'Block screenshots';

  @override
  String get blockScreenshotsSubtitle => 'Prevents screenshots and screen recording of the app';

  @override
  String get caCertificate => 'Own CA certificate';

  @override
  String get caCertificateHint =>
      'Server certificates issued by this certificate authority are trusted for this server.';

  @override
  String get caCertificateNone => 'None – tap to import a PEM or DER file';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get cacheLimit => 'Cache limit';

  @override
  String get cached => 'Cache';

  @override
  String get camera => 'Camera';

  @override
  String get cameraPermissionDenied => 'Camera permission denied';

  @override
  String get cameraUnavailable => 'Camera unavailable';

  @override
  String get cancel => 'Cancel';

  @override
  String get cannotDeleteAllPages => 'At least one page has to remain';

  @override
  String get certificateExpired => 'Expired';

  @override
  String get certificateFingerprint => 'SHA-256 fingerprint';

  @override
  String get certificateInvalid =>
      'The certificate could not be read. Check the password and the format (PKCS#12 or PEM with private key).';

  @override
  String get certificateIssuer => 'Issued by';

  @override
  String get certificatePassword => 'Certificate password';

  @override
  String certificatePasswordTitle(String name) {
    return 'Password for $name';
  }

  @override
  String get certificateSelfSigned => 'Self-signed';

  @override
  String get certificateSubject => 'Issued to';

  @override
  String get certificateValidity => 'Valid';

  @override
  String get certificates => 'Certificates';

  @override
  String certificatesConfigured(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count certificates configured',
      one: '1 certificate configured',
    );
    return '$_temp0';
  }

  @override
  String get certificatesSaved => 'Certificates saved';

  @override
  String get certificatesSubtitle => 'Client certificate (mTLS), own CA, self-signed certificates';

  @override
  String get cfAddCondition => 'Add condition';

  @override
  String get cfByValue => 'Value';

  @override
  String cfConditionContains(String name, String text) {
    return '$name contains \"$text\"';
  }

  @override
  String cfConditionExists(String name) {
    return '$name is set';
  }

  @override
  String get cfContains => 'Contains';

  @override
  String get cfFilterEmpty => 'Filter by the values of custom fields, e.g. an amount range or a due date.';

  @override
  String get cfFrom => 'From';

  @override
  String get cfHasField => 'Has field';

  @override
  String cfHasFieldHint(String name) {
    return 'Shows documents that have the field \"$name\", whatever its value.';
  }

  @override
  String get cfTo => 'To';

  @override
  String get cfTypeBoolean => 'Yes/no';

  @override
  String get cfTypeDate => 'Date';

  @override
  String get cfTypeDocumentLink => 'Document link';

  @override
  String get cfTypeInteger => 'Whole number';

  @override
  String get cfTypeLongText => 'Long text';

  @override
  String get cfTypeMonetary => 'Amount of money';

  @override
  String get cfTypeNumber => 'Number';

  @override
  String get cfTypeSelect => 'Selection';

  @override
  String get cfTypeText => 'Text';

  @override
  String get cfTypeUrl => 'Link';

  @override
  String get changeDelete => 'Delete';

  @override
  String get changeLayout => 'Change layout';

  @override
  String get changePin => 'Change PIN';

  @override
  String get changelog => 'What\'s new';

  @override
  String get changelogInstalled => 'Installed';

  @override
  String get changelogSubtitle => 'Changes in every version';

  @override
  String get changelogUnreleased => 'Upcoming';

  @override
  String get channelNewDocuments => 'New documents';

  @override
  String get channelSync => 'Synchronization';

  @override
  String get channelUpdates => 'App updates';

  @override
  String get channelUploads => 'Uploads';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkInterval => 'Check interval';

  @override
  String get checkingForUpdates => 'Checking for updates…';

  @override
  String get checksum => 'Checksum (MD5)';

  @override
  String get chooseFiles => 'Files';

  @override
  String get chooseRecipient => 'Choose recipient';

  @override
  String get chooseSender => 'Choose sender';

  @override
  String get clear => 'Clear';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get clearCacheMessage => 'Removes cached files and thumbnails. Documents marked for offline use are kept.';

  @override
  String get clearDateFilter => 'Remove date filter';

  @override
  String get clearFinished => 'Clear finished';

  @override
  String get clearHistory => 'Clear';

  @override
  String get clearLog => 'Clear log';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get clientCertificate => 'Client certificate (mTLS)';

  @override
  String get clientCertificateFromFile => 'Import file';

  @override
  String get clientCertificateFromFileSubtitle => '.p12 / .pfx or PEM – stored encrypted in the app';

  @override
  String get clientCertificateFromSystem => 'From Android certificate store';

  @override
  String get clientCertificateFromSystemSubtitle =>
      'Use a certificate installed on the device. The key stays in Android and is only used, never exported.';

  @override
  String get clientCertificateHint =>
      'Presented when the server or its reverse proxy requires mutual TLS – for the API, uploads, downloads, background sync and single sign-on. Stored encrypted on this device only.';

  @override
  String get clientCertificateNone => 'None – tap to import a .p12/.pfx or PEM file';

  @override
  String clientCertificateSystem(String alias) {
    return 'Android certificate store: $alias';
  }

  @override
  String get color => 'Color';

  @override
  String get configured => 'Configured';

  @override
  String get confirmBiometric => 'Confirm to enable biometric unlock';

  @override
  String get conflictResolved => 'Conflict resolved';

  @override
  String get conflicts => 'Conflicts';

  @override
  String get conflictsExplanation =>
      'These documents were changed on the server after you edited them offline. Nothing was overwritten – choose which version to keep.';

  @override
  String conflictsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflicts need your decision',
      one: '1 conflict needs your decision',
    );
    return '$_temp0';
  }

  @override
  String get connect => 'Connect';

  @override
  String connectionDetails(String version, int api, String user) {
    return 'Paperless-ngx $version · API v$api · signed in as $user';
  }

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get connectionOk => 'Connection successful';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get copy => 'Copy';

  @override
  String get copyContent => 'Copy content';

  @override
  String get copyReport => 'Copy report';

  @override
  String get correspondent => 'Correspondent';

  @override
  String get correspondents => 'Correspondents';

  @override
  String get country => 'Country';

  @override
  String get countryNotSpecified => 'Not specified';

  @override
  String createLabel(String name) {
    return 'Create “$name”';
  }

  @override
  String createLabelTitle(String kind) {
    return 'New $kind';
  }

  @override
  String get createNew => 'Create new';

  @override
  String get createShareLink => 'Create share link';

  @override
  String get created => 'Created';

  @override
  String get currency => 'Currency';

  @override
  String get currencyHint => 'Three-letter code such as EUR or USD; empty = server default';

  @override
  String get customFields => 'Custom fields';

  @override
  String get customFieldsShort => 'Fields';

  @override
  String get customRange => 'Custom range…';

  @override
  String get dashboard => 'Home screen';

  @override
  String get dashboardSectionsHint => 'Choose and reorder the sections of the home screen.';

  @override
  String get dataAndSync => 'Data & sync';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days ago', one: '1 day ago');
    return '$_temp0';
  }

  @override
  String get defaultInboxOnly => 'Show only inbox by default';

  @override
  String get defaultInboxOnlySubtitle => 'The documents tab opens with the inbox filter';

  @override
  String get defaultSort => 'Default sorting';

  @override
  String get defaultTemplates => 'Default templates';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAnyway => 'Delete anyway';

  @override
  String deleteConflictMessage(String time) {
    return 'This document was modified on the server ($time) after you deleted it offline.';
  }

  @override
  String get deleteContactTitle => 'Delete contact?';

  @override
  String deleteDocumentsMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The documents are moved to the trash on the server.',
      one: 'The document is moved to the trash on the server.',
    );
    return '$_temp0';
  }

  @override
  String deleteDocumentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count documents?',
      one: 'Delete document?',
    );
    return '$_temp0';
  }

  @override
  String get deleteLabelMessage => 'It is removed from all documents. Documents themselves are not deleted.';

  @override
  String deleteLabelTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteLetterFiledMessage =>
      'Only the letter in the app is deleted. The document filed in Paperless-ngx is kept.';

  @override
  String get deleteLetterMessage => 'The draft is deleted permanently.';

  @override
  String get deleteLetterTitle => 'Delete letter?';

  @override
  String get deleteNote => 'Delete note?';

  @override
  String get deleteNoteMessage => 'This cannot be undone.';

  @override
  String get deleteOriginal => 'Delete original afterwards';

  @override
  String get deleteOriginals => 'Delete originals';

  @override
  String get deleteOriginalsHint => 'After the new document was created successfully';

  @override
  String get deletePages => 'Delete pages';

  @override
  String deletePagesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count selected pages are removed from the document.',
      one: 'The selected page is removed from the document.',
    );
    return '$_temp0';
  }

  @override
  String get deletePagesHint => 'Tap the pages to delete';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String deletePermanentlyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents are deleted permanently. This cannot be undone.',
      one: 'The document is deleted permanently. This cannot be undone.',
    );
    return '$_temp0';
  }

  @override
  String deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents deleted',
      one: 'Document deleted',
    );
    return '$_temp0';
  }

  @override
  String deletedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents will be deleted when online',
      one: 'Will be deleted when online',
    );
    return '$_temp0';
  }

  @override
  String deletedPermanently(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents deleted permanently',
      one: 'Deleted permanently',
    );
    return '$_temp0';
  }

  @override
  String get detailsAssignment => 'Assignment';

  @override
  String get detailsDates => 'Dates';

  @override
  String get detailsFile => 'File';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get diagnosticsExplanation =>
      'Technical information for troubleshooting. The log only exists in memory, is redacted (no tokens or passwords) and is never sent automatically.';

  @override
  String get disable => 'Disable';

  @override
  String get disableAppLock => 'Disable app lock?';

  @override
  String get disableAppLockMessage => 'Anyone with access to this device can then open your documents.';

  @override
  String get discard => 'Discard';

  @override
  String get discardChange => 'Discard this change?';

  @override
  String get discardChangeMessage => 'The server version is restored on this device.';

  @override
  String get discardChanges => 'Discard changes?';

  @override
  String get discardChangesMessage => 'Your edits will be lost.';

  @override
  String documentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
      zero: 'No documents',
    );
    return '$_temp0';
  }

  @override
  String get documentId => 'Document ID';

  @override
  String get documentList => 'Document list';

  @override
  String get documentNotFound => 'Document not found';

  @override
  String get documentNotFoundMessage => 'It may have been deleted or you lack permission to view it.';

  @override
  String get documentType => 'Document type';

  @override
  String get documentTypes => 'Document types';

  @override
  String get documents => 'Documents';

  @override
  String get downloadApk => 'Download APK';

  @override
  String downloadProgress(int percent) {
    return 'Downloading… $percent %';
  }

  @override
  String get downloading => 'Downloading';

  @override
  String get duplicateLetter => 'Duplicate letter';

  @override
  String get duplicateTemplate => 'Duplicate template';

  @override
  String get dynamicColor => 'Dynamic color';

  @override
  String get dynamicColorSubtitle => 'Use colors from your wallpaper';

  @override
  String get dynamicColorUnsupported => 'Requires Android 12 or newer';

  @override
  String get edit => 'Edit';

  @override
  String get editContact => 'Edit contact';

  @override
  String get editDocument => 'Edit document';

  @override
  String get editLabelTitle => 'Edit';

  @override
  String get editLetter => 'Edit letter';

  @override
  String get editOfflineHint =>
      'You are offline. Changes are saved locally and synced automatically; conflicts with newer server data are detected.';

  @override
  String get editPages => 'Edit pages';

  @override
  String get editServer => 'Edit server';

  @override
  String get editTags => 'Edit tags';

  @override
  String get editTemplate => 'Edit template';

  @override
  String get emptyTrash => 'Empty trash';

  @override
  String get enterAsn => 'Enter ASN';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get errorCaCertificate => 'The CA certificate could not be read (PEM or DER expected).';

  @override
  String get errorCancelled => 'Cancelled.';

  @override
  String get errorCertificate =>
      'The server certificate is not trusted. Import your CA certificate or trust the server certificate under Certificates.';

  @override
  String get errorClientCertificate =>
      'The server requires a client certificate or rejected the configured one. Import a valid client certificate under Certificates.';

  @override
  String errorClientCertificateDetails(String details) {
    return 'The server requires a client certificate or rejected the configured one. Import a valid client certificate under Certificates. ($details)';
  }

  @override
  String get errorForbidden => 'You do not have permission for this action.';

  @override
  String get errorLocal => 'A local storage error occurred.';

  @override
  String get errorNetwork => 'The server could not be reached. Check your connection.';

  @override
  String get errorNotFound => 'Not found on the server.';

  @override
  String get errorNotPaperless => 'No Paperless-ngx API found at this address.';

  @override
  String errorServer(String code) {
    return 'Server error (HTTP $code).';
  }

  @override
  String get errorTimeout => 'The server took too long to respond.';

  @override
  String get errorUnauthorized => 'The API token is invalid or has expired.';

  @override
  String get errorUnknown => 'An unexpected error occurred.';

  @override
  String errorUnsupportedServer(String details) {
    return 'Unsupported server: $details';
  }

  @override
  String get errorUnsupportedServerGeneric => 'This server version is not supported.';

  @override
  String errorValidation(String details) {
    return 'The server rejected the input: $details';
  }

  @override
  String get errorValidationGeneric => 'The server rejected the input.';

  @override
  String get errorWrongCredentials => 'Wrong username or password.';

  @override
  String get exitFullscreen => 'Exit full screen';

  @override
  String get failedChanges => 'Failed';

  @override
  String get favoriteAdded => 'Added to favorites';

  @override
  String get favoriteRemoved => 'Removed from favorites';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get fileLetter => 'File in Paperless';

  @override
  String fileLetterMessage(String name) {
    return 'The finished letter will be uploaded to $name.';
  }

  @override
  String get fileLetterTitle => 'File letter?';

  @override
  String get fileNotOffline => 'The file is not available offline.';

  @override
  String get filePickerLocked => 'ngxMobile is locked. Open the app and unlock it to pick documents.';

  @override
  String get filterDate => 'Date';

  @override
  String get flashlight => 'Flashlight';

  @override
  String get floatingNavBar => 'Floating navigation bar';

  @override
  String get floatingNavBarSubtitle => 'Rounded bar that floats above the content';

  @override
  String get formatBold => 'Bold';

  @override
  String get formatBullet => 'Bullet list';

  @override
  String get formatItalic => 'Italic';

  @override
  String get formatUnderline => 'Underline';

  @override
  String get fromAddressBook => 'From address book';

  @override
  String get fullSync => 'Full resync';

  @override
  String get fullscreen => 'Full screen';

  @override
  String get gallery => 'Gallery';

  @override
  String get general => 'General';

  @override
  String get generalSubtitle => 'Language, start page, sorting, dashboard';

  @override
  String get go => 'Go';

  @override
  String get goToPage => 'Go to page';

  @override
  String get hide => 'Hide';

  @override
  String get hideInAppSwitcher => 'Hide content in app switcher';

  @override
  String get hideInAppSwitcherSubtitle => 'Shows a cover instead of your documents in recent apps';

  @override
  String get historyCreated => 'Created';

  @override
  String get historyDeleted => 'Deleted';

  @override
  String get historyUnavailable => 'History unavailable';

  @override
  String get historyUnavailableMessage => 'The audit log is disabled on the server or you lack permission to view it.';

  @override
  String get historyUpdated => 'Changed';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours', one: '1 hour');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours ago', one: '1 hour ago');
    return '$_temp0';
  }

  @override
  String get httpWarning =>
      'Unencrypted connection: token and documents are transmitted in plain text. Only use HTTP in trusted local networks or via VPN.';

  @override
  String get httpWarningShort => 'Unencrypted connection (HTTP)';

  @override
  String get inbox => 'Inbox';

  @override
  String get inboxAllDone => 'All done – nothing new in your inbox';

  @override
  String get inboxEmpty => 'Your inbox is empty.';

  @override
  String get inboxTag => 'Inbox tag';

  @override
  String get inboxTagHint => 'New documents receive this tag automatically.';

  @override
  String inboxWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents are waiting for you',
      one: '1 document is waiting for you',
    );
    return '$_temp0';
  }

  @override
  String get includePrereleases => 'Include pre-releases';

  @override
  String get info => 'Information';

  @override
  String get integration => 'Integration';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get invalidUrl => 'Enter a valid http(s) address';

  @override
  String get iosUpdateHint => 'On iOS, updates are installed via the App Store or TestFlight.';

  @override
  String get justNow => 'just now';

  @override
  String get keepMine => 'Keep my version';

  @override
  String get keepServer => 'Keep server version';

  @override
  String get keyChainInstall => 'Install certificate';

  @override
  String get keyChainInstallFailed =>
      'The certificate was not installed in Android. Alternatively import the file directly into the app.';

  @override
  String get keyChainNothingChosenMessage =>
      'Android did not return a certificate. Usually no client certificate is installed in the Android certificate store yet, or it was installed as \"Wi-Fi certificate\" (only \"VPN & app user certificate\" is available to apps).\n\nYou can install a .p12/.pfx file into the Android store now – Android asks for its password and a name. If Android rejects the file, export it with legacy encryption (openssl pkcs12 -export -legacy …) or import it directly into the app instead.';

  @override
  String get keyChainNothingChosenTitle => 'No certificate selected';

  @override
  String get labelDeleted => 'Deleted';

  @override
  String get language => 'Language';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get last3Months => 'Last 3 months';

  @override
  String lastErrorDetail(String error) {
    return 'Error: $error';
  }

  @override
  String lastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String get lastYear => 'Last 12 months';

  @override
  String get layoutComfortable => 'Comfortable (with thumbnails)';

  @override
  String get layoutCompact => 'Compact';

  @override
  String get layoutGrid => 'Grid';

  @override
  String get legalese =>
      '© 2026 ngxMobile contributors · Apache License 2.0\nPaperless-ngx is an independent project; ngxMobile is not affiliated with it.';

  @override
  String get letterAlreadyFiled => 'This letter is already filed';

  @override
  String get letterClosing => 'Closing';

  @override
  String get letterContent => 'Content';

  @override
  String get letterDate => 'Date';

  @override
  String get letterDefaults => 'Defaults for new letters';

  @override
  String get letterDefaultsHint =>
      'Format, font and style apply to new letters; each letter can be changed individually.';

  @override
  String get letterDrafts => 'Drafts';

  @override
  String get letterEnclosures => 'Enclosures';

  @override
  String get letterEnclosuresHint => 'One enclosure per line';

  @override
  String get letterFiled => 'Letter filed';

  @override
  String letterFiling(String name) {
    return 'Filing on $name';
  }

  @override
  String get letterFont => 'Font';

  @override
  String get letterFontSans => 'Sans serif';

  @override
  String get letterFontSerif => 'Serif';

  @override
  String get letterFontSize => 'Font size';

  @override
  String get letterFooter => 'Footer';

  @override
  String get letterFooterHint => 'For example bank details, up to three lines';

  @override
  String get letterFormat => 'Format';

  @override
  String get letterFormatAustria => 'Austria';

  @override
  String get letterFormatDinA => 'DIN 5008 Form A';

  @override
  String get letterFormatDinB => 'DIN 5008 Form B';

  @override
  String get letterFormatFrance => 'France';

  @override
  String get letterFormatSwitzerland => 'Switzerland';

  @override
  String get letterFormatUk => 'United Kingdom';

  @override
  String get letterFormatUs => 'US Letter';

  @override
  String get letterIncomplete => 'Sender, recipient, subject and text are required';

  @override
  String get letterLayout => 'Letter layout';

  @override
  String get letterMoreOptions => 'More options';

  @override
  String get letterMoreOptionsSubtitle => 'Date, references, salutation, closing, enclosures and footer';

  @override
  String get letterOurReference => 'Our reference';

  @override
  String get letterPaperless => 'Paperless';

  @override
  String get letterPaperlessHint =>
      'The letter is uploaded as PDF with subject as title, the letter date, this correspondent and the document type and tags from Settings → Letters.';

  @override
  String get letterPlace => 'Place (optional)';

  @override
  String get letterQueuedOffline => 'Letter queued for filing';

  @override
  String get letterRecipient => 'Recipient';

  @override
  String get letterRecipientEmpty => 'Choose a recipient';

  @override
  String get letterSalutationLine => 'Salutation';

  @override
  String get letterSaved => 'Letter saved';

  @override
  String get letterSender => 'Sender';

  @override
  String get letterSenderEmpty => 'Choose a sender';

  @override
  String get letterSignatureName => 'Name under signature';

  @override
  String get letterStyleClassic => 'Classic';

  @override
  String get letterStyleModern => 'Modern';

  @override
  String get letterSubject => 'Subject';

  @override
  String get letterTemplate => 'Template';

  @override
  String get letterTemplates => 'Templates';

  @override
  String get letterTemplatesSubtitle => 'Built-in and custom letter templates';

  @override
  String get letterText => 'Text';

  @override
  String get letterTextHint => 'Use an empty line for a new paragraph. Start a line with \"- \" for a list.';

  @override
  String get letterYourMessage => 'Our reference';

  @override
  String get letterYourReference => 'Your reference';

  @override
  String get letters => 'Letters';

  @override
  String get lettersEmpty => 'No letters yet';

  @override
  String get lettersEmptyHint => 'Create a letter, or start from a template.';

  @override
  String get lettersFiled => 'Filed letters';

  @override
  String get lettersSettingsSubtitle => 'Format, font, filing, templates, address book';

  @override
  String get lettersToInbox => 'Add new letters to the inbox';

  @override
  String get lettersToInboxSubtitle =>
      'Paperless adds inbox tags to new documents. Off: they are removed again from filed letters, since you wrote them yourself.';

  @override
  String get licenses => 'Open-source licenses';

  @override
  String get linkDocument => 'Link document';

  @override
  String linkedDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linked documents',
      one: '1 linked document',
    );
    return '$_temp0';
  }

  @override
  String get listLayout => 'Layout';

  @override
  String get loading => 'Loading…';

  @override
  String get loadingDocument => 'Loading document…';

  @override
  String get lockImmediately => 'Immediately when leaving the app';

  @override
  String get lockTimeout => 'Lock after';

  @override
  String logEntries(int count) {
    return 'Log ($count entries)';
  }

  @override
  String loggedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get makeAvailableOffline => 'Make available offline';

  @override
  String get makingOffline => 'Downloading for offline use';

  @override
  String get manageServers => 'Manage servers';

  @override
  String get manageStorage => 'Manage storage';

  @override
  String get merge => 'Merge';

  @override
  String get mergeChanges => 'Apply only non-conflicting changes';

  @override
  String get mergeDocuments => 'Merge documents';

  @override
  String get mergeHint => 'Drag to change the order. The selected document provides title, tags and other metadata.';

  @override
  String get mergeQueued => 'The merged document is being processed and appears shortly';

  @override
  String get metadataOptional => 'Metadata (optional)';

  @override
  String get metadataSource => 'Metadata';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes', one: '1 minute');
    return '$_temp0';
  }

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes ago', one: '1 minute ago');
    return '$_temp0';
  }

  @override
  String get modified => 'Modified';

  @override
  String get more => 'More';

  @override
  String get moreActions => 'More actions';

  @override
  String get motion => 'Motion';

  @override
  String get name => 'Name';

  @override
  String get navDocuments => 'Documents';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navHome => 'Home';

  @override
  String get navMore => 'More';

  @override
  String get navSearch => 'Search';

  @override
  String get navigation => 'Navigation';

  @override
  String get never => 'Never';

  @override
  String get newContact => 'New contact';

  @override
  String get newDocumentNotificationsOff => 'New document notifications off';

  @override
  String get newDocumentNotificationsOn => 'New document notifications on';

  @override
  String get newLetter => 'New letter';

  @override
  String get newPin => 'New PIN (4–8 digits)';

  @override
  String get newSenderAddress => 'New sender address';

  @override
  String get newTemplate => 'New template';

  @override
  String get no => 'No';

  @override
  String get noContent => 'No text content';

  @override
  String get noContentMessage => 'Paperless-ngx did not recognise any text in this document.';

  @override
  String get noCustomFieldsOnServer =>
      'No custom fields are set up on the server. They are created in the Paperless-ngx web interface.';

  @override
  String get noDocuments => 'No documents';

  @override
  String get noDocumentsForFilter => 'No documents match the current filters.';

  @override
  String get noDocumentsMessage => 'Upload or scan your first document.';

  @override
  String get noFavorites => 'No favorites yet';

  @override
  String get noFavoritesMessage =>
      'Tap the star on a document to add it. Favorites are stored on this device and can be kept offline automatically.';

  @override
  String get noFavoritesShort => 'Star documents to find them here.';

  @override
  String get noFilesSelected => 'Scan a document or choose files, photos or images.';

  @override
  String get noHistory => 'No history entries';

  @override
  String get noInboxTags => 'No inbox tag is configured on the server.';

  @override
  String get noLabelsFound => 'Nothing found';

  @override
  String get noNotes => 'No notes';

  @override
  String get noNotesMessage => 'Notes are stored on the server and visible to everyone with access.';

  @override
  String get noOfflineDocuments => 'No files stored yet.';

  @override
  String get noPendingChanges => 'No pending changes – everything is on the server.';

  @override
  String get noRecentDocuments => 'Documents you open appear here.';

  @override
  String get noResults => 'No results';

  @override
  String get noResultsMessage => 'Try other terms, another search mode or fewer filters.';

  @override
  String get noServer => 'No server';

  @override
  String get noTags => 'No tags';

  @override
  String get noTemplate => 'No template';

  @override
  String nonConflictingFields(String fields) {
    return 'Also changed without conflict: $fields';
  }

  @override
  String get none => 'None';

  @override
  String get noneSelected => 'None';

  @override
  String get notAssigned => 'Not assigned';

  @override
  String get notesOffline => 'Notes can only be added online';

  @override
  String get notificationLimitations =>
      'ngxMobile has no push service and sends no data to third parties. New documents are detected by periodic background checks scheduled by the operating system, so notifications can be delayed – sometimes by hours on iOS or with aggressive battery optimisation. Exclude ngxMobile from battery optimisation for more reliable checks.';

  @override
  String get notificationNewDocument => 'New document';

  @override
  String get notificationNewDocumentGeneric => 'A new document is available in Paperless-ngx';

  @override
  String notificationNewDocuments(String count) {
    return '$count new documents';
  }

  @override
  String get notificationPermissionDenied =>
      'Notification permission was denied. You can allow it in the system settings.';

  @override
  String get notificationPreview => 'Show document titles';

  @override
  String get notificationPreviewSample => 'Sample document';

  @override
  String get notificationPreviewSubtitle => 'Off: notifications only say that a new document arrived';

  @override
  String get notificationSound => 'Sound';

  @override
  String get notificationSyncFailed => 'Synchronization failed';

  @override
  String notificationSyncFailedBody(String reason) {
    return 'Some changes could not be synchronized ($reason). Open ngxMobile for details.';
  }

  @override
  String notificationUpdateAvailable(String version) {
    return 'ngxMobile $version is available';
  }

  @override
  String get notificationUploadDone => 'Upload complete';

  @override
  String get notificationUploadFailed => 'Upload failed';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsBlocked => 'Notifications are blocked';

  @override
  String get notificationsBlockedSubtitle => 'Allow notifications so ngxMobile can inform you.';

  @override
  String get notifyNewDocuments => 'New documents';

  @override
  String get notifyNewDocumentsSubtitle =>
      'Checks the server periodically and notifies you about documents added since';

  @override
  String get notifySyncErrors => 'Synchronization errors';

  @override
  String get notifyUploads => 'Upload finished or failed';

  @override
  String offlineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents available offline',
      one: 'Available offline',
    );
    return '$_temp0';
  }

  @override
  String get offlineAllDocuments => 'Keep all documents offline';

  @override
  String get offlineAllDocumentsConfirm => 'Download';

  @override
  String offlineAllDocumentsConfirmMessage(int count) {
    return 'The files of all $count documents are downloaded and kept on this device. This may need a lot of storage and data volume. With \"Wi-Fi only\" the download only runs on Wi-Fi; an interrupted download continues with the next sync.';
  }

  @override
  String get offlineAllDocumentsConfirmTitle => 'Download all documents?';

  @override
  String get offlineAllDocumentsSubtitle =>
      'Downloads the files of all documents during sync and keeps them up to date – no cache limit.';

  @override
  String get offlineAvailable => 'Available offline';

  @override
  String get offlineBanner => 'Offline – showing locally stored data. Changes are synced later.';

  @override
  String get offlineContent => 'Include OCR text';

  @override
  String get offlineContentSubtitle => 'Enables offline content search; needs more storage';

  @override
  String offlineCoverage(int offline, int total) {
    return '$offline of $total documents on this device';
  }

  @override
  String get offlineData => 'Offline data';

  @override
  String get offlineDocuments => 'Files on this device';

  @override
  String get offlineMirror => 'Keep all document metadata offline';

  @override
  String get offlineMirrorSubtitle => 'Browse, filter and search your whole archive without a connection';

  @override
  String offlineRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offline copies are now regular cache',
      one: 'Offline copy is now regular cache',
    );
    return '$_temp0';
  }

  @override
  String get offlineSettings => 'Offline settings';

  @override
  String get offlineStorage => 'Offline storage';

  @override
  String get ok => 'OK';

  @override
  String onDocuments(int count, int total) {
    return 'On $count of $total';
  }

  @override
  String get onboarding1Text =>
      'ngxMobile is the app for your own Paperless-ngx server: browse, search and edit your archive wherever you are.';

  @override
  String get onboarding1Title => 'Your documents, always at hand';

  @override
  String get onboarding2Text =>
      'Scan letters with the camera, read receipts or share files from other apps – Paperless-ngx takes care of the text recognition.';

  @override
  String get onboarding2Title => 'Scan and upload';

  @override
  String get onboarding3Text =>
      'Your archive is mirrored on the device. Changes made without a connection are synced as soon as you are back online.';

  @override
  String get onboarding3Title => 'Works offline';

  @override
  String get onboarding4Text =>
      'No cloud, no tracking: your documents only go to your own server. The app lock, client certificates and a securely stored access token protect your data.';

  @override
  String get onboarding4Title => 'Private and secure';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get open => 'Open';

  @override
  String get openDocument => 'Open document';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get openWithOtherApp => 'Open with another app';

  @override
  String get optional => 'Optional';

  @override
  String get organize => 'Organize';

  @override
  String get originalFile => 'Original file';

  @override
  String get ownAddress => 'Own address';

  @override
  String get ownAddressHint => 'Can be used as sender';

  @override
  String get ownTemplates => 'My templates';

  @override
  String get owner => 'Owner';

  @override
  String pageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pages', one: '1 page');
    return '$_temp0';
  }

  @override
  String pageNumber(int page) {
    return 'Page $page';
  }

  @override
  String pageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get pageOperationRunning => 'Paperless-ngx is editing the PDF…';

  @override
  String get pageOperationsOnline => 'Editing pages needs a connection to the server';

  @override
  String get pageOverview => 'Page overview';

  @override
  String pageRange(int count) {
    return '1 – $count';
  }

  @override
  String get pages => 'Pages';

  @override
  String pagesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages selected',
      one: '1 page selected',
    );
    return '$_temp0';
  }

  @override
  String get pagesUpdated => 'Document updated';

  @override
  String get paperlessDisclaimer =>
      'ngxMobile is an independent open-source project and not affiliated with the Paperless-ngx project. “Paperless-ngx” is used only to describe compatibility.';

  @override
  String get password => 'Password';

  @override
  String get passwordNotStoredHint => 'Your password is only used once to obtain an API token and is never stored.';

  @override
  String get pathTemplate => 'Path template';

  @override
  String get pendingChanges => 'Pending changes';

  @override
  String get pendingConflict => 'Conflict: this document was also changed on the server. Tap to resolve.';

  @override
  String get pendingFailed => 'A change could not be saved. Tap for details.';

  @override
  String get pendingSync => 'Local changes are waiting to be synced.';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String pinCooldown(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String pinDigitsEntered(int count) {
    return '$count digits entered';
  }

  @override
  String get pinLength => 'The PIN must have 4 to 8 digits.';

  @override
  String get pinMismatch => 'The PINs do not match.';

  @override
  String get pinTooSimple => 'This PIN is too easy to guess.';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String get pinnedOffline => 'Offline';

  @override
  String get prerelease => 'Pre-release';

  @override
  String get preview => 'Preview';

  @override
  String get previewUnavailable => 'No preview available';

  @override
  String get previewUnavailableMessage => 'This file type cannot be displayed in the app.';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyText =>
      'ngxMobile communicates only with the Paperless-ngx servers you configure and – if the update check is enabled – with api.github.com to look up new versions.\n\nNo analytics, no telemetry, no advertising, no crash reporting to third parties. Document contents never leave your device except to your own server, or when you explicitly share them.\n\nData stored on the device: server profiles (the API token in the Android Keystore / iOS Keychain), document metadata and optionally OCR text, downloaded files, thumbnails, favorites, search history and pending changes. Removing a server profile deletes all of its local data; uninstalling the app removes everything.\n\nThe document scanner uses the system scanner (Google ML Kit on Android, VisionKit on iOS), which processes images on the device.';

  @override
  String get profileNameOptional => 'Profile name (optional)';

  @override
  String get receiptAutoUpload => 'Upload automatically';

  @override
  String get receiptAutoUploadSubtitle =>
      'On: receipts are filed right away with the tags above. Off: the upload form opens so you can check them first.';

  @override
  String get receiptDownloadFailed => 'Receipt could not be downloaded';

  @override
  String receiptDownloading(String host) {
    return 'Downloading receipt from $host…';
  }

  @override
  String receiptFiling(String name) {
    return 'Receipt filing on $name';
  }

  @override
  String get receiptNoDocumentFound => 'No PDF or image was found on this page.';

  @override
  String receiptNoLinkMessage(String value) {
    return 'This code could not be identified as a receipt link: $value';
  }

  @override
  String get receiptNoLinkTitle => 'No receipt link';

  @override
  String get receiptQueued => 'Receipt is being filed';

  @override
  String get receiptTseMessage =>
      'This QR code is the TSE signature of a paper receipt (fiscal security code), not a link to a digital receipt. Scan or photograph the receipt itself instead.';

  @override
  String get receiptTseTitle => 'TSE signature';

  @override
  String get receiptsAndAsn => 'Receipts & ASN';

  @override
  String get receiptsAndAsnSubtitle => 'Tags and document type for receipts, ASN sticker prefix';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get recentlyAdded => 'Recently added';

  @override
  String get recentlyOpened => 'Recently opened';

  @override
  String get recommendApp => 'Recommend ngxMobile';

  @override
  String get recommendAppSubtitle => 'Share the app with friends and colleagues';

  @override
  String get recommendSubject => 'ngxMobile – the app for Paperless-ngx';

  @override
  String recommendText(String url) {
    return 'I manage my documents with ngxMobile, the app for Paperless-ngx: $url';
  }

  @override
  String get reduceMotion => 'Reduce animations';

  @override
  String get reduceMotionSubtitle => 'Disables page transitions and decorative animations';

  @override
  String releasedOn(String date) {
    return 'Released on $date';
  }

  @override
  String get remove => 'Remove';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String removeField(String name) {
    return 'Remove $name';
  }

  @override
  String get removeOffline => 'Remove offline copy';

  @override
  String get removeServerMessage =>
      'The token and all data stored on this device for this server (offline files, favorites, pending changes) are deleted. Nothing is deleted on the server.';

  @override
  String removeServerTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get repeatPin => 'Repeat PIN';

  @override
  String get reportBug => 'Report a bug';

  @override
  String get reportBugSubtitle => 'Opens GitHub Issues with technical details (no server address or user name)';

  @override
  String get reportVulnerability => 'Report a security vulnerability';

  @override
  String get reportVulnerabilitySubtitle => 'Please report privately – see the security policy';

  @override
  String get resetFilters => 'Reset';

  @override
  String get resolve => 'Resolve';

  @override
  String get resolveConflict => 'Resolve conflict';

  @override
  String get restore => 'Restore';

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents restored',
      one: 'Document restored',
    );
    return '$_temp0';
  }

  @override
  String get retry => 'Retry';

  @override
  String get rotate => 'Rotate';

  @override
  String get rotate180 => 'Rotate 180°';

  @override
  String get rotateHint => 'Rotates all pages';

  @override
  String get rotateLeft => 'Rotate left';

  @override
  String get rotateRight => 'Rotate right';

  @override
  String rotationDegrees(int degrees) {
    return 'Rotate by $degrees°';
  }

  @override
  String get salutation => 'Salutation';

  @override
  String get salutationMr => 'Mr';

  @override
  String get salutationMs => 'Ms';

  @override
  String get salutationMx => 'Mx';

  @override
  String get salutationNone => 'None';

  @override
  String get save => 'Save';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get saveOriginal => 'Save original file';

  @override
  String get saveSearch => 'Save search';

  @override
  String get saveToAddressBook => 'Save to address book';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get saved => 'Saved';

  @override
  String get savedOffline => 'Saved locally – will be synced';

  @override
  String get savedSearches => 'Saved searches';

  @override
  String get savedToDevice => 'File saved';

  @override
  String get scan => 'Scan';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get scanAsn => 'Scan ASN sticker';

  @override
  String get scanAsnHint => 'Place the ASN sticker in the frame';

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get scanReceiptHint => 'Place the receipt QR code in the frame';

  @override
  String get scannerUnavailable => 'The document scanner is not available on this device. Use the camera instead.';

  @override
  String get searchContacts => 'Search contacts';

  @override
  String get searchDocuments => 'Search documents';

  @override
  String get searchFullTextHint => 'Full-text search';

  @override
  String searchLabels(String kind) {
    return 'Search $kind';
  }

  @override
  String get searchMode => 'Search mode';

  @override
  String get searchModeFullText => 'Full text (ranked)';

  @override
  String get searchModeTitle => 'Title only';

  @override
  String get searchModeTitleContent => 'Title & content';

  @override
  String get searchSaved => 'Search saved';

  @override
  String get searchTips => 'Search tips';

  @override
  String get searchTipsBody =>
      'Full-text search supports Paperless query syntax, e.g. “invoice correspondent:utility”, “tag:tax created:[2025 to 2026]”, quoted phrases and wildcards like “insur*”. Offline, title and stored content are searched instead.';

  @override
  String seconds(int count) {
    return '$count seconds';
  }

  @override
  String get sectionOverview => 'Overview & sync status';

  @override
  String get sectionQuickActions => 'Quick actions';

  @override
  String get security => 'Security';

  @override
  String get securityExplanation =>
      'API tokens are stored in the Android Keystore / iOS Keychain. The PIN is only stored as a salted PBKDF2 hash. Documents and the database are kept in the app’s private storage, protected by the operating system’s file encryption.';

  @override
  String get securityUpdateHint => 'This update fixes security issues. Please install it soon.';

  @override
  String get selectAll => 'Select all';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectedFiles => 'Selected files';

  @override
  String get sendTestNotification => 'Send test notification';

  @override
  String serverInfoDetails(String version, int serverApi, int usedApi, String user) {
    return 'Paperless-ngx $version\nServer API version: $serverApi\nUsed API version: $usedApi\nUser: $user';
  }

  @override
  String get serverRemoved => 'Server removed';

  @override
  String get serverSection => 'Server';

  @override
  String get serverUrl => 'Server address';

  @override
  String get serverVersion => 'Server';

  @override
  String get servers => 'Servers';

  @override
  String get setCorrespondent => 'Set correspondent';

  @override
  String get setDocumentType => 'Set document type';

  @override
  String get setPin => 'Set PIN';

  @override
  String get setStoragePath => 'Set storage path';

  @override
  String get settings => 'Settings';

  @override
  String get share => 'Share';

  @override
  String get shareLinkCopied => 'Share link copied to clipboard';

  @override
  String get shareLinkExpiry => 'Link expires after';

  @override
  String get show => 'Show';

  @override
  String get showAll => 'Show all';

  @override
  String get showInFilePicker => 'Show in file picker';

  @override
  String get showInFilePickerLockHint =>
      'With the app lock enabled, documents are available for a few minutes after unlocking.';

  @override
  String get showInFilePickerSubtitle =>
      'Other apps can pick your documents directly from ngxMobile – for example for an upload or an e-mail attachment – without saving them first.';

  @override
  String get showingOfflineCopy => 'Server not reachable – showing the offline copy.';

  @override
  String get signIn => 'Sign in';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get sort => 'Sort';

  @override
  String get sortAdded => 'Date added';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortCreated => 'Date created';

  @override
  String get sortDescending => 'Descending';

  @override
  String get sortModified => 'Last modified';

  @override
  String get sortRelevance => 'Relevance';

  @override
  String get sortTitle => 'Title';

  @override
  String get sourceCode => 'Source code';

  @override
  String get split => 'Split';

  @override
  String splitAfterPage(int page) {
    return 'Split after page $page';
  }

  @override
  String get splitHint => 'Tap the scissors after a page to split there';

  @override
  String splitParts(int count) {
    return 'Creates $count documents';
  }

  @override
  String splitQueued(int count) {
    return '$count new documents are being processed and appear shortly';
  }

  @override
  String get ssoAvailable => 'Single sign-on available';

  @override
  String get ssoChecking => 'Checking login options…';

  @override
  String ssoFailed(String reason) {
    return 'Sign-in could not be completed ($reason). Please try again.';
  }

  @override
  String get ssoHint =>
      'You sign in on your server’s own login page. ngxMobile never sees your SSO password – it only receives your Paperless API token.';

  @override
  String get ssoOnlyHint =>
      'This server only allows single sign-on. ngxMobile never sees your SSO password – it only receives your Paperless API token.';

  @override
  String ssoSignInWith(String provider) {
    return 'Sign in with $provider';
  }

  @override
  String get startPage => 'Start page';

  @override
  String get storageCache => 'Document cache';

  @override
  String get storageDatabase => 'Database';

  @override
  String storageDatabaseCount(int count) {
    return 'Database ($count documents)';
  }

  @override
  String storageOffline(int count) {
    return 'Offline documents ($count)';
  }

  @override
  String get storagePath => 'Storage path';

  @override
  String get storagePaths => 'Storage paths';

  @override
  String get storageThumbnails => 'Thumbnails';

  @override
  String get storageUsedTotal => 'used on this device';

  @override
  String get support => 'Support';

  @override
  String get switchServer => 'Switch server';

  @override
  String get switchTo => 'Switch to';

  @override
  String switchedTo(String name) {
    return 'Switched to $name';
  }

  @override
  String get syncAndOffline => 'Sync & offline';

  @override
  String get syncExplanation =>
      'Edits are stored locally first and sent to the server as soon as it is reachable. Before sending, the app compares each field with the current server version: fields changed only by you are applied, tag changes are merged, and if the same field was changed differently on the server you decide which value wins. Newer server data is never overwritten silently.';

  @override
  String get syncFailedShort => 'Last synchronization failed';

  @override
  String get syncInterval => 'Sync interval';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncSettings => 'Sync settings';

  @override
  String syncStepDownload(int current, int total) {
    return 'Downloading documents: $current of $total…';
  }

  @override
  String get syncStepFiles => 'Updating offline files…';

  @override
  String get syncStepLabels => 'Updating tags and correspondents…';

  @override
  String get syncStepMirror => 'Updating offline data…';

  @override
  String get syncStepPush => 'Sending changes…';

  @override
  String get syncedLabel => 'Synced';

  @override
  String get synchronization => 'Synchronization';

  @override
  String get syncing => 'Synchronizing…';

  @override
  String get systemLanguage => 'System language';

  @override
  String get tabContent => 'Content';

  @override
  String get tabDetails => 'Details';

  @override
  String get tabHistory => 'History';

  @override
  String get tabNotes => 'Notes';

  @override
  String get tag => 'Tag';

  @override
  String get tags => 'Tags';

  @override
  String get templateDisclaimer =>
      'Non-binding samples without guarantee of correctness, completeness or legal validity. They do not replace legal advice. Check deadlines and formal requirements in each case, including whether a handwritten signature is required.';

  @override
  String get templateName => 'Template name';

  @override
  String get templatePlaceholderHint => 'Use [square brackets] for values you want to replace.';

  @override
  String get testConnection => 'Test connection';

  @override
  String get theme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get title => 'Title';

  @override
  String get titleFromFile => 'Taken from the file name';

  @override
  String get tools => 'Tools';

  @override
  String get trash => 'Trash';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get trashEmptyMessage =>
      'Deleted documents are kept on the server for a while before they are removed permanently.';

  @override
  String get trashUnsupported => 'This server has no trash (Paperless-ngx 2.10 or newer required).';

  @override
  String get trustCertificate => 'Trust';

  @override
  String trustCertificateMessage(String host) {
    return 'The certificate of $host could not be verified. Only trust it if it is your server\'s certificate (for example a self-signed one) – compare the fingerprint with the certificate on your server.';
  }

  @override
  String get trustCertificateTitle => 'Untrusted certificate';

  @override
  String get trustSystemCertificates => 'Trust system certificate authorities';

  @override
  String get trustSystemCertificatesOff =>
      'Only the own CA and trusted (pinned) certificates are accepted. On the next connection you are asked to trust the server certificate.';

  @override
  String get trustSystemCertificatesOn => 'Certificates from publicly trusted CAs are accepted.';

  @override
  String get trustedCertificates => 'Trusted server certificates';

  @override
  String get trustedCertificatesHint =>
      'Self-signed or otherwise untrusted certificates you accepted. Exactly these certificates (by SHA-256 fingerprint) are accepted – validation is never switched off.';

  @override
  String get trustedCertificatesNone => 'None';

  @override
  String get undo => 'Undo';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock ngxMobile';

  @override
  String get untitled => 'Untitled';

  @override
  String get untitledLetter => 'Untitled letter';

  @override
  String get upToDate => 'Up to date';

  @override
  String upToDateVersion(String version) {
    return 'ngxMobile $version is up to date';
  }

  @override
  String updateAvailableVersion(String version) {
    return 'Version $version is available';
  }

  @override
  String get updateBadge => 'Update';

  @override
  String updateCheckFailed(String error) {
    return 'Update check failed: $error';
  }

  @override
  String get updateNotChecked => 'Updates are checked via GitHub Releases.';

  @override
  String updatedDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents updated',
      one: 'Document updated',
    );
    return '$_temp0';
  }

  @override
  String get upload => 'Upload';

  @override
  String get uploadDone => 'Done';

  @override
  String get uploadFailed => 'Failed';

  @override
  String uploadFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Upload $count files',
      one: 'Upload 1 file',
    );
    return '$_temp0';
  }

  @override
  String get uploadOcrHint =>
      'Paperless-ngx performs OCR and applies its matching rules on the server. Empty fields are filled automatically.';

  @override
  String get uploadProcessing => 'Processing on server (OCR)…';

  @override
  String get uploadQueue => 'Upload queue';

  @override
  String get uploadQueueEmpty => 'No uploads';

  @override
  String get uploadQueueEmptyMessage => 'Uploaded documents and their processing status appear here.';

  @override
  String uploadQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uploads started',
      one: 'Upload started',
    );
    return '$_temp0';
  }

  @override
  String uploadQueuedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files queued – uploaded when online',
      one: 'Queued – uploads when online',
    );
    return '$_temp0';
  }

  @override
  String get uploadQueuedState => 'Waiting';

  @override
  String uploadUploading(int percent) {
    return 'Uploading $percent %';
  }

  @override
  String get uploadWaitingRetry => 'Waiting for connection';

  @override
  String get uploadsShort => 'Uploads';

  @override
  String get useBiometrics => 'Use biometrics';

  @override
  String get username => 'Username';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get viewRelease => 'View release';

  @override
  String get welcomeMessage =>
      'Sign in to your own Paperless-ngx server. Your documents stay on your server and this device.';

  @override
  String get welcomeTitle => 'Connect to Paperless-ngx';

  @override
  String get wifiOnly => 'Wi-Fi only';

  @override
  String get wifiOnlySubtitle => 'Automatic sync does not use mobile data. Manual sync is always possible.';

  @override
  String get writeLetter => 'Write letter';

  @override
  String get writeLetterSubtitle => 'Compose a letter and file it as PDF';

  @override
  String get yes => 'Yes';

  @override
  String get yesterday => 'yesterday';

  @override
  String get yourChange => 'Your change';
}
