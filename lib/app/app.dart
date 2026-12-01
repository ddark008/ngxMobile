import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_handler/share_handler.dart';

import '../core/l10n.dart';
import '../core/logging/app_logger.dart';
import '../core/theme/app_theme.dart';
import '../domain/models/app_settings.dart';
import '../features/lock/app_lock_controller.dart';
import '../features/lock/lock_screen.dart';
import '../features/settings/update_controller.dart';
import '../features/upload/upload_page.dart';
import '../services/app_lock_service.dart';
import '../services/background_service.dart';
import '../services/documents_provider_host.dart';
import '../services/inbox_widget.dart';
import '../services/platform_integration.dart';
import 'providers.dart';
import 'router.dart';
import 'sync_controller.dart';

class NgxMobileApp extends ConsumerStatefulWidget {
  const NgxMobileApp({super.key, this.launchPayload});

  /// Payload of the notification that started the app.
  final String? launchPayload;

  @override
  ConsumerState<NgxMobileApp> createState() => _NgxMobileAppState();
}

class _NgxMobileAppState extends ConsumerState<NgxMobileApp> {
  late final AppLifecycleListener _lifecycle;
  bool _obscured = false;
  StreamSubscription<SharedMedia>? _shareSub;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () => _setObscured(true),
      onHide: () {
        _setObscured(true);
        ref.read(appLockProvider.notifier).onBackgrounded();
        // The file-picker grace period starts when the unlocked app is left.
        unawaited(PlatformIntegration.reportLockState(locked: ref.read(appLockProvider)));
      },
      onResume: () {
        ref.read(appLockProvider.notifier).onResumed();
        _setObscured(false);
        ref.read(syncControllerProvider.notifier).schedulePush(delay: const Duration(seconds: 1));
      },
    );
    unawaited(ref.read(notificationServiceProvider).initialize(onTap: _openPayload));
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstFrame());
  }

  Future<void> _afterFirstFrame() async {
    final settings = ref.read(settingsProvider);
    await AppLockService.applyWindowSecurity(
      blockScreenshots: settings.blockScreenshots,
      hidePreview: settings.hideInAppSwitcher,
    );
    unawaited(BackgroundScheduler.configure(settings));
    unawaited(_configureFilePicker());
    unawaited(PlatformIntegration.reportLockState(locked: ref.read(appLockProvider)));
    // Keep the foreground sync controller alive for the app lifetime.
    ref.read(syncControllerProvider);
    if (widget.launchPayload != null) unawaited(_openPayload(widget.launchPayload!));
    unawaited(ref.read(updateControllerProvider.notifier).autoCheck());
    _listenForSharedFiles();
  }

  /// Hands roots and lock settings to the Android documents provider.
  Future<void> _configureFilePicker() async {
    if (!PlatformIntegration.isAndroid) return;
    final profiles = await ref.read(profileRepositoryProvider).all();
    await PlatformIntegration.configureFilePicker(filePickerConfig(ref.read(settingsProvider), profiles));
  }

  void _listenForSharedFiles() {
    if (!ref.read(shareIntakeEnabledProvider) ||
        kIsWeb ||
        !(defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      return;
    }
    final handler = ShareHandlerPlatform.instance;
    unawaited(
      handler.getInitialSharedMedia().then(_onShared).catchError((Object e) {
        AppLogger.warning('Share', 'Initial share failed', e);
      }),
    );
    _shareSub = handler.sharedMediaStream.listen(
      _onShared,
      onError: (Object e) => AppLogger.warning('Share', 'Share stream failed', e),
    );
  }

  void _onShared(SharedMedia? media) {
    final files = [
      for (final a in media?.attachments ?? const <SharedAttachment?>[])
        if (a != null) SharedFile(path: a.path),
    ];
    if (files.isEmpty || ref.read(sessionProvider) == null) return;
    ref.read(routerProvider).push(Routes.upload, extra: files);
  }

  void _setObscured(bool value) {
    if (_obscured == value) return;
    if (value && !ref.read(settingsProvider).hideInAppSwitcher) return;
    setState(() => _obscured = value);
  }

  Future<void> _openPayload(String payload) async {
    final router = ref.read(routerProvider);
    final parts = payload.split(':');
    switch (parts.first) {
      case 'doc' when parts.length == 3:
        final profileId = int.tryParse(parts[1]);
        final docId = int.tryParse(parts[2]);
        if (profileId == null || docId == null) return;
        final session = ref.read(sessionProvider);
        if (session?.profileId != profileId) {
          final profile = await ref.read(profileRepositoryProvider).byId(profileId);
          if (profile == null) return;
          await ref.read(sessionProvider.notifier).activate(profile);
        }
        unawaited(router.push(Routes.document(docId)));
      case 'uploads':
        unawaited(router.push(Routes.uploads));
      case 'sync':
        unawaited(router.push(Routes.sync));
      case 'update':
        unawaited(router.push(Routes.settingsPage('about')));
      case 'documents':
        router.go(Routes.documents);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _shareSub?.cancel();
    super.dispose();
  }

  void _updateInboxWidget() {
    final session = ref.read(sessionProvider);
    if (session == null) {
      unawaited(InboxWidget.update(inbox: null));
      return;
    }
    // Offline: keep the last known count instead of clearing it.
    final stats = ref.read(statisticsProvider).value;
    if (stats == null) return;
    unawaited(
      InboxWidget.update(
        // Servers without an inbox tag report no inbox count.
        inbox: stats.documentsInbox ?? 0,
        profile: session.profile.name,
        hidden: ref.read(settingsProvider).lockEnabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    final locked = ref.watch(appLockProvider);

    ref.listen(settingsProvider, (previous, next) {
      if (previous == null) return;
      if (previous.blockScreenshots != next.blockScreenshots || previous.hideInAppSwitcher != next.hideInAppSwitcher) {
        AppLockService.applyWindowSecurity(
          blockScreenshots: next.blockScreenshots,
          hidePreview: next.hideInAppSwitcher,
        );
      }
      if (previous.autoSync != next.autoSync ||
          previous.syncIntervalMinutes != next.syncIntervalMinutes ||
          previous.notifyNewDocuments != next.notifyNewDocuments ||
          previous.checkIntervalMinutes != next.checkIntervalMinutes ||
          previous.wifiOnly != next.wifiOnly) {
        BackgroundScheduler.configure(next);
      }
      if (previous.showInFilePicker != next.showInFilePicker ||
          previous.lockEnabled != next.lockEnabled ||
          previous.lockTimeoutSeconds != next.lockTimeoutSeconds ||
          previous.localeCode != next.localeCode) {
        _configureFilePicker();
      }
    });
    ref.listen(appLockProvider, (_, locked) => PlatformIntegration.reportLockState(locked: locked));
    // Home screen widget: keeps the statistics alive while the app runs and
    // refreshes them after every sync.
    ref.listen(statisticsProvider, (_, next) => _updateInboxWidget());
    ref.listen(syncControllerProvider.select((s) => s.lastSuccess), (_, _) => ref.invalidate(statisticsProvider));
    ref.listen(settingsProvider.select((s) => s.lockEnabled), (_, _) => _updateInboxWidget());
    ref.listen(sessionProvider, (_, session) {
      if (session == null) _updateInboxWidget();
    });
    ref.listen(profilesProvider, (_, _) => _configureFilePicker());

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final seed = Color(settings.accentColor);
        final useDynamic = settings.dynamicColor && lightDynamic != null && darkDynamic != null;
        final lightScheme = useDynamic ? lightDynamic.harmonized() : AppTheme.schemeFromSeed(seed, Brightness.light);
        final darkScheme = useDynamic ? darkDynamic.harmonized() : AppTheme.schemeFromSeed(seed, Brightness.dark);
        return MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          theme: AppTheme.light(lightScheme, reduceMotion: settings.reduceMotion),
          darkTheme: AppTheme.dark(darkScheme, reduceMotion: settings.reduceMotion),
          themeMode: switch (settings.themeMode) {
            AppThemeMode.system => ThemeMode.system,
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
          },
          themeAnimationDuration: settings.reduceMotion ? Duration.zero : const Duration(milliseconds: 250),
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: settings.reduceMotion ? media.copyWith(disableAnimations: true) : media,
              child: Stack(
                children: [
                  ?child,
                  if (locked) const Positioned.fill(child: LockScreen()),
                  if (_obscured && !locked) const Positioned.fill(child: _PrivacyCover()),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Covers the content in the app switcher (iOS) and while system dialogs
/// are shown, so document contents are not exposed.
class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surface,
      child: Center(child: Icon(Icons.shield_outlined, size: 56, color: scheme.primary)),
    );
  }
}
