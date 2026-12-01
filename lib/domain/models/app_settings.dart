import 'package:flutter/widgets.dart';

import 'document_filter.dart';
import 'letter.dart';

enum AppThemeMode { system, light, dark }

enum DocumentListLayout { comfortable, compact, grid }

enum StartPage { dashboard, documents, search, favorites }

enum DashboardSection { overview, quickActions, inbox, recentlyAdded, recentlyOpened, favorites, savedSearches }

/// Seed colours offered when dynamic colour is off or unavailable.
const List<Color> accentColors = [
  Color(0xFF17845C), // Paperless green
  Color(0xFF2B63D9),
  Color(0xFF6750A4),
  Color(0xFFB3261E),
  Color(0xFFC25E00),
  Color(0xFF00838F),
  Color(0xFF5D5F5F),
];

/// User preferences (non-sensitive, stored in shared preferences).
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.dynamicColor = true,
    this.accentColor = 0xFF17845C,
    this.listLayout = DocumentListLayout.comfortable,
    this.reduceMotion = false,
    this.floatingNavBar = false,
    this.onboardingDone = false,
    this.localeCode,
    this.defaultSort = SortField.created,
    this.defaultSortDescending = true,
    this.defaultInboxOnly = false,
    this.startPage = StartPage.dashboard,
    this.dashboardSections = const [
      DashboardSection.overview,
      DashboardSection.quickActions,
      DashboardSection.inbox,
      DashboardSection.recentlyAdded,
      DashboardSection.recentlyOpened,
      DashboardSection.favorites,
      DashboardSection.savedSearches,
    ],
    this.autoSync = true,
    this.syncIntervalMinutes = 60,
    this.wifiOnly = false,
    this.offlineMirror = true,
    this.offlineContent = true,
    this.autoOfflineFavorites = true,
    this.offlineAllDocuments = false,
    this.cacheLimitMb = 500,
    this.notifyNewDocuments = false,
    this.notifyUploads = true,
    this.notifySyncErrors = true,
    this.notificationPreview = true,
    this.notificationSound = true,
    this.checkIntervalMinutes = 60,
    this.autoUpdateCheck = true,
    this.includePrereleases = false,
    this.lockEnabled = false,
    this.biometricsEnabled = false,
    this.lockTimeoutSeconds = 0,
    this.hideInAppSwitcher = true,
    this.blockScreenshots = false,
    this.showInFilePicker = true,
    this.letterFormat = LetterFormat.din5008B,
    this.letterFont = LetterFont.sans,
    this.letterFontSize = 11,
    this.letterStyle = LetterStyle.modern,
    this.asnPrefix = 'ASN',
  });

  final AppThemeMode themeMode;
  final bool dynamicColor;
  final int accentColor;
  final DocumentListLayout listLayout;
  final bool reduceMotion;

  /// Bottom navigation as a floating, rounded bar above the content.
  final bool floatingNavBar;

  /// The introduction shown on the very first start was completed or skipped.
  final bool onboardingDone;

  /// `null` follows the system language.
  final String? localeCode;
  final SortField defaultSort;
  final bool defaultSortDescending;
  final bool defaultInboxOnly;
  final StartPage startPage;

  /// Visible dashboard sections in display order.
  final List<DashboardSection> dashboardSections;

  final bool autoSync;
  final int syncIntervalMinutes;
  final bool wifiOnly;

  /// Mirror the metadata of all documents for offline browsing.
  final bool offlineMirror;

  /// Also store OCR text locally (enables offline full-text search).
  final bool offlineContent;
  final bool autoOfflineFavorites;

  /// Download the files of all documents (needs the offline mirror). They
  /// are exempt from the cache limit while this is on.
  final bool offlineAllDocuments;
  final int cacheLimitMb;

  final bool notifyNewDocuments;
  final bool notifyUploads;
  final bool notifySyncErrors;

  /// Show document titles in notifications (off = generic text only).
  final bool notificationPreview;
  final bool notificationSound;
  final int checkIntervalMinutes;

  final bool autoUpdateCheck;
  final bool includePrereleases;

  final bool lockEnabled;
  final bool biometricsEnabled;

  /// 0 = lock immediately when the app is left.
  final int lockTimeoutSeconds;
  final bool hideInAppSwitcher;
  final bool blockScreenshots;

  /// Offer the documents in other apps' file pickers (Android documents
  /// provider), e.g. to attach or upload them without saving a copy first.
  final bool showInFilePicker;

  /// Defaults for new letters.
  final LetterFormat letterFormat;
  final LetterFont letterFont;
  final int letterFontSize;
  final LetterStyle letterStyle;

  /// Prefix of ASN barcodes (Paperless `PAPERLESS_CONSUMER_ASN_BARCODE_PREFIX`).
  final String asnPrefix;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  bool get anyBackgroundWork => autoSync || notifyNewDocuments;

  DocumentFilter get defaultFilter =>
      DocumentFilter(sortField: defaultSort, sortDescending: defaultSortDescending, inboxOnly: defaultInboxOnly);

  static const _unset = Object();

  AppSettings copyWith({
    AppThemeMode? themeMode,
    bool? dynamicColor,
    int? accentColor,
    DocumentListLayout? listLayout,
    bool? reduceMotion,
    bool? floatingNavBar,
    bool? onboardingDone,
    Object? localeCode = _unset,
    SortField? defaultSort,
    bool? defaultSortDescending,
    bool? defaultInboxOnly,
    StartPage? startPage,
    List<DashboardSection>? dashboardSections,
    bool? autoSync,
    int? syncIntervalMinutes,
    bool? wifiOnly,
    bool? offlineMirror,
    bool? offlineContent,
    bool? autoOfflineFavorites,
    bool? offlineAllDocuments,
    int? cacheLimitMb,
    bool? notifyNewDocuments,
    bool? notifyUploads,
    bool? notifySyncErrors,
    bool? notificationPreview,
    bool? notificationSound,
    int? checkIntervalMinutes,
    bool? autoUpdateCheck,
    bool? includePrereleases,
    bool? lockEnabled,
    bool? biometricsEnabled,
    int? lockTimeoutSeconds,
    bool? hideInAppSwitcher,
    bool? blockScreenshots,
    bool? showInFilePicker,
    LetterFormat? letterFormat,
    LetterFont? letterFont,
    int? letterFontSize,
    LetterStyle? letterStyle,
    String? asnPrefix,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    dynamicColor: dynamicColor ?? this.dynamicColor,
    accentColor: accentColor ?? this.accentColor,
    listLayout: listLayout ?? this.listLayout,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    floatingNavBar: floatingNavBar ?? this.floatingNavBar,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    localeCode: identical(localeCode, _unset) ? this.localeCode : localeCode as String?,
    defaultSort: defaultSort ?? this.defaultSort,
    defaultSortDescending: defaultSortDescending ?? this.defaultSortDescending,
    defaultInboxOnly: defaultInboxOnly ?? this.defaultInboxOnly,
    startPage: startPage ?? this.startPage,
    dashboardSections: dashboardSections ?? this.dashboardSections,
    autoSync: autoSync ?? this.autoSync,
    syncIntervalMinutes: syncIntervalMinutes ?? this.syncIntervalMinutes,
    wifiOnly: wifiOnly ?? this.wifiOnly,
    offlineMirror: offlineMirror ?? this.offlineMirror,
    offlineContent: offlineContent ?? this.offlineContent,
    autoOfflineFavorites: autoOfflineFavorites ?? this.autoOfflineFavorites,
    offlineAllDocuments: offlineAllDocuments ?? this.offlineAllDocuments,
    cacheLimitMb: cacheLimitMb ?? this.cacheLimitMb,
    notifyNewDocuments: notifyNewDocuments ?? this.notifyNewDocuments,
    notifyUploads: notifyUploads ?? this.notifyUploads,
    notifySyncErrors: notifySyncErrors ?? this.notifySyncErrors,
    notificationPreview: notificationPreview ?? this.notificationPreview,
    notificationSound: notificationSound ?? this.notificationSound,
    checkIntervalMinutes: checkIntervalMinutes ?? this.checkIntervalMinutes,
    autoUpdateCheck: autoUpdateCheck ?? this.autoUpdateCheck,
    includePrereleases: includePrereleases ?? this.includePrereleases,
    lockEnabled: lockEnabled ?? this.lockEnabled,
    biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
    lockTimeoutSeconds: lockTimeoutSeconds ?? this.lockTimeoutSeconds,
    hideInAppSwitcher: hideInAppSwitcher ?? this.hideInAppSwitcher,
    blockScreenshots: blockScreenshots ?? this.blockScreenshots,
    showInFilePicker: showInFilePicker ?? this.showInFilePicker,
    letterFormat: letterFormat ?? this.letterFormat,
    letterFont: letterFont ?? this.letterFont,
    letterFontSize: letterFontSize ?? this.letterFontSize,
    letterStyle: letterStyle ?? this.letterStyle,
    asnPrefix: asnPrefix ?? this.asnPrefix,
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'dynamicColor': dynamicColor,
    'accentColor': accentColor,
    'listLayout': listLayout.name,
    'reduceMotion': reduceMotion,
    'floatingNavBar': floatingNavBar,
    'onboardingDone': onboardingDone,
    'localeCode': localeCode,
    'defaultSort': defaultSort.name,
    'defaultSortDescending': defaultSortDescending,
    'defaultInboxOnly': defaultInboxOnly,
    'startPage': startPage.name,
    'dashboardSections': dashboardSections.map((e) => e.name).toList(),
    'autoSync': autoSync,
    'syncIntervalMinutes': syncIntervalMinutes,
    'wifiOnly': wifiOnly,
    'offlineMirror': offlineMirror,
    'offlineContent': offlineContent,
    'autoOfflineFavorites': autoOfflineFavorites,
    'offlineAllDocuments': offlineAllDocuments,
    'cacheLimitMb': cacheLimitMb,
    'notifyNewDocuments': notifyNewDocuments,
    'notifyUploads': notifyUploads,
    'notifySyncErrors': notifySyncErrors,
    'notificationPreview': notificationPreview,
    'notificationSound': notificationSound,
    'checkIntervalMinutes': checkIntervalMinutes,
    'autoUpdateCheck': autoUpdateCheck,
    'includePrereleases': includePrereleases,
    'lockEnabled': lockEnabled,
    'biometricsEnabled': biometricsEnabled,
    'lockTimeoutSeconds': lockTimeoutSeconds,
    'hideInAppSwitcher': hideInAppSwitcher,
    'blockScreenshots': blockScreenshots,
    'showInFilePicker': showInFilePicker,
    'letterFormat': letterFormat.name,
    'letterFont': letterFont.name,
    'letterFontSize': letterFontSize,
    'letterStyle': letterStyle.name,
    'asnPrefix': asnPrefix,
  };

  factory AppSettings.fromJson(Map<String, Object?> j) {
    const d = AppSettings();
    T pick<T>(String key, T fallback) {
      final v = j[key];
      return v is T ? v : fallback;
    }

    E pickEnum<E extends Enum>(List<E> values, String key, E fallback) => values.asNameMap()[j[key]] ?? fallback;

    final sections = j['dashboardSections'];
    return AppSettings(
      themeMode: pickEnum(AppThemeMode.values, 'themeMode', d.themeMode),
      dynamicColor: pick('dynamicColor', d.dynamicColor),
      accentColor: pick('accentColor', d.accentColor),
      listLayout: pickEnum(DocumentListLayout.values, 'listLayout', d.listLayout),
      reduceMotion: pick('reduceMotion', d.reduceMotion),
      floatingNavBar: pick('floatingNavBar', d.floatingNavBar),
      onboardingDone: pick('onboardingDone', d.onboardingDone),
      localeCode: j['localeCode'] is String ? j['localeCode']! as String : null,
      defaultSort: pickEnum(SortField.values, 'defaultSort', d.defaultSort),
      defaultSortDescending: pick('defaultSortDescending', d.defaultSortDescending),
      defaultInboxOnly: pick('defaultInboxOnly', d.defaultInboxOnly),
      startPage: pickEnum(StartPage.values, 'startPage', d.startPage),
      dashboardSections: sections is List
          ? sections.map((e) => DashboardSection.values.asNameMap()[e]).whereType<DashboardSection>().toList()
          : d.dashboardSections,
      autoSync: pick('autoSync', d.autoSync),
      syncIntervalMinutes: pick('syncIntervalMinutes', d.syncIntervalMinutes),
      wifiOnly: pick('wifiOnly', d.wifiOnly),
      offlineMirror: pick('offlineMirror', d.offlineMirror),
      offlineContent: pick('offlineContent', d.offlineContent),
      autoOfflineFavorites: pick('autoOfflineFavorites', d.autoOfflineFavorites),
      offlineAllDocuments: pick('offlineAllDocuments', d.offlineAllDocuments),
      cacheLimitMb: pick('cacheLimitMb', d.cacheLimitMb),
      notifyNewDocuments: pick('notifyNewDocuments', d.notifyNewDocuments),
      notifyUploads: pick('notifyUploads', d.notifyUploads),
      notifySyncErrors: pick('notifySyncErrors', d.notifySyncErrors),
      notificationPreview: pick('notificationPreview', d.notificationPreview),
      notificationSound: pick('notificationSound', d.notificationSound),
      checkIntervalMinutes: pick('checkIntervalMinutes', d.checkIntervalMinutes),
      autoUpdateCheck: pick('autoUpdateCheck', d.autoUpdateCheck),
      includePrereleases: pick('includePrereleases', d.includePrereleases),
      lockEnabled: pick('lockEnabled', d.lockEnabled),
      biometricsEnabled: pick('biometricsEnabled', d.biometricsEnabled),
      lockTimeoutSeconds: pick('lockTimeoutSeconds', d.lockTimeoutSeconds),
      hideInAppSwitcher: pick('hideInAppSwitcher', d.hideInAppSwitcher),
      blockScreenshots: pick('blockScreenshots', d.blockScreenshots),
      showInFilePicker: pick('showInFilePicker', d.showInFilePicker),
      letterFormat: pickEnum(LetterFormat.values, 'letterFormat', d.letterFormat),
      letterFont: pickEnum(LetterFont.values, 'letterFont', d.letterFont),
      letterFontSize: pick('letterFontSize', d.letterFontSize),
      letterStyle: pickEnum(LetterStyle.values, 'letterStyle', d.letterStyle),
      asnPrefix: pick('asnPrefix', d.asnPrefix),
    );
  }
}
