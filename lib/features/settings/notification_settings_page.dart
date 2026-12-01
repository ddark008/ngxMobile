import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../domain/models/document_filter.dart';
import '../../services/notification_texts.dart';
import '../../shared/widgets/states.dart';
import 'settings_widgets.dart';

final _permissionProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(notificationServiceProvider).permissionGranted(),
);

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  Future<void> _enableNewDocuments(BuildContext context, WidgetRef ref, bool enable) async {
    if (enable) {
      final granted = await ref.read(notificationServiceProvider).requestPermission();
      ref.invalidate(_permissionProvider);
      if (!granted) {
        if (context.mounted) showSnack(context, context.l10n.notificationPermissionDenied);
        return;
      }
      // Start from "now" so existing documents are not reported.
      await ref.read(sessionProvider)?.newDocuments.resetBaseline();
    }
    updateSettings(ref, (s) => s.copyWith(notifyNewDocuments: enable));
  }

  Future<void> _preview(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsProvider);
    final session = ref.read(sessionProvider);
    final service = ref.read(notificationServiceProvider);
    if (!await service.permissionGranted() && !await service.requestPermission()) {
      if (context.mounted) showSnack(context, context.l10n.notificationPermissionDenied);
      return;
    }
    final texts = notificationTextsFor(settings.localeCode);
    final latest = (await session?.documents.queryLocal(const DocumentFilter(), limit: 1))?.firstOrNull;
    await service.showNewDocuments(
      profileId: session?.profileId ?? 0,
      documents: [(latest?.id ?? 0, latest?.title ?? texts.l.notificationPreviewSample)],
      texts: texts.texts,
      preview: settings.notificationPreview,
      sound: settings.notificationSound,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final permission = ref.watch(_permissionProvider).value;

    return SettingsScaffold(
      title: l.notifications,
      children: [
        if (permission == false)
          SettingsGroup(
            tone: SettingsTone.red,
            children: [
              ListTile(
                leading: const SettingsIcon(Icons.notifications_off_outlined),
                title: Text(l.notificationsBlocked),
                subtitle: Text(l.notificationsBlockedSubtitle),
                trailing: TextButton(
                  onPressed: () async {
                    await ref.read(notificationServiceProvider).requestPermission();
                    ref.invalidate(_permissionProvider);
                  },
                  child: Text(l.allow),
                ),
              ),
            ],
          ),
        SettingsGroup(
          tone: SettingsTone.orange,
          children: [
            SwitchListTile(
              secondary: const SettingsIcon(Icons.fiber_new_outlined),
              title: Text(l.notifyNewDocuments),
              subtitle: Text(l.notifyNewDocumentsSubtitle),
              value: s.notifyNewDocuments,
              onChanged: (v) => _enableNewDocuments(context, ref, v),
            ),
            ChoiceTile<int>(
              icon: Icons.schedule,
              title: l.checkInterval,
              enabled: s.notifyNewDocuments,
              value: s.checkIntervalMinutes,
              options: intervalOptions(l),
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(checkIntervalMinutes: v)),
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.preview_outlined),
              title: Text(l.notificationPreview),
              subtitle: Text(l.notificationPreviewSubtitle),
              value: s.notificationPreview,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(notificationPreview: v)),
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.volume_up_outlined),
              title: Text(l.notificationSound),
              value: s.notificationSound,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(notificationSound: v)),
            ),
            SettingsTile(
              icon: Icons.notifications_active_outlined,
              title: l.sendTestNotification,
              chevron: false,
              onTap: () => _preview(context, ref),
            ),
          ],
        ),
        SettingsGroup(
          title: l.more,
          tone: SettingsTone.blue,
          footer: l.notificationLimitations,
          children: [
            SwitchListTile(
              secondary: const SettingsIcon(Icons.cloud_done_outlined),
              title: Text(l.notifyUploads),
              value: s.notifyUploads,
              onChanged: (v) async {
                if (v) await ref.read(notificationServiceProvider).requestPermission();
                updateSettings(ref, (x) => x.copyWith(notifyUploads: v));
              },
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.sync_problem_outlined),
              title: Text(l.notifySyncErrors),
              value: s.notifySyncErrors,
              onChanged: (v) async {
                if (v) await ref.read(notificationServiceProvider).requestPermission();
                updateSettings(ref, (x) => x.copyWith(notifySyncErrors: v));
              },
            ),
          ],
        ),
      ],
    );
  }
}
