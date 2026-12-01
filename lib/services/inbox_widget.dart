import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../core/logging/app_logger.dart';

/// Data of the Android home screen widget (`InboxWidgetProvider.kt`): the
/// number of documents in the inbox plus buttons for scanning and uploading.
///
/// The values are written by the app and by the background sync; the widget
/// only renders them, it never talks to the server itself.
abstract final class InboxWidget {
  static const providerName = 'io.github.ngxmobile.InboxWidgetProvider';

  static const keyCount = 'inbox_count';
  static const keyProfile = 'profile';
  static const keyHidden = 'hidden';
  static const keyUpdated = 'updated';

  /// Overridable in tests.
  @visibleForTesting
  static bool? supportedOverride;

  static bool get supported => supportedOverride ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Stores the inbox state and redraws all placed widgets.
  ///
  /// [inbox] null means "not signed in". With [hidden] (app lock enabled) the
  /// widget does not show the count.
  static Future<void> update({required int? inbox, String? profile, bool hidden = false}) async {
    if (!supported) return;
    try {
      await HomeWidget.saveWidgetData<int>(keyCount, inbox ?? -1);
      await HomeWidget.saveWidgetData<String>(keyProfile, profile);
      await HomeWidget.saveWidgetData<bool>(keyHidden, hidden);
      await HomeWidget.saveWidgetData<int>(keyUpdated, DateTime.now().millisecondsSinceEpoch);
      await HomeWidget.updateWidget(qualifiedAndroidName: providerName);
    } catch (e) {
      AppLogger.warning('Widget', 'Update failed', e);
    }
  }

  /// Whether the launcher can place the widget on request (Android 8+,
  /// supported by most launchers).
  static Future<bool> canPin() async {
    if (!supported) return false;
    try {
      return await HomeWidget.isRequestPinWidgetSupported() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Asks the launcher to place the widget on the home screen.
  static Future<void> pin() async {
    if (!supported) return;
    try {
      await HomeWidget.requestPinWidget(qualifiedAndroidName: providerName);
    } catch (e) {
      AppLogger.warning('Widget', 'Pin request failed', e);
    }
  }
}
