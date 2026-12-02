import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de'), Locale('en'), Locale('ru')];

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About ngxMobile'**
  String get aboutApp;

  /// No description provided for @aboutSync.
  ///
  /// In en, this message translates to:
  /// **'How synchronization works'**
  String get aboutSync;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @activeUploads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upload in progress} other{{count} uploads in progress}}'**
  String activeUploads(int count);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addCustomField.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get addCustomField;

  /// No description provided for @addDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get addDocument;

  /// No description provided for @addDocumentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How should the document get into Paperless?'**
  String get addDocumentSubtitle;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @addFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get addFile;

  /// No description provided for @addFileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PDF, images or other files from this device'**
  String get addFileSubtitle;

  /// No description provided for @addHomeWidget.
  ///
  /// In en, this message translates to:
  /// **'Add widget to home screen'**
  String get addHomeWidget;

  /// No description provided for @addHomeWidgetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox count with buttons for scanning and uploading'**
  String get addHomeWidgetSubtitle;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get addNote;

  /// No description provided for @addReceiptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read the QR code of a receipt'**
  String get addReceiptSubtitle;

  /// No description provided for @addScanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get addScanner;

  /// No description provided for @addScannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture pages with the camera – edges are detected'**
  String get addScannerSubtitle;

  /// No description provided for @addServer.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get addServer;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get added;

  /// No description provided for @addressBook.
  ///
  /// In en, this message translates to:
  /// **'Address book'**
  String get addressBook;

  /// No description provided for @addressBookEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts'**
  String get addressBookEmpty;

  /// No description provided for @addressBookEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add an address to use it repeatedly.'**
  String get addressBookEmptyHint;

  /// No description provided for @addressBookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage sender and recipient addresses'**
  String get addressBookSubtitle;

  /// No description provided for @addressCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get addressCity;

  /// No description provided for @addressCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get addressCompany;

  /// No description provided for @addressCompanyOptional.
  ///
  /// In en, this message translates to:
  /// **'Company (optional)'**
  String get addressCompanyOptional;

  /// No description provided for @addressCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get addressCountry;

  /// No description provided for @addressDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get addressDepartment;

  /// No description provided for @addressEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get addressEmail;

  /// No description provided for @addressExtraLine.
  ///
  /// In en, this message translates to:
  /// **'Address supplement'**
  String get addressExtraLine;

  /// No description provided for @addressFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get addressFirstName;

  /// No description provided for @addressFurtherDetails.
  ///
  /// In en, this message translates to:
  /// **'Further details'**
  String get addressFurtherDetails;

  /// No description provided for @addressIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least a name and address'**
  String get addressIncomplete;

  /// No description provided for @addressLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get addressLastName;

  /// No description provided for @addressPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get addressPhone;

  /// No description provided for @addressPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get addressPostalCode;

  /// No description provided for @addressSalutation.
  ///
  /// In en, this message translates to:
  /// **'Salutation'**
  String get addressSalutation;

  /// No description provided for @addressState.
  ///
  /// In en, this message translates to:
  /// **'State / province'**
  String get addressState;

  /// No description provided for @addressStreet.
  ///
  /// In en, this message translates to:
  /// **'Street and house number'**
  String get addressStreet;

  /// No description provided for @addressTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get addressTitle;

  /// No description provided for @allDocuments.
  ///
  /// In en, this message translates to:
  /// **'All documents'**
  String get allDocuments;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @alreadyArchived.
  ///
  /// In en, this message translates to:
  /// **'Not in the inbox.'**
  String get alreadyArchived;

  /// No description provided for @apiToken.
  ///
  /// In en, this message translates to:
  /// **'API token'**
  String get apiToken;

  /// No description provided for @apiTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Find your token in Paperless-ngx under “My Profile” → “API Auth Token”.'**
  String get apiTokenHint;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockEnabled.
  ///
  /// In en, this message translates to:
  /// **'App lock enabled'**
  String get appLockEnabled;

  /// No description provided for @appLockOff.
  ///
  /// In en, this message translates to:
  /// **'App lock is off'**
  String get appLockOff;

  /// No description provided for @appLockOn.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get appLockOn;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Require a PIN to open the app'**
  String get appLockSubtitle;

  /// No description provided for @appLocked.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile is locked'**
  String get appLocked;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Native mobile client for Paperless-ngx'**
  String get appTagline;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile'**
  String get appTitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, colours, list layout'**
  String get appearanceSubtitle;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @applyTemplateMessage.
  ///
  /// In en, this message translates to:
  /// **'This replaces the subject and text of the current letter.'**
  String get applyTemplateMessage;

  /// No description provided for @applyTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply {name}?'**
  String applyTemplateTitle(String name);

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive (remove inbox tags)'**
  String get archive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Document archived} other{{count} documents archived}}'**
  String archived(int count);

  /// No description provided for @archivedFile.
  ///
  /// In en, this message translates to:
  /// **'Archived version'**
  String get archivedFile;

  /// No description provided for @asn.
  ///
  /// In en, this message translates to:
  /// **'Archive serial number'**
  String get asn;

  /// No description provided for @asnInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid ASN: {value}'**
  String asnInvalid(String value);

  /// No description provided for @asnNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No matching document was found.'**
  String get asnNotFoundMessage;

  /// No description provided for @asnNotFoundOffline.
  ///
  /// In en, this message translates to:
  /// **'No matching document is available in the offline mirror.'**
  String get asnNotFoundOffline;

  /// No description provided for @asnNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No document for ASN {asn}'**
  String asnNotFoundTitle(int asn);

  /// No description provided for @asnPrefix.
  ///
  /// In en, this message translates to:
  /// **'ASN prefix'**
  String get asnPrefix;

  /// No description provided for @asnPrefixHint.
  ///
  /// In en, this message translates to:
  /// **'As PAPERLESS_CONSUMER_ASN_BARCODE_PREFIX on your server (default ASN). Stickers with just the number are recognised too.'**
  String get asnPrefixHint;

  /// No description provided for @asnStickers.
  ///
  /// In en, this message translates to:
  /// **'ASN stickers'**
  String get asnStickers;

  /// No description provided for @asnUploadWith.
  ///
  /// In en, this message translates to:
  /// **'Upload with this ASN'**
  String get asnUploadWith;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authToken.
  ///
  /// In en, this message translates to:
  /// **'API token'**
  String get authToken;

  /// No description provided for @autoOfflineFavorites.
  ///
  /// In en, this message translates to:
  /// **'Keep favorites offline'**
  String get autoOfflineFavorites;

  /// No description provided for @autoOfflineFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads the files of favorite documents automatically'**
  String get autoOfflineFavoritesSubtitle;

  /// No description provided for @autoSync.
  ///
  /// In en, this message translates to:
  /// **'Automatic synchronization'**
  String get autoSync;

  /// No description provided for @autoSyncEvery.
  ///
  /// In en, this message translates to:
  /// **'Automatic sync every {minutes} min'**
  String autoSyncEvery(int minutes);

  /// No description provided for @autoSyncOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic sync is off'**
  String get autoSyncOff;

  /// No description provided for @autoSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'While the app is open and periodically in the background'**
  String get autoSyncSubtitle;

  /// No description provided for @autoUpdateCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates automatically'**
  String get autoUpdateCheck;

  /// No description provided for @autoUpdateCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'At most once a day; only contacts api.github.com'**
  String get autoUpdateCheckSubtitle;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @backgroundLimitations.
  ///
  /// In en, this message translates to:
  /// **'Background sync uses Android WorkManager and iOS Background App Refresh. The operating system decides when it runs (at most every 15 minutes, often less in battery saver or Doze mode; on iOS typically a few times per day). It is therefore not real-time.'**
  String get backgroundLimitations;

  /// No description provided for @biometricNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint or face registered on this device'**
  String get biometricNotEnrolled;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get biometricUnlock;

  /// No description provided for @biometricUnlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or Face ID; the PIN remains as fallback'**
  String get biometricUnlockSubtitle;

  /// No description provided for @biometricUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this device'**
  String get biometricUnsupported;

  /// No description provided for @blockScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Block screenshots'**
  String get blockScreenshots;

  /// No description provided for @blockScreenshotsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prevents screenshots and screen recording of the app'**
  String get blockScreenshotsSubtitle;

  /// No description provided for @caCertificate.
  ///
  /// In en, this message translates to:
  /// **'Own CA certificate'**
  String get caCertificate;

  /// No description provided for @caCertificateHint.
  ///
  /// In en, this message translates to:
  /// **'Server certificates issued by this certificate authority are trusted for this server.'**
  String get caCertificateHint;

  /// No description provided for @caCertificateNone.
  ///
  /// In en, this message translates to:
  /// **'None – tap to import a PEM or DER file'**
  String get caCertificateNone;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @cacheLimit.
  ///
  /// In en, this message translates to:
  /// **'Cache limit'**
  String get cacheLimit;

  /// No description provided for @cached.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get cached;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied'**
  String get cameraPermissionDenied;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get cameraUnavailable;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cannotDeleteAllPages.
  ///
  /// In en, this message translates to:
  /// **'At least one page has to remain'**
  String get cannotDeleteAllPages;

  /// No description provided for @certificateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get certificateExpired;

  /// No description provided for @certificateFingerprint.
  ///
  /// In en, this message translates to:
  /// **'SHA-256 fingerprint'**
  String get certificateFingerprint;

  /// No description provided for @certificateInvalid.
  ///
  /// In en, this message translates to:
  /// **'The certificate could not be read. Check the password and the format (PKCS#12 or PEM with private key).'**
  String get certificateInvalid;

  /// No description provided for @certificateIssuer.
  ///
  /// In en, this message translates to:
  /// **'Issued by'**
  String get certificateIssuer;

  /// No description provided for @certificatePassword.
  ///
  /// In en, this message translates to:
  /// **'Certificate password'**
  String get certificatePassword;

  /// No description provided for @certificatePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password for {name}'**
  String certificatePasswordTitle(String name);

  /// No description provided for @certificateSelfSigned.
  ///
  /// In en, this message translates to:
  /// **'Self-signed'**
  String get certificateSelfSigned;

  /// No description provided for @certificateSubject.
  ///
  /// In en, this message translates to:
  /// **'Issued to'**
  String get certificateSubject;

  /// No description provided for @certificateValidity.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get certificateValidity;

  /// No description provided for @certificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get certificates;

  /// No description provided for @certificatesConfigured.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 certificate configured} other{{count} certificates configured}}'**
  String certificatesConfigured(int count);

  /// No description provided for @certificatesSaved.
  ///
  /// In en, this message translates to:
  /// **'Certificates saved'**
  String get certificatesSaved;

  /// No description provided for @certificatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Client certificate (mTLS), own CA, self-signed certificates'**
  String get certificatesSubtitle;

  /// No description provided for @cfAddCondition.
  ///
  /// In en, this message translates to:
  /// **'Add condition'**
  String get cfAddCondition;

  /// No description provided for @cfByValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get cfByValue;

  /// No description provided for @cfConditionContains.
  ///
  /// In en, this message translates to:
  /// **'{name} contains \"{text}\"'**
  String cfConditionContains(String name, String text);

  /// No description provided for @cfConditionExists.
  ///
  /// In en, this message translates to:
  /// **'{name} is set'**
  String cfConditionExists(String name);

  /// No description provided for @cfContains.
  ///
  /// In en, this message translates to:
  /// **'Contains'**
  String get cfContains;

  /// No description provided for @cfFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Filter by the values of custom fields, e.g. an amount range or a due date.'**
  String get cfFilterEmpty;

  /// No description provided for @cfFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get cfFrom;

  /// No description provided for @cfHasField.
  ///
  /// In en, this message translates to:
  /// **'Has field'**
  String get cfHasField;

  /// No description provided for @cfHasFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Shows documents that have the field \"{name}\", whatever its value.'**
  String cfHasFieldHint(String name);

  /// No description provided for @cfTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get cfTo;

  /// No description provided for @cfTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Yes/no'**
  String get cfTypeBoolean;

  /// No description provided for @cfTypeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get cfTypeDate;

  /// No description provided for @cfTypeDocumentLink.
  ///
  /// In en, this message translates to:
  /// **'Document link'**
  String get cfTypeDocumentLink;

  /// No description provided for @cfTypeInteger.
  ///
  /// In en, this message translates to:
  /// **'Whole number'**
  String get cfTypeInteger;

  /// No description provided for @cfTypeLongText.
  ///
  /// In en, this message translates to:
  /// **'Long text'**
  String get cfTypeLongText;

  /// No description provided for @cfTypeMonetary.
  ///
  /// In en, this message translates to:
  /// **'Amount of money'**
  String get cfTypeMonetary;

  /// No description provided for @cfTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get cfTypeNumber;

  /// No description provided for @cfTypeSelect.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get cfTypeSelect;

  /// No description provided for @cfTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get cfTypeText;

  /// No description provided for @cfTypeUrl.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get cfTypeUrl;

  /// No description provided for @changeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get changeDelete;

  /// No description provided for @changeLayout.
  ///
  /// In en, this message translates to:
  /// **'Change layout'**
  String get changeLayout;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @changelog.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get changelog;

  /// No description provided for @changelogInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get changelogInstalled;

  /// No description provided for @changelogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Changes in every version'**
  String get changelogSubtitle;

  /// No description provided for @changelogUnreleased.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get changelogUnreleased;

  /// No description provided for @channelNewDocuments.
  ///
  /// In en, this message translates to:
  /// **'New documents'**
  String get channelNewDocuments;

  /// No description provided for @channelSync.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get channelSync;

  /// No description provided for @channelUpdates.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get channelUpdates;

  /// No description provided for @channelUploads.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get channelUploads;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @checkInterval.
  ///
  /// In en, this message translates to:
  /// **'Check interval'**
  String get checkInterval;

  /// No description provided for @checkingForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get checkingForUpdates;

  /// No description provided for @checksum.
  ///
  /// In en, this message translates to:
  /// **'Checksum (MD5)'**
  String get checksum;

  /// No description provided for @chooseFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get chooseFiles;

  /// No description provided for @chooseRecipient.
  ///
  /// In en, this message translates to:
  /// **'Choose recipient'**
  String get chooseRecipient;

  /// No description provided for @chooseSender.
  ///
  /// In en, this message translates to:
  /// **'Choose sender'**
  String get chooseSender;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @clearCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Removes cached files and thumbnails. Documents marked for offline use are kept.'**
  String get clearCacheMessage;

  /// No description provided for @clearDateFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove date filter'**
  String get clearDateFilter;

  /// No description provided for @clearFinished.
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get clearFinished;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearHistory;

  /// No description provided for @clearLog.
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get clearLog;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @clientCertificate.
  ///
  /// In en, this message translates to:
  /// **'Client certificate (mTLS)'**
  String get clientCertificate;

  /// No description provided for @clientCertificateFromFile.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get clientCertificateFromFile;

  /// No description provided for @clientCertificateFromFileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'.p12 / .pfx or PEM – stored encrypted in the app'**
  String get clientCertificateFromFileSubtitle;

  /// No description provided for @clientCertificateFromSystem.
  ///
  /// In en, this message translates to:
  /// **'From Android certificate store'**
  String get clientCertificateFromSystem;

  /// No description provided for @clientCertificateFromSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use a certificate installed on the device. The key stays in Android and is only used, never exported.'**
  String get clientCertificateFromSystemSubtitle;

  /// No description provided for @clientCertificateHint.
  ///
  /// In en, this message translates to:
  /// **'Presented when the server or its reverse proxy requires mutual TLS – for the API, uploads, downloads, background sync and single sign-on. Stored encrypted on this device only.'**
  String get clientCertificateHint;

  /// No description provided for @clientCertificateNone.
  ///
  /// In en, this message translates to:
  /// **'None – tap to import a .p12/.pfx or PEM file'**
  String get clientCertificateNone;

  /// No description provided for @clientCertificateSystem.
  ///
  /// In en, this message translates to:
  /// **'Android certificate store: {alias}'**
  String clientCertificateSystem(String alias);

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @configured.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get configured;

  /// No description provided for @confirmBiometric.
  ///
  /// In en, this message translates to:
  /// **'Confirm to enable biometric unlock'**
  String get confirmBiometric;

  /// No description provided for @conflictResolved.
  ///
  /// In en, this message translates to:
  /// **'Conflict resolved'**
  String get conflictResolved;

  /// No description provided for @conflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get conflicts;

  /// No description provided for @conflictsExplanation.
  ///
  /// In en, this message translates to:
  /// **'These documents were changed on the server after you edited them offline. Nothing was overwritten – choose which version to keep.'**
  String get conflictsExplanation;

  /// No description provided for @conflictsNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 conflict needs your decision} other{{count} conflicts need your decision}}'**
  String conflictsNeedAttention(int count);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @connectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Paperless-ngx {version} · API v{api} · signed in as {user}'**
  String connectionDetails(String version, int api, String user);

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get connectionFailed;

  /// No description provided for @connectionOk.
  ///
  /// In en, this message translates to:
  /// **'Connection successful'**
  String get connectionOk;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copyContent.
  ///
  /// In en, this message translates to:
  /// **'Copy content'**
  String get copyContent;

  /// No description provided for @copyReport.
  ///
  /// In en, this message translates to:
  /// **'Copy report'**
  String get copyReport;

  /// No description provided for @correspondent.
  ///
  /// In en, this message translates to:
  /// **'Correspondent'**
  String get correspondent;

  /// No description provided for @correspondents.
  ///
  /// In en, this message translates to:
  /// **'Correspondents'**
  String get correspondents;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @countryNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get countryNotSpecified;

  /// No description provided for @createLabel.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}”'**
  String createLabel(String name);

  /// No description provided for @createLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'New {kind}'**
  String createLabelTitle(String kind);

  /// No description provided for @createNew.
  ///
  /// In en, this message translates to:
  /// **'Create new'**
  String get createNew;

  /// No description provided for @createShareLink.
  ///
  /// In en, this message translates to:
  /// **'Create share link'**
  String get createShareLink;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyHint.
  ///
  /// In en, this message translates to:
  /// **'Three-letter code such as EUR or USD; empty = server default'**
  String get currencyHint;

  /// No description provided for @customFields.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get customFields;

  /// No description provided for @customFieldsShort.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get customFieldsShort;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get customRange;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get dashboard;

  /// No description provided for @dashboardSectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose and reorder the sections of the home screen.'**
  String get dashboardSectionsHint;

  /// No description provided for @dataAndSync.
  ///
  /// In en, this message translates to:
  /// **'Data & sync'**
  String get dataAndSync;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @defaultInboxOnly.
  ///
  /// In en, this message translates to:
  /// **'Show only inbox by default'**
  String get defaultInboxOnly;

  /// No description provided for @defaultInboxOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'The documents tab opens with the inbox filter'**
  String get defaultInboxOnlySubtitle;

  /// No description provided for @defaultSort.
  ///
  /// In en, this message translates to:
  /// **'Default sorting'**
  String get defaultSort;

  /// No description provided for @defaultTemplates.
  ///
  /// In en, this message translates to:
  /// **'Default templates'**
  String get defaultTemplates;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAnyway.
  ///
  /// In en, this message translates to:
  /// **'Delete anyway'**
  String get deleteAnyway;

  /// No description provided for @deleteConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'This document was modified on the server ({time}) after you deleted it offline.'**
  String deleteConflictMessage(String time);

  /// No description provided for @deleteContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete contact?'**
  String get deleteContactTitle;

  /// No description provided for @deleteDocumentsMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The document is moved to the trash on the server.} other{The documents are moved to the trash on the server.}}'**
  String deleteDocumentsMessage(int count);

  /// No description provided for @deleteDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete document?} other{Delete {count} documents?}}'**
  String deleteDocumentsTitle(int count);

  /// No description provided for @deleteLabelMessage.
  ///
  /// In en, this message translates to:
  /// **'It is removed from all documents. Documents themselves are not deleted.'**
  String get deleteLabelMessage;

  /// No description provided for @deleteLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteLabelTitle(String name);

  /// No description provided for @deleteLetterFiledMessage.
  ///
  /// In en, this message translates to:
  /// **'Only the letter in the app is deleted. The document filed in Paperless-ngx is kept.'**
  String get deleteLetterFiledMessage;

  /// No description provided for @deleteLetterMessage.
  ///
  /// In en, this message translates to:
  /// **'The draft is deleted permanently.'**
  String get deleteLetterMessage;

  /// No description provided for @deleteLetterTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete letter?'**
  String get deleteLetterTitle;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get deleteNote;

  /// No description provided for @deleteNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteNoteMessage;

  /// No description provided for @deleteOriginal.
  ///
  /// In en, this message translates to:
  /// **'Delete original afterwards'**
  String get deleteOriginal;

  /// No description provided for @deleteOriginals.
  ///
  /// In en, this message translates to:
  /// **'Delete originals'**
  String get deleteOriginals;

  /// No description provided for @deleteOriginalsHint.
  ///
  /// In en, this message translates to:
  /// **'After the new document was created successfully'**
  String get deleteOriginalsHint;

  /// No description provided for @deletePages.
  ///
  /// In en, this message translates to:
  /// **'Delete pages'**
  String get deletePages;

  /// No description provided for @deletePagesConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The selected page is removed from the document.} other{The {count} selected pages are removed from the document.}}'**
  String deletePagesConfirm(int count);

  /// No description provided for @deletePagesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the pages to delete'**
  String get deletePagesHint;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// No description provided for @deletePermanentlyMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The document is deleted permanently. This cannot be undone.} other{{count} documents are deleted permanently. This cannot be undone.}}'**
  String deletePermanentlyMessage(int count);

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Document deleted} other{{count} documents deleted}}'**
  String deleted(int count);

  /// No description provided for @deletedOffline.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Will be deleted when online} other{{count} documents will be deleted when online}}'**
  String deletedOffline(int count);

  /// No description provided for @deletedPermanently.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted permanently} other{{count} documents deleted permanently}}'**
  String deletedPermanently(int count);

  /// No description provided for @detailsAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get detailsAssignment;

  /// No description provided for @detailsDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get detailsDates;

  /// No description provided for @detailsFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get detailsFile;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// No description provided for @diagnosticsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Technical information for troubleshooting. The log only exists in memory, is redacted (no tokens or passwords) and is never sent automatically.'**
  String get diagnosticsExplanation;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @disableAppLock.
  ///
  /// In en, this message translates to:
  /// **'Disable app lock?'**
  String get disableAppLock;

  /// No description provided for @disableAppLockMessage.
  ///
  /// In en, this message translates to:
  /// **'Anyone with access to this device can then open your documents.'**
  String get disableAppLockMessage;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @discardChange.
  ///
  /// In en, this message translates to:
  /// **'Discard this change?'**
  String get discardChange;

  /// No description provided for @discardChangeMessage.
  ///
  /// In en, this message translates to:
  /// **'The server version is restored on this device.'**
  String get discardChangeMessage;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChanges;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your edits will be lost.'**
  String get discardChangesMessage;

  /// No description provided for @documentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No documents} =1{1 document} other{{count} documents}}'**
  String documentCount(int count);

  /// No description provided for @documentId.
  ///
  /// In en, this message translates to:
  /// **'Document ID'**
  String get documentId;

  /// No description provided for @documentList.
  ///
  /// In en, this message translates to:
  /// **'Document list'**
  String get documentList;

  /// No description provided for @documentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Document not found'**
  String get documentNotFound;

  /// No description provided for @documentNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted or you lack permission to view it.'**
  String get documentNotFoundMessage;

  /// No description provided for @documentType.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get documentType;

  /// No description provided for @documentTypes.
  ///
  /// In en, this message translates to:
  /// **'Document types'**
  String get documentTypes;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @downloadApk.
  ///
  /// In en, this message translates to:
  /// **'Download APK'**
  String get downloadApk;

  /// No description provided for @downloadProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent} %'**
  String downloadProgress(int percent);

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get downloading;

  /// No description provided for @duplicateLetter.
  ///
  /// In en, this message translates to:
  /// **'Duplicate letter'**
  String get duplicateLetter;

  /// No description provided for @duplicateTemplate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate template'**
  String get duplicateTemplate;

  /// No description provided for @dynamicColor.
  ///
  /// In en, this message translates to:
  /// **'Dynamic color'**
  String get dynamicColor;

  /// No description provided for @dynamicColorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use colors from your wallpaper'**
  String get dynamicColorSubtitle;

  /// No description provided for @dynamicColorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Requires Android 12 or newer'**
  String get dynamicColorUnsupported;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editContact.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get editContact;

  /// No description provided for @editDocument.
  ///
  /// In en, this message translates to:
  /// **'Edit document'**
  String get editDocument;

  /// No description provided for @editLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLabelTitle;

  /// No description provided for @editLetter.
  ///
  /// In en, this message translates to:
  /// **'Edit letter'**
  String get editLetter;

  /// No description provided for @editOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Changes are saved locally and synced automatically; conflicts with newer server data are detected.'**
  String get editOfflineHint;

  /// No description provided for @editPages.
  ///
  /// In en, this message translates to:
  /// **'Edit pages'**
  String get editPages;

  /// No description provided for @editServer.
  ///
  /// In en, this message translates to:
  /// **'Edit server'**
  String get editServer;

  /// No description provided for @editTags.
  ///
  /// In en, this message translates to:
  /// **'Edit tags'**
  String get editTags;

  /// No description provided for @editTemplate.
  ///
  /// In en, this message translates to:
  /// **'Edit template'**
  String get editTemplate;

  /// No description provided for @emptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get emptyTrash;

  /// No description provided for @enterAsn.
  ///
  /// In en, this message translates to:
  /// **'Enter ASN'**
  String get enterAsn;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @errorCaCertificate.
  ///
  /// In en, this message translates to:
  /// **'The CA certificate could not be read (PEM or DER expected).'**
  String get errorCaCertificate;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorCertificate.
  ///
  /// In en, this message translates to:
  /// **'The server certificate is not trusted. Import your CA certificate or trust the server certificate under Certificates.'**
  String get errorCertificate;

  /// No description provided for @errorClientCertificate.
  ///
  /// In en, this message translates to:
  /// **'The server requires a client certificate or rejected the configured one. Import a valid client certificate under Certificates.'**
  String get errorClientCertificate;

  /// No description provided for @errorClientCertificateDetails.
  ///
  /// In en, this message translates to:
  /// **'The server requires a client certificate or rejected the configured one. Import a valid client certificate under Certificates. ({details})'**
  String errorClientCertificateDetails(String details);

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get errorForbidden;

  /// No description provided for @errorLocal.
  ///
  /// In en, this message translates to:
  /// **'A local storage error occurred.'**
  String get errorLocal;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found on the server.'**
  String get errorNotFound;

  /// No description provided for @errorNotPaperless.
  ///
  /// In en, this message translates to:
  /// **'No Paperless-ngx API found at this address.'**
  String get errorNotPaperless;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error (HTTP {code}).'**
  String errorServer(String code);

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The API token is invalid or has expired.'**
  String get errorUnauthorized;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errorUnknown;

  /// No description provided for @errorUnsupportedServer.
  ///
  /// In en, this message translates to:
  /// **'Unsupported server: {details}'**
  String errorUnsupportedServer(String details);

  /// No description provided for @errorUnsupportedServerGeneric.
  ///
  /// In en, this message translates to:
  /// **'This server version is not supported.'**
  String get errorUnsupportedServerGeneric;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the input: {details}'**
  String errorValidation(String details);

  /// No description provided for @errorValidationGeneric.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the input.'**
  String get errorValidationGeneric;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password.'**
  String get errorWrongCredentials;

  /// No description provided for @exitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullscreen;

  /// No description provided for @failedChanges.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failedChanges;

  /// No description provided for @favoriteAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get favoriteAdded;

  /// No description provided for @favoriteRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get favoriteRemoved;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @fileLetter.
  ///
  /// In en, this message translates to:
  /// **'File in Paperless'**
  String get fileLetter;

  /// No description provided for @fileLetterMessage.
  ///
  /// In en, this message translates to:
  /// **'The finished letter will be uploaded to {name}.'**
  String fileLetterMessage(String name);

  /// No description provided for @fileLetterTitle.
  ///
  /// In en, this message translates to:
  /// **'File letter?'**
  String get fileLetterTitle;

  /// No description provided for @fileNotOffline.
  ///
  /// In en, this message translates to:
  /// **'The file is not available offline.'**
  String get fileNotOffline;

  /// No description provided for @filePickerLocked.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile is locked. Open the app and unlock it to pick documents.'**
  String get filePickerLocked;

  /// No description provided for @filterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filterDate;

  /// No description provided for @flashlight.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get flashlight;

  /// No description provided for @floatingNavBar.
  ///
  /// In en, this message translates to:
  /// **'Floating navigation bar'**
  String get floatingNavBar;

  /// No description provided for @floatingNavBarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rounded bar that floats above the content'**
  String get floatingNavBarSubtitle;

  /// No description provided for @formatBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get formatBold;

  /// No description provided for @formatBullet.
  ///
  /// In en, this message translates to:
  /// **'Bullet list'**
  String get formatBullet;

  /// No description provided for @formatItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get formatItalic;

  /// No description provided for @formatUnderline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get formatUnderline;

  /// No description provided for @fromAddressBook.
  ///
  /// In en, this message translates to:
  /// **'From address book'**
  String get fromAddressBook;

  /// No description provided for @fullSync.
  ///
  /// In en, this message translates to:
  /// **'Full resync'**
  String get fullSync;

  /// No description provided for @fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullscreen;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @generalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, start page, sorting, dashboard'**
  String get generalSubtitle;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPage;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @hideInAppSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Hide content in app switcher'**
  String get hideInAppSwitcher;

  /// No description provided for @hideInAppSwitcherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows a cover instead of your documents in recent apps'**
  String get hideInAppSwitcherSubtitle;

  /// No description provided for @historyCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get historyCreated;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get historyDeleted;

  /// No description provided for @historyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'History unavailable'**
  String get historyUnavailable;

  /// No description provided for @historyUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The audit log is disabled on the server or you lack permission to view it.'**
  String get historyUnavailableMessage;

  /// No description provided for @historyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get historyUpdated;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String hours(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @httpWarning.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted connection: token and documents are transmitted in plain text. Only use HTTP in trusted local networks or via VPN.'**
  String get httpWarning;

  /// No description provided for @httpWarningShort.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted connection (HTTP)'**
  String get httpWarningShort;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @inboxAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done – nothing new in your inbox'**
  String get inboxAllDone;

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your inbox is empty.'**
  String get inboxEmpty;

  /// No description provided for @inboxTag.
  ///
  /// In en, this message translates to:
  /// **'Inbox tag'**
  String get inboxTag;

  /// No description provided for @inboxTagHint.
  ///
  /// In en, this message translates to:
  /// **'New documents receive this tag automatically.'**
  String get inboxTagHint;

  /// No description provided for @inboxWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document is waiting for you} other{{count} documents are waiting for you}}'**
  String inboxWaiting(int count);

  /// No description provided for @includePrereleases.
  ///
  /// In en, this message translates to:
  /// **'Include pre-releases'**
  String get includePrereleases;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get info;

  /// No description provided for @integration.
  ///
  /// In en, this message translates to:
  /// **'Integration'**
  String get integration;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// No description provided for @invalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http(s) address'**
  String get invalidUrl;

  /// No description provided for @iosUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'On iOS, updates are installed via the App Store or TestFlight.'**
  String get iosUpdateHint;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @keepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep my version'**
  String get keepMine;

  /// No description provided for @keepServer.
  ///
  /// In en, this message translates to:
  /// **'Keep server version'**
  String get keepServer;

  /// No description provided for @keyChainInstall.
  ///
  /// In en, this message translates to:
  /// **'Install certificate'**
  String get keyChainInstall;

  /// No description provided for @keyChainInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'The certificate was not installed in Android. Alternatively import the file directly into the app.'**
  String get keyChainInstallFailed;

  /// No description provided for @keyChainNothingChosenMessage.
  ///
  /// In en, this message translates to:
  /// **'Android did not return a certificate. Usually no client certificate is installed in the Android certificate store yet, or it was installed as \"Wi-Fi certificate\" (only \"VPN & app user certificate\" is available to apps).\n\nYou can install a .p12/.pfx file into the Android store now – Android asks for its password and a name. If Android rejects the file, export it with legacy encryption (openssl pkcs12 -export -legacy …) or import it directly into the app instead.'**
  String get keyChainNothingChosenMessage;

  /// No description provided for @keyChainNothingChosenTitle.
  ///
  /// In en, this message translates to:
  /// **'No certificate selected'**
  String get keyChainNothingChosenTitle;

  /// No description provided for @labelDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get labelDeleted;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @last3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get last3Months;

  /// No description provided for @lastErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String lastErrorDetail(String error);

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String lastSynced(String time);

  /// No description provided for @lastYear.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get lastYear;

  /// No description provided for @layoutComfortable.
  ///
  /// In en, this message translates to:
  /// **'Comfortable (with thumbnails)'**
  String get layoutComfortable;

  /// No description provided for @layoutCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get layoutCompact;

  /// No description provided for @layoutGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get layoutGrid;

  /// No description provided for @legalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 ngxMobile contributors · Apache License 2.0\nPaperless-ngx is an independent project; ngxMobile is not affiliated with it.'**
  String get legalese;

  /// No description provided for @letterAlreadyFiled.
  ///
  /// In en, this message translates to:
  /// **'This letter is already filed'**
  String get letterAlreadyFiled;

  /// No description provided for @letterClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get letterClosing;

  /// No description provided for @letterContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get letterContent;

  /// No description provided for @letterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get letterDate;

  /// No description provided for @letterDefaults.
  ///
  /// In en, this message translates to:
  /// **'Defaults for new letters'**
  String get letterDefaults;

  /// No description provided for @letterDefaultsHint.
  ///
  /// In en, this message translates to:
  /// **'Format, font and style apply to new letters; each letter can be changed individually.'**
  String get letterDefaultsHint;

  /// No description provided for @letterDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get letterDrafts;

  /// No description provided for @letterEnclosures.
  ///
  /// In en, this message translates to:
  /// **'Enclosures'**
  String get letterEnclosures;

  /// No description provided for @letterEnclosuresHint.
  ///
  /// In en, this message translates to:
  /// **'One enclosure per line'**
  String get letterEnclosuresHint;

  /// No description provided for @letterFiled.
  ///
  /// In en, this message translates to:
  /// **'Letter filed'**
  String get letterFiled;

  /// No description provided for @letterFiling.
  ///
  /// In en, this message translates to:
  /// **'Filing on {name}'**
  String letterFiling(String name);

  /// No description provided for @letterFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get letterFont;

  /// No description provided for @letterFontSans.
  ///
  /// In en, this message translates to:
  /// **'Sans serif'**
  String get letterFontSans;

  /// No description provided for @letterFontSerif.
  ///
  /// In en, this message translates to:
  /// **'Serif'**
  String get letterFontSerif;

  /// No description provided for @letterFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get letterFontSize;

  /// No description provided for @letterFooter.
  ///
  /// In en, this message translates to:
  /// **'Footer'**
  String get letterFooter;

  /// No description provided for @letterFooterHint.
  ///
  /// In en, this message translates to:
  /// **'For example bank details, up to three lines'**
  String get letterFooterHint;

  /// No description provided for @letterFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get letterFormat;

  /// No description provided for @letterFormatAustria.
  ///
  /// In en, this message translates to:
  /// **'Austria'**
  String get letterFormatAustria;

  /// No description provided for @letterFormatDinA.
  ///
  /// In en, this message translates to:
  /// **'DIN 5008 Form A'**
  String get letterFormatDinA;

  /// No description provided for @letterFormatDinB.
  ///
  /// In en, this message translates to:
  /// **'DIN 5008 Form B'**
  String get letterFormatDinB;

  /// No description provided for @letterFormatFrance.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get letterFormatFrance;

  /// No description provided for @letterFormatSwitzerland.
  ///
  /// In en, this message translates to:
  /// **'Switzerland'**
  String get letterFormatSwitzerland;

  /// No description provided for @letterFormatUk.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get letterFormatUk;

  /// No description provided for @letterFormatUs.
  ///
  /// In en, this message translates to:
  /// **'US Letter'**
  String get letterFormatUs;

  /// No description provided for @letterIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Sender, recipient, subject and text are required'**
  String get letterIncomplete;

  /// No description provided for @letterLayout.
  ///
  /// In en, this message translates to:
  /// **'Letter layout'**
  String get letterLayout;

  /// No description provided for @letterMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get letterMoreOptions;

  /// No description provided for @letterMoreOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Date, references, salutation, closing, enclosures and footer'**
  String get letterMoreOptionsSubtitle;

  /// No description provided for @letterOurReference.
  ///
  /// In en, this message translates to:
  /// **'Our reference'**
  String get letterOurReference;

  /// No description provided for @letterPaperless.
  ///
  /// In en, this message translates to:
  /// **'Paperless'**
  String get letterPaperless;

  /// No description provided for @letterPaperlessHint.
  ///
  /// In en, this message translates to:
  /// **'The letter is uploaded as PDF with subject as title, the letter date, this correspondent and the document type and tags from Settings → Letters.'**
  String get letterPaperlessHint;

  /// No description provided for @letterPlace.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get letterPlace;

  /// No description provided for @letterQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'Letter queued for filing'**
  String get letterQueuedOffline;

  /// No description provided for @letterRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get letterRecipient;

  /// No description provided for @letterRecipientEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipient'**
  String get letterRecipientEmpty;

  /// No description provided for @letterSalutationLine.
  ///
  /// In en, this message translates to:
  /// **'Salutation'**
  String get letterSalutationLine;

  /// No description provided for @letterSaved.
  ///
  /// In en, this message translates to:
  /// **'Letter saved'**
  String get letterSaved;

  /// No description provided for @letterSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get letterSender;

  /// No description provided for @letterSenderEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a sender'**
  String get letterSenderEmpty;

  /// No description provided for @letterSignatureName.
  ///
  /// In en, this message translates to:
  /// **'Name under signature'**
  String get letterSignatureName;

  /// No description provided for @letterStyleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get letterStyleClassic;

  /// No description provided for @letterStyleModern.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get letterStyleModern;

  /// No description provided for @letterSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get letterSubject;

  /// No description provided for @letterTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get letterTemplate;

  /// No description provided for @letterTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get letterTemplates;

  /// No description provided for @letterTemplatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Built-in and custom letter templates'**
  String get letterTemplatesSubtitle;

  /// No description provided for @letterText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get letterText;

  /// No description provided for @letterTextHint.
  ///
  /// In en, this message translates to:
  /// **'Use an empty line for a new paragraph. Start a line with \"- \" for a list.'**
  String get letterTextHint;

  /// No description provided for @letterYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Our reference'**
  String get letterYourMessage;

  /// No description provided for @letterYourReference.
  ///
  /// In en, this message translates to:
  /// **'Your reference'**
  String get letterYourReference;

  /// No description provided for @letters.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get letters;

  /// No description provided for @lettersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No letters yet'**
  String get lettersEmpty;

  /// No description provided for @lettersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Create a letter, or start from a template.'**
  String get lettersEmptyHint;

  /// No description provided for @lettersFiled.
  ///
  /// In en, this message translates to:
  /// **'Filed letters'**
  String get lettersFiled;

  /// No description provided for @lettersSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Format, font, filing, templates, address book'**
  String get lettersSettingsSubtitle;

  /// No description provided for @lettersToInbox.
  ///
  /// In en, this message translates to:
  /// **'Add new letters to the inbox'**
  String get lettersToInbox;

  /// No description provided for @lettersToInboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paperless adds inbox tags to new documents. Off: they are removed again from filed letters, since you wrote them yourself.'**
  String get lettersToInboxSubtitle;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// No description provided for @linkDocument.
  ///
  /// In en, this message translates to:
  /// **'Link document'**
  String get linkDocument;

  /// No description provided for @linkedDocuments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 linked document} other{{count} linked documents}}'**
  String linkedDocuments(int count);

  /// No description provided for @listLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get listLayout;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @loadingDocument.
  ///
  /// In en, this message translates to:
  /// **'Loading document…'**
  String get loadingDocument;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately when leaving the app'**
  String get lockImmediately;

  /// No description provided for @lockTimeout.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockTimeout;

  /// No description provided for @logEntries.
  ///
  /// In en, this message translates to:
  /// **'Log ({count} entries)'**
  String logEntries(int count);

  /// No description provided for @loggedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String loggedInAs(String name);

  /// No description provided for @makeAvailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Make available offline'**
  String get makeAvailableOffline;

  /// No description provided for @makingOffline.
  ///
  /// In en, this message translates to:
  /// **'Downloading for offline use'**
  String get makingOffline;

  /// No description provided for @manageServers.
  ///
  /// In en, this message translates to:
  /// **'Manage servers'**
  String get manageServers;

  /// No description provided for @manageStorage.
  ///
  /// In en, this message translates to:
  /// **'Manage storage'**
  String get manageStorage;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @mergeChanges.
  ///
  /// In en, this message translates to:
  /// **'Apply only non-conflicting changes'**
  String get mergeChanges;

  /// No description provided for @mergeDocuments.
  ///
  /// In en, this message translates to:
  /// **'Merge documents'**
  String get mergeDocuments;

  /// No description provided for @mergeHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order. The selected document provides title, tags and other metadata.'**
  String get mergeHint;

  /// No description provided for @mergeQueued.
  ///
  /// In en, this message translates to:
  /// **'The merged document is being processed and appears shortly'**
  String get mergeQueued;

  /// No description provided for @metadataOptional.
  ///
  /// In en, this message translates to:
  /// **'Metadata (optional)'**
  String get metadataOptional;

  /// No description provided for @metadataSource.
  ///
  /// In en, this message translates to:
  /// **'Metadata'**
  String get metadataSource;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String minutes(int count);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(int count);

  /// No description provided for @modified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get modified;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @motion.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get motion;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @navDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get navDocuments;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @newContact.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get newContact;

  /// No description provided for @newDocumentNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'New document notifications off'**
  String get newDocumentNotificationsOff;

  /// No description provided for @newDocumentNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'New document notifications on'**
  String get newDocumentNotificationsOn;

  /// No description provided for @newLetter.
  ///
  /// In en, this message translates to:
  /// **'New letter'**
  String get newLetter;

  /// No description provided for @newPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN (4–8 digits)'**
  String get newPin;

  /// No description provided for @newSenderAddress.
  ///
  /// In en, this message translates to:
  /// **'New sender address'**
  String get newSenderAddress;

  /// No description provided for @newTemplate.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get newTemplate;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @noContent.
  ///
  /// In en, this message translates to:
  /// **'No text content'**
  String get noContent;

  /// No description provided for @noContentMessage.
  ///
  /// In en, this message translates to:
  /// **'Paperless-ngx did not recognise any text in this document.'**
  String get noContentMessage;

  /// No description provided for @noCustomFieldsOnServer.
  ///
  /// In en, this message translates to:
  /// **'No custom fields are set up on the server. They are created in the Paperless-ngx web interface.'**
  String get noCustomFieldsOnServer;

  /// No description provided for @noDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get noDocuments;

  /// No description provided for @noDocumentsForFilter.
  ///
  /// In en, this message translates to:
  /// **'No documents match the current filters.'**
  String get noDocumentsForFilter;

  /// No description provided for @noDocumentsMessage.
  ///
  /// In en, this message translates to:
  /// **'Upload or scan your first document.'**
  String get noDocumentsMessage;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavorites;

  /// No description provided for @noFavoritesMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the star on a document to add it. Favorites are stored on this device and can be kept offline automatically.'**
  String get noFavoritesMessage;

  /// No description provided for @noFavoritesShort.
  ///
  /// In en, this message translates to:
  /// **'Star documents to find them here.'**
  String get noFavoritesShort;

  /// No description provided for @noFilesSelected.
  ///
  /// In en, this message translates to:
  /// **'Scan a document or choose files, photos or images.'**
  String get noFilesSelected;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No history entries'**
  String get noHistory;

  /// No description provided for @noInboxTags.
  ///
  /// In en, this message translates to:
  /// **'No inbox tag is configured on the server.'**
  String get noInboxTags;

  /// No description provided for @noLabelsFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get noLabelsFound;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get noNotes;

  /// No description provided for @noNotesMessage.
  ///
  /// In en, this message translates to:
  /// **'Notes are stored on the server and visible to everyone with access.'**
  String get noNotesMessage;

  /// No description provided for @noOfflineDocuments.
  ///
  /// In en, this message translates to:
  /// **'No files stored yet.'**
  String get noOfflineDocuments;

  /// No description provided for @noPendingChanges.
  ///
  /// In en, this message translates to:
  /// **'No pending changes – everything is on the server.'**
  String get noPendingChanges;

  /// No description provided for @noRecentDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents you open appear here.'**
  String get noRecentDocuments;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @noResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try other terms, another search mode or fewer filters.'**
  String get noResultsMessage;

  /// No description provided for @noServer.
  ///
  /// In en, this message translates to:
  /// **'No server'**
  String get noServer;

  /// No description provided for @noTags.
  ///
  /// In en, this message translates to:
  /// **'No tags'**
  String get noTags;

  /// No description provided for @noTemplate.
  ///
  /// In en, this message translates to:
  /// **'No template'**
  String get noTemplate;

  /// No description provided for @nonConflictingFields.
  ///
  /// In en, this message translates to:
  /// **'Also changed without conflict: {fields}'**
  String nonConflictingFields(String fields);

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @noneSelected.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneSelected;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get notAssigned;

  /// No description provided for @notesOffline.
  ///
  /// In en, this message translates to:
  /// **'Notes can only be added online'**
  String get notesOffline;

  /// No description provided for @notificationLimitations.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile has no push service and sends no data to third parties. New documents are detected by periodic background checks scheduled by the operating system, so notifications can be delayed – sometimes by hours on iOS or with aggressive battery optimisation. Exclude ngxMobile from battery optimisation for more reliable checks.'**
  String get notificationLimitations;

  /// No description provided for @notificationNewDocument.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get notificationNewDocument;

  /// No description provided for @notificationNewDocumentGeneric.
  ///
  /// In en, this message translates to:
  /// **'A new document is available in Paperless-ngx'**
  String get notificationNewDocumentGeneric;

  /// No description provided for @notificationNewDocuments.
  ///
  /// In en, this message translates to:
  /// **'{count} new documents'**
  String notificationNewDocuments(String count);

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was denied. You can allow it in the system settings.'**
  String get notificationPermissionDenied;

  /// No description provided for @notificationPreview.
  ///
  /// In en, this message translates to:
  /// **'Show document titles'**
  String get notificationPreview;

  /// No description provided for @notificationPreviewSample.
  ///
  /// In en, this message translates to:
  /// **'Sample document'**
  String get notificationPreviewSample;

  /// No description provided for @notificationPreviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off: notifications only say that a new document arrived'**
  String get notificationPreviewSubtitle;

  /// No description provided for @notificationSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get notificationSound;

  /// No description provided for @notificationSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Synchronization failed'**
  String get notificationSyncFailed;

  /// No description provided for @notificationSyncFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Some changes could not be synchronized ({reason}). Open ngxMobile for details.'**
  String notificationSyncFailedBody(String reason);

  /// No description provided for @notificationUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile {version} is available'**
  String notificationUpdateAvailable(String version);

  /// No description provided for @notificationUploadDone.
  ///
  /// In en, this message translates to:
  /// **'Upload complete'**
  String get notificationUploadDone;

  /// No description provided for @notificationUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get notificationUploadFailed;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked'**
  String get notificationsBlocked;

  /// No description provided for @notificationsBlockedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so ngxMobile can inform you.'**
  String get notificationsBlockedSubtitle;

  /// No description provided for @notifyNewDocuments.
  ///
  /// In en, this message translates to:
  /// **'New documents'**
  String get notifyNewDocuments;

  /// No description provided for @notifyNewDocumentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checks the server periodically and notifies you about documents added since'**
  String get notifyNewDocumentsSubtitle;

  /// No description provided for @notifySyncErrors.
  ///
  /// In en, this message translates to:
  /// **'Synchronization errors'**
  String get notifySyncErrors;

  /// No description provided for @notifyUploads.
  ///
  /// In en, this message translates to:
  /// **'Upload finished or failed'**
  String get notifyUploads;

  /// No description provided for @offlineAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Available offline} other{{count} documents available offline}}'**
  String offlineAdded(int count);

  /// No description provided for @offlineAllDocuments.
  ///
  /// In en, this message translates to:
  /// **'Keep all documents offline'**
  String get offlineAllDocuments;

  /// No description provided for @offlineAllDocumentsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get offlineAllDocumentsConfirm;

  /// No description provided for @offlineAllDocumentsConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The files of all {count} documents are downloaded and kept on this device. This may need a lot of storage and data volume. With \"Wi-Fi only\" the download only runs on Wi-Fi; an interrupted download continues with the next sync.'**
  String offlineAllDocumentsConfirmMessage(int count);

  /// No description provided for @offlineAllDocumentsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Download all documents?'**
  String get offlineAllDocumentsConfirmTitle;

  /// No description provided for @offlineAllDocumentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads the files of all documents during sync and keeps them up to date – no cache limit.'**
  String get offlineAllDocumentsSubtitle;

  /// No description provided for @offlineAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get offlineAvailable;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline – showing locally stored data. Changes are synced later.'**
  String get offlineBanner;

  /// No description provided for @offlineContent.
  ///
  /// In en, this message translates to:
  /// **'Include OCR text'**
  String get offlineContent;

  /// No description provided for @offlineContentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enables offline content search; needs more storage'**
  String get offlineContentSubtitle;

  /// No description provided for @offlineCoverage.
  ///
  /// In en, this message translates to:
  /// **'{offline} of {total} documents on this device'**
  String offlineCoverage(int offline, int total);

  /// No description provided for @offlineData.
  ///
  /// In en, this message translates to:
  /// **'Offline data'**
  String get offlineData;

  /// No description provided for @offlineDocuments.
  ///
  /// In en, this message translates to:
  /// **'Files on this device'**
  String get offlineDocuments;

  /// No description provided for @offlineMirror.
  ///
  /// In en, this message translates to:
  /// **'Keep all document metadata offline'**
  String get offlineMirror;

  /// No description provided for @offlineMirrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse, filter and search your whole archive without a connection'**
  String get offlineMirrorSubtitle;

  /// No description provided for @offlineRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Offline copy is now regular cache} other{{count} offline copies are now regular cache}}'**
  String offlineRemoved(int count);

  /// No description provided for @offlineSettings.
  ///
  /// In en, this message translates to:
  /// **'Offline settings'**
  String get offlineSettings;

  /// No description provided for @offlineStorage.
  ///
  /// In en, this message translates to:
  /// **'Offline storage'**
  String get offlineStorage;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @onDocuments.
  ///
  /// In en, this message translates to:
  /// **'On {count} of {total}'**
  String onDocuments(int count, int total);

  /// No description provided for @onboarding1Text.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile is the app for your own Paperless-ngx server: browse, search and edit your archive wherever you are.'**
  String get onboarding1Text;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Your documents, always at hand'**
  String get onboarding1Title;

  /// No description provided for @onboarding2Text.
  ///
  /// In en, this message translates to:
  /// **'Scan letters with the camera, read receipts or share files from other apps – Paperless-ngx takes care of the text recognition.'**
  String get onboarding2Text;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Scan and upload'**
  String get onboarding2Title;

  /// No description provided for @onboarding3Text.
  ///
  /// In en, this message translates to:
  /// **'Your archive is mirrored on the device. Changes made without a connection are synced as soon as you are back online.'**
  String get onboarding3Text;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get onboarding3Title;

  /// No description provided for @onboarding4Text.
  ///
  /// In en, this message translates to:
  /// **'No cloud, no tracking: your documents only go to your own server. The app lock, client certificates and a securely stored access token protect your data.'**
  String get onboarding4Text;

  /// No description provided for @onboarding4Title.
  ///
  /// In en, this message translates to:
  /// **'Private and secure'**
  String get onboarding4Title;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @openDocument.
  ///
  /// In en, this message translates to:
  /// **'Open document'**
  String get openDocument;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @openWithOtherApp.
  ///
  /// In en, this message translates to:
  /// **'Open with another app'**
  String get openWithOtherApp;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @organize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get organize;

  /// No description provided for @originalFile.
  ///
  /// In en, this message translates to:
  /// **'Original file'**
  String get originalFile;

  /// No description provided for @ownAddress.
  ///
  /// In en, this message translates to:
  /// **'Own address'**
  String get ownAddress;

  /// No description provided for @ownAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Can be used as sender'**
  String get ownAddressHint;

  /// No description provided for @ownTemplates.
  ///
  /// In en, this message translates to:
  /// **'My templates'**
  String get ownTemplates;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @pageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String pageCount(int count);

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pageNumber(int page);

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String pageOf(int page, int count);

  /// No description provided for @pageOperationRunning.
  ///
  /// In en, this message translates to:
  /// **'Paperless-ngx is editing the PDF…'**
  String get pageOperationRunning;

  /// No description provided for @pageOperationsOnline.
  ///
  /// In en, this message translates to:
  /// **'Editing pages needs a connection to the server'**
  String get pageOperationsOnline;

  /// No description provided for @pageOverview.
  ///
  /// In en, this message translates to:
  /// **'Page overview'**
  String get pageOverview;

  /// No description provided for @pageRange.
  ///
  /// In en, this message translates to:
  /// **'1 – {count}'**
  String pageRange(int count);

  /// No description provided for @pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pages;

  /// No description provided for @pagesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page selected} other{{count} pages selected}}'**
  String pagesSelected(int count);

  /// No description provided for @pagesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Document updated'**
  String get pagesUpdated;

  /// No description provided for @paperlessDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile is an independent open-source project and not affiliated with the Paperless-ngx project. “Paperless-ngx” is used only to describe compatibility.'**
  String get paperlessDisclaimer;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordNotStoredHint.
  ///
  /// In en, this message translates to:
  /// **'Your password is only used once to obtain an API token and is never stored.'**
  String get passwordNotStoredHint;

  /// No description provided for @pathTemplate.
  ///
  /// In en, this message translates to:
  /// **'Path template'**
  String get pathTemplate;

  /// No description provided for @pendingChanges.
  ///
  /// In en, this message translates to:
  /// **'Pending changes'**
  String get pendingChanges;

  /// No description provided for @pendingConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict: this document was also changed on the server. Tap to resolve.'**
  String get pendingConflict;

  /// No description provided for @pendingFailed.
  ///
  /// In en, this message translates to:
  /// **'A change could not be saved. Tap for details.'**
  String get pendingFailed;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Local changes are waiting to be synced.'**
  String get pendingSync;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get pinChanged;

  /// No description provided for @pinCooldown.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s.'**
  String pinCooldown(int seconds);

  /// No description provided for @pinDigitsEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} digits entered'**
  String pinDigitsEntered(int count);

  /// No description provided for @pinLength.
  ///
  /// In en, this message translates to:
  /// **'The PIN must have 4 to 8 digits.'**
  String get pinLength;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs do not match.'**
  String get pinMismatch;

  /// No description provided for @pinTooSimple.
  ///
  /// In en, this message translates to:
  /// **'This PIN is too easy to guess.'**
  String get pinTooSimple;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @pinnedOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get pinnedOffline;

  /// No description provided for @prerelease.
  ///
  /// In en, this message translates to:
  /// **'Pre-release'**
  String get prerelease;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @previewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No preview available'**
  String get previewUnavailable;

  /// No description provided for @previewUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This file type cannot be displayed in the app.'**
  String get previewUnavailableMessage;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile communicates only with the Paperless-ngx servers you configure and – if the update check is enabled – with api.github.com to look up new versions.\n\nNo analytics, no telemetry, no advertising, no crash reporting to third parties. Document contents never leave your device except to your own server, or when you explicitly share them.\n\nData stored on the device: server profiles (the API token in the Android Keystore / iOS Keychain), document metadata and optionally OCR text, downloaded files, thumbnails, favorites, search history and pending changes. Removing a server profile deletes all of its local data; uninstalling the app removes everything.\n\nThe document scanner uses the system scanner (Google ML Kit on Android, VisionKit on iOS), which processes images on the device.'**
  String get privacyText;

  /// No description provided for @profileNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Profile name (optional)'**
  String get profileNameOptional;

  /// No description provided for @receiptAutoUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload automatically'**
  String get receiptAutoUpload;

  /// No description provided for @receiptAutoUploadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On: receipts are filed right away with the tags above. Off: the upload form opens so you can check them first.'**
  String get receiptAutoUploadSubtitle;

  /// No description provided for @receiptDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Receipt could not be downloaded'**
  String get receiptDownloadFailed;

  /// No description provided for @receiptDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading receipt from {host}…'**
  String receiptDownloading(String host);

  /// No description provided for @receiptFiling.
  ///
  /// In en, this message translates to:
  /// **'Receipt filing on {name}'**
  String receiptFiling(String name);

  /// No description provided for @receiptNoDocumentFound.
  ///
  /// In en, this message translates to:
  /// **'No PDF or image was found on this page.'**
  String get receiptNoDocumentFound;

  /// No description provided for @receiptNoLinkMessage.
  ///
  /// In en, this message translates to:
  /// **'This code could not be identified as a receipt link: {value}'**
  String receiptNoLinkMessage(String value);

  /// No description provided for @receiptNoLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'No receipt link'**
  String get receiptNoLinkTitle;

  /// No description provided for @receiptQueued.
  ///
  /// In en, this message translates to:
  /// **'Receipt is being filed'**
  String get receiptQueued;

  /// No description provided for @receiptTseMessage.
  ///
  /// In en, this message translates to:
  /// **'This QR code is the TSE signature of a paper receipt (fiscal security code), not a link to a digital receipt. Scan or photograph the receipt itself instead.'**
  String get receiptTseMessage;

  /// No description provided for @receiptTseTitle.
  ///
  /// In en, this message translates to:
  /// **'TSE signature'**
  String get receiptTseTitle;

  /// No description provided for @receiptsAndAsn.
  ///
  /// In en, this message translates to:
  /// **'Receipts & ASN'**
  String get receiptsAndAsn;

  /// No description provided for @receiptsAndAsnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tags and document type for receipts, ASN sticker prefix'**
  String get receiptsAndAsnSubtitle;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @recentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get recentlyAdded;

  /// No description provided for @recentlyOpened.
  ///
  /// In en, this message translates to:
  /// **'Recently opened'**
  String get recentlyOpened;

  /// No description provided for @recommendApp.
  ///
  /// In en, this message translates to:
  /// **'Recommend ngxMobile'**
  String get recommendApp;

  /// No description provided for @recommendAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share the app with friends and colleagues'**
  String get recommendAppSubtitle;

  /// No description provided for @recommendSubject.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile – the app for Paperless-ngx'**
  String get recommendSubject;

  /// No description provided for @recommendText.
  ///
  /// In en, this message translates to:
  /// **'I manage my documents with ngxMobile, the app for Paperless-ngx: {url}'**
  String recommendText(String url);

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce animations'**
  String get reduceMotion;

  /// No description provided for @reduceMotionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Disables page transitions and decorative animations'**
  String get reduceMotionSubtitle;

  /// No description provided for @releasedOn.
  ///
  /// In en, this message translates to:
  /// **'Released on {date}'**
  String releasedOn(String date);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @removeField.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeField(String name);

  /// No description provided for @removeOffline.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copy'**
  String get removeOffline;

  /// No description provided for @removeServerMessage.
  ///
  /// In en, this message translates to:
  /// **'The token and all data stored on this device for this server (offline files, favorites, pending changes) are deleted. Nothing is deleted on the server.'**
  String get removeServerMessage;

  /// No description provided for @removeServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String removeServerTitle(String name);

  /// No description provided for @repeatPin.
  ///
  /// In en, this message translates to:
  /// **'Repeat PIN'**
  String get repeatPin;

  /// No description provided for @reportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get reportBug;

  /// No description provided for @reportBugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens GitHub Issues with technical details (no server address or user name)'**
  String get reportBugSubtitle;

  /// No description provided for @reportVulnerability.
  ///
  /// In en, this message translates to:
  /// **'Report a security vulnerability'**
  String get reportVulnerability;

  /// No description provided for @reportVulnerabilitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please report privately – see the security policy'**
  String get reportVulnerabilitySubtitle;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @resolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get resolve;

  /// No description provided for @resolveConflict.
  ///
  /// In en, this message translates to:
  /// **'Resolve conflict'**
  String get resolveConflict;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Document restored} other{{count} documents restored}}'**
  String restored(int count);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get rotate;

  /// No description provided for @rotate180.
  ///
  /// In en, this message translates to:
  /// **'Rotate 180°'**
  String get rotate180;

  /// No description provided for @rotateHint.
  ///
  /// In en, this message translates to:
  /// **'Rotates all pages'**
  String get rotateHint;

  /// No description provided for @rotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get rotateLeft;

  /// No description provided for @rotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get rotateRight;

  /// No description provided for @rotationDegrees.
  ///
  /// In en, this message translates to:
  /// **'Rotate by {degrees}°'**
  String rotationDegrees(int degrees);

  /// No description provided for @salutation.
  ///
  /// In en, this message translates to:
  /// **'Salutation'**
  String get salutation;

  /// No description provided for @salutationMr.
  ///
  /// In en, this message translates to:
  /// **'Mr'**
  String get salutationMr;

  /// No description provided for @salutationMs.
  ///
  /// In en, this message translates to:
  /// **'Ms'**
  String get salutationMs;

  /// No description provided for @salutationMx.
  ///
  /// In en, this message translates to:
  /// **'Mx'**
  String get salutationMx;

  /// No description provided for @salutationNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get salutationNone;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @saveOriginal.
  ///
  /// In en, this message translates to:
  /// **'Save original file'**
  String get saveOriginal;

  /// No description provided for @saveSearch.
  ///
  /// In en, this message translates to:
  /// **'Save search'**
  String get saveSearch;

  /// No description provided for @saveToAddressBook.
  ///
  /// In en, this message translates to:
  /// **'Save to address book'**
  String get saveToAddressBook;

  /// No description provided for @saveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get saveToDevice;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved locally – will be synced'**
  String get savedOffline;

  /// No description provided for @savedSearches.
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get savedSearches;

  /// No description provided for @savedToDevice.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get savedToDevice;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @scanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scanAgain;

  /// No description provided for @scanAsn.
  ///
  /// In en, this message translates to:
  /// **'Scan ASN sticker'**
  String get scanAsn;

  /// No description provided for @scanAsnHint.
  ///
  /// In en, this message translates to:
  /// **'Place the ASN sticker in the frame'**
  String get scanAsnHint;

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceipt;

  /// No description provided for @scanReceiptHint.
  ///
  /// In en, this message translates to:
  /// **'Place the receipt QR code in the frame'**
  String get scanReceiptHint;

  /// No description provided for @scannerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The document scanner is not available on this device. Use the camera instead.'**
  String get scannerUnavailable;

  /// No description provided for @searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search contacts'**
  String get searchContacts;

  /// No description provided for @searchDocuments.
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get searchDocuments;

  /// No description provided for @searchFullTextHint.
  ///
  /// In en, this message translates to:
  /// **'Full-text search'**
  String get searchFullTextHint;

  /// No description provided for @searchLabels.
  ///
  /// In en, this message translates to:
  /// **'Search {kind}'**
  String searchLabels(String kind);

  /// No description provided for @searchMode.
  ///
  /// In en, this message translates to:
  /// **'Search mode'**
  String get searchMode;

  /// No description provided for @searchModeFullText.
  ///
  /// In en, this message translates to:
  /// **'Full text (ranked)'**
  String get searchModeFullText;

  /// No description provided for @searchModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Title only'**
  String get searchModeTitle;

  /// No description provided for @searchModeTitleContent.
  ///
  /// In en, this message translates to:
  /// **'Title & content'**
  String get searchModeTitleContent;

  /// No description provided for @searchSaved.
  ///
  /// In en, this message translates to:
  /// **'Search saved'**
  String get searchSaved;

  /// No description provided for @searchTips.
  ///
  /// In en, this message translates to:
  /// **'Search tips'**
  String get searchTips;

  /// No description provided for @searchTipsBody.
  ///
  /// In en, this message translates to:
  /// **'Full-text search supports Paperless query syntax, e.g. “invoice correspondent:utility”, “tag:tax created:[2025 to 2026]”, quoted phrases and wildcards like “insur*”. Offline, title and stored content are searched instead.'**
  String get searchTipsBody;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{count} seconds'**
  String seconds(int count);

  /// No description provided for @sectionOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview & sync status'**
  String get sectionOverview;

  /// No description provided for @sectionQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get sectionQuickActions;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @securityExplanation.
  ///
  /// In en, this message translates to:
  /// **'API tokens are stored in the Android Keystore / iOS Keychain. The PIN is only stored as a salted PBKDF2 hash. Documents and the database are kept in the app’s private storage, protected by the operating system’s file encryption.'**
  String get securityExplanation;

  /// No description provided for @securityUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'This update fixes security issues. Please install it soon.'**
  String get securityUpdateHint;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @selectedFiles.
  ///
  /// In en, this message translates to:
  /// **'Selected files'**
  String get selectedFiles;

  /// No description provided for @sendTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Send test notification'**
  String get sendTestNotification;

  /// No description provided for @serverInfoDetails.
  ///
  /// In en, this message translates to:
  /// **'Paperless-ngx {version}\nServer API version: {serverApi}\nUsed API version: {usedApi}\nUser: {user}'**
  String serverInfoDetails(String version, int serverApi, int usedApi, String user);

  /// No description provided for @serverRemoved.
  ///
  /// In en, this message translates to:
  /// **'Server removed'**
  String get serverRemoved;

  /// No description provided for @serverSection.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverSection;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverUrl;

  /// No description provided for @serverVersion.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverVersion;

  /// No description provided for @servers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get servers;

  /// No description provided for @setCorrespondent.
  ///
  /// In en, this message translates to:
  /// **'Set correspondent'**
  String get setCorrespondent;

  /// No description provided for @setDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Set document type'**
  String get setDocumentType;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @setStoragePath.
  ///
  /// In en, this message translates to:
  /// **'Set storage path'**
  String get setStoragePath;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Share link copied to clipboard'**
  String get shareLinkCopied;

  /// No description provided for @shareLinkExpiry.
  ///
  /// In en, this message translates to:
  /// **'Link expires after'**
  String get shareLinkExpiry;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @showInFilePicker.
  ///
  /// In en, this message translates to:
  /// **'Show in file picker'**
  String get showInFilePicker;

  /// No description provided for @showInFilePickerLockHint.
  ///
  /// In en, this message translates to:
  /// **'With the app lock enabled, documents are available for a few minutes after unlocking.'**
  String get showInFilePickerLockHint;

  /// No description provided for @showInFilePickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Other apps can pick your documents directly from ngxMobile – for example for an upload or an e-mail attachment – without saving them first.'**
  String get showInFilePickerSubtitle;

  /// No description provided for @showingOfflineCopy.
  ///
  /// In en, this message translates to:
  /// **'Server not reachable – showing the offline copy.'**
  String get showingOfflineCopy;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortAdded.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get sortAdded;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortCreated.
  ///
  /// In en, this message translates to:
  /// **'Date created'**
  String get sortCreated;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @sortModified.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get sortModified;

  /// No description provided for @sortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get sortRelevance;

  /// No description provided for @sortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sortTitle;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split;

  /// No description provided for @splitAfterPage.
  ///
  /// In en, this message translates to:
  /// **'Split after page {page}'**
  String splitAfterPage(int page);

  /// No description provided for @splitHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the scissors after a page to split there'**
  String get splitHint;

  /// No description provided for @splitParts.
  ///
  /// In en, this message translates to:
  /// **'Creates {count} documents'**
  String splitParts(int count);

  /// No description provided for @splitQueued.
  ///
  /// In en, this message translates to:
  /// **'{count} new documents are being processed and appear shortly'**
  String splitQueued(int count);

  /// No description provided for @ssoAvailable.
  ///
  /// In en, this message translates to:
  /// **'Single sign-on available'**
  String get ssoAvailable;

  /// No description provided for @ssoChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking login options…'**
  String get ssoChecking;

  /// No description provided for @ssoFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in could not be completed ({reason}). Please try again.'**
  String ssoFailed(String reason);

  /// No description provided for @ssoHint.
  ///
  /// In en, this message translates to:
  /// **'You sign in on your server’s own login page. ngxMobile never sees your SSO password – it only receives your Paperless API token.'**
  String get ssoHint;

  /// No description provided for @ssoOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'This server only allows single sign-on. ngxMobile never sees your SSO password – it only receives your Paperless API token.'**
  String get ssoOnlyHint;

  /// No description provided for @ssoSignInWith.
  ///
  /// In en, this message translates to:
  /// **'Sign in with {provider}'**
  String ssoSignInWith(String provider);

  /// No description provided for @startPage.
  ///
  /// In en, this message translates to:
  /// **'Start page'**
  String get startPage;

  /// No description provided for @storageCache.
  ///
  /// In en, this message translates to:
  /// **'Document cache'**
  String get storageCache;

  /// No description provided for @storageDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get storageDatabase;

  /// No description provided for @storageDatabaseCount.
  ///
  /// In en, this message translates to:
  /// **'Database ({count} documents)'**
  String storageDatabaseCount(int count);

  /// No description provided for @storageOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline documents ({count})'**
  String storageOffline(int count);

  /// No description provided for @storagePath.
  ///
  /// In en, this message translates to:
  /// **'Storage path'**
  String get storagePath;

  /// No description provided for @storagePaths.
  ///
  /// In en, this message translates to:
  /// **'Storage paths'**
  String get storagePaths;

  /// No description provided for @storageThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Thumbnails'**
  String get storageThumbnails;

  /// No description provided for @storageUsedTotal.
  ///
  /// In en, this message translates to:
  /// **'used on this device'**
  String get storageUsedTotal;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @switchServer.
  ///
  /// In en, this message translates to:
  /// **'Switch server'**
  String get switchServer;

  /// No description provided for @switchTo.
  ///
  /// In en, this message translates to:
  /// **'Switch to'**
  String get switchTo;

  /// No description provided for @switchedTo.
  ///
  /// In en, this message translates to:
  /// **'Switched to {name}'**
  String switchedTo(String name);

  /// No description provided for @syncAndOffline.
  ///
  /// In en, this message translates to:
  /// **'Sync & offline'**
  String get syncAndOffline;

  /// No description provided for @syncExplanation.
  ///
  /// In en, this message translates to:
  /// **'Edits are stored locally first and sent to the server as soon as it is reachable. Before sending, the app compares each field with the current server version: fields changed only by you are applied, tag changes are merged, and if the same field was changed differently on the server you decide which value wins. Newer server data is never overwritten silently.'**
  String get syncExplanation;

  /// No description provided for @syncFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Last synchronization failed'**
  String get syncFailedShort;

  /// No description provided for @syncInterval.
  ///
  /// In en, this message translates to:
  /// **'Sync interval'**
  String get syncInterval;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncSettings.
  ///
  /// In en, this message translates to:
  /// **'Sync settings'**
  String get syncSettings;

  /// No description provided for @syncStepDownload.
  ///
  /// In en, this message translates to:
  /// **'Downloading documents: {current} of {total}…'**
  String syncStepDownload(int current, int total);

  /// No description provided for @syncStepFiles.
  ///
  /// In en, this message translates to:
  /// **'Updating offline files…'**
  String get syncStepFiles;

  /// No description provided for @syncStepLabels.
  ///
  /// In en, this message translates to:
  /// **'Updating tags and correspondents…'**
  String get syncStepLabels;

  /// No description provided for @syncStepMirror.
  ///
  /// In en, this message translates to:
  /// **'Updating offline data…'**
  String get syncStepMirror;

  /// No description provided for @syncStepPush.
  ///
  /// In en, this message translates to:
  /// **'Sending changes…'**
  String get syncStepPush;

  /// No description provided for @syncedLabel.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncedLabel;

  /// No description provided for @synchronization.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get synchronization;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing…'**
  String get syncing;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get systemLanguage;

  /// No description provided for @tabContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get tabContent;

  /// No description provided for @tabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tabDetails;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get tabNotes;

  /// No description provided for @tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tag;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @templateDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Non-binding samples without guarantee of correctness, completeness or legal validity. They do not replace legal advice. Check deadlines and formal requirements in each case, including whether a handwritten signature is required.'**
  String get templateDisclaimer;

  /// No description provided for @templateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get templateName;

  /// No description provided for @templatePlaceholderHint.
  ///
  /// In en, this message translates to:
  /// **'Use [square brackets] for values you want to replace.'**
  String get templatePlaceholderHint;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testConnection;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleFromFile.
  ///
  /// In en, this message translates to:
  /// **'Taken from the file name'**
  String get titleFromFile;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmpty;

  /// No description provided for @trashEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Deleted documents are kept on the server for a while before they are removed permanently.'**
  String get trashEmptyMessage;

  /// No description provided for @trashUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server has no trash (Paperless-ngx 2.10 or newer required).'**
  String get trashUnsupported;

  /// No description provided for @trustCertificate.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get trustCertificate;

  /// No description provided for @trustCertificateMessage.
  ///
  /// In en, this message translates to:
  /// **'The certificate of {host} could not be verified. Only trust it if it is your server\'s certificate (for example a self-signed one) – compare the fingerprint with the certificate on your server.'**
  String trustCertificateMessage(String host);

  /// No description provided for @trustCertificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Untrusted certificate'**
  String get trustCertificateTitle;

  /// No description provided for @trustSystemCertificates.
  ///
  /// In en, this message translates to:
  /// **'Trust system certificate authorities'**
  String get trustSystemCertificates;

  /// No description provided for @trustSystemCertificatesOff.
  ///
  /// In en, this message translates to:
  /// **'Only the own CA and trusted (pinned) certificates are accepted. On the next connection you are asked to trust the server certificate.'**
  String get trustSystemCertificatesOff;

  /// No description provided for @trustSystemCertificatesOn.
  ///
  /// In en, this message translates to:
  /// **'Certificates from publicly trusted CAs are accepted.'**
  String get trustSystemCertificatesOn;

  /// No description provided for @trustedCertificates.
  ///
  /// In en, this message translates to:
  /// **'Trusted server certificates'**
  String get trustedCertificates;

  /// No description provided for @trustedCertificatesHint.
  ///
  /// In en, this message translates to:
  /// **'Self-signed or otherwise untrusted certificates you accepted. Exactly these certificates (by SHA-256 fingerprint) are accepted – validation is never switched off.'**
  String get trustedCertificatesHint;

  /// No description provided for @trustedCertificatesNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get trustedCertificatesNone;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock ngxMobile'**
  String get unlockReason;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @untitledLetter.
  ///
  /// In en, this message translates to:
  /// **'Untitled letter'**
  String get untitledLetter;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get upToDate;

  /// No description provided for @upToDateVersion.
  ///
  /// In en, this message translates to:
  /// **'ngxMobile {version} is up to date'**
  String upToDateVersion(String version);

  /// No description provided for @updateAvailableVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String updateAvailableVersion(String version);

  /// No description provided for @updateBadge.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateBadge;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Update check failed: {error}'**
  String updateCheckFailed(String error);

  /// No description provided for @updateNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Updates are checked via GitHub Releases.'**
  String get updateNotChecked;

  /// No description provided for @updatedDocuments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Document updated} other{{count} documents updated}}'**
  String updatedDocuments(int count);

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @uploadDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get uploadDone;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get uploadFailed;

  /// No description provided for @uploadFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Upload 1 file} other{Upload {count} files}}'**
  String uploadFiles(int count);

  /// No description provided for @uploadOcrHint.
  ///
  /// In en, this message translates to:
  /// **'Paperless-ngx performs OCR and applies its matching rules on the server. Empty fields are filled automatically.'**
  String get uploadOcrHint;

  /// No description provided for @uploadProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing on server (OCR)…'**
  String get uploadProcessing;

  /// No description provided for @uploadQueue.
  ///
  /// In en, this message translates to:
  /// **'Upload queue'**
  String get uploadQueue;

  /// No description provided for @uploadQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'No uploads'**
  String get uploadQueueEmpty;

  /// No description provided for @uploadQueueEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Uploaded documents and their processing status appear here.'**
  String get uploadQueueEmptyMessage;

  /// No description provided for @uploadQueued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Upload started} other{{count} uploads started}}'**
  String uploadQueued(int count);

  /// No description provided for @uploadQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Queued – uploads when online} other{{count} files queued – uploaded when online}}'**
  String uploadQueuedOffline(int count);

  /// No description provided for @uploadQueuedState.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get uploadQueuedState;

  /// No description provided for @uploadUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {percent} %'**
  String uploadUploading(int percent);

  /// No description provided for @uploadWaitingRetry.
  ///
  /// In en, this message translates to:
  /// **'Waiting for connection'**
  String get uploadWaitingRetry;

  /// No description provided for @uploadsShort.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get uploadsShort;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get useBiometrics;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @viewRelease.
  ///
  /// In en, this message translates to:
  /// **'View release'**
  String get viewRelease;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your own Paperless-ngx server. Your documents stay on your server and this device.'**
  String get welcomeMessage;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to Paperless-ngx'**
  String get welcomeTitle;

  /// No description provided for @wifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get wifiOnly;

  /// No description provided for @wifiOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic sync does not use mobile data. Manual sync is always possible.'**
  String get wifiOnlySubtitle;

  /// No description provided for @writeLetter.
  ///
  /// In en, this message translates to:
  /// **'Write letter'**
  String get writeLetter;

  /// No description provided for @writeLetterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compose a letter and file it as PDF'**
  String get writeLetterSubtitle;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get yesterday;

  /// No description provided for @yourChange.
  ///
  /// In en, this message translates to:
  /// **'Your change'**
  String get yourChange;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
