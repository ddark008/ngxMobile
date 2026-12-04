import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/document_filter.dart';
import '../../services/inbox_widget.dart';
import '../documents/filter_bar.dart';
import 'settings_widgets.dart';

String dashboardSectionLabel(AppLocalizations l, DashboardSection s) => switch (s) {
  DashboardSection.overview => l.sectionOverview,
  DashboardSection.quickActions => l.sectionQuickActions,
  DashboardSection.inbox => l.inbox,
  DashboardSection.recentlyAdded => l.recentlyAdded,
  DashboardSection.recentlyOpened => l.recentlyOpened,
  DashboardSection.favorites => l.navFavorites,
  DashboardSection.savedSearches => l.savedSearches,
};

final _canPinWidgetProvider = FutureProvider.autoDispose<bool>((ref) => InboxWidget.canPin());

class GeneralSettingsPage extends ConsumerWidget {
  const GeneralSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    return SettingsScaffold(
      title: l.general,
      children: [
        SettingsGroup(
          tone: SettingsTone.neutral,
          children: [
            ChoiceTile<String?>(
              icon: Icons.language,
              title: l.language,
              value: s.localeCode,
              options: [(null, l.systemLanguage), ('de', 'Deutsch'), ('en', 'English'), ('ru', 'Русский')],
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(localeCode: v)),
            ),
            ChoiceTile<StartPage>(
              icon: Icons.home_outlined,
              title: l.startPage,
              value: s.startPage,
              options: [
                (StartPage.dashboard, l.navHome),
                (StartPage.documents, l.navDocuments),
                (StartPage.search, l.navSearch),
                (StartPage.favorites, l.navFavorites),
              ],
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(startPage: v)),
            ),
          ],
        ),
        if (defaultTargetPlatform == TargetPlatform.android)
          SettingsGroup(
            title: l.integration,
            tone: SettingsTone.teal,
            children: [
              SwitchListTile(
                secondary: const SettingsIcon(Icons.folder_open_outlined),
                title: Text(l.showInFilePicker),
                subtitle: Text(
                  s.lockEnabled
                      ? '${l.showInFilePickerSubtitle} ${l.showInFilePickerLockHint}'
                      : l.showInFilePickerSubtitle,
                ),
                value: s.showInFilePicker,
                onChanged: (v) => updateSettings(ref, (x) => x.copyWith(showInFilePicker: v)),
              ),
              if (ref.watch(_canPinWidgetProvider).value ?? false)
                SettingsTile(
                  icon: Icons.widgets_outlined,
                  title: l.addHomeWidget,
                  subtitle: l.addHomeWidgetSubtitle,
                  chevron: false,
                  onTap: InboxWidget.pin,
                ),
            ],
          ),
        SettingsGroup(
          title: l.documentList,
          tone: SettingsTone.blue,
          children: [
            ChoiceTile<SortField>(
              icon: Icons.sort,
              title: l.defaultSort,
              value: s.defaultSort,
              options: [for (final f in SortField.values.where((f) => f != SortField.score)) (f, sortFieldLabel(l, f))],
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(defaultSort: v)),
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.swap_vert),
              title: Text(l.sortDescending),
              value: s.defaultSortDescending,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(defaultSortDescending: v)),
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.inbox_outlined),
              title: Text(l.defaultInboxOnly),
              subtitle: Text(l.defaultInboxOnlySubtitle),
              value: s.defaultInboxOnly,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(defaultInboxOnly: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l.dashboard,
          footer: l.dashboardSectionsHint,
          children: [_DashboardSections(sections: s.dashboardSections)],
        ),
      ],
    );
  }
}

/// Reorderable list with visibility toggles for the dashboard sections.
class _DashboardSections extends ConsumerWidget {
  const _DashboardSections({required this.sections});

  final List<DashboardSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hidden = DashboardSection.values.where((s) => !sections.contains(s)).toList();
    final all = [...sections, ...hidden];
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      onReorderItem: (oldIndex, newIndex) {
        if (oldIndex >= sections.length) return;
        final list = [...sections];
        final item = list.removeAt(oldIndex);
        list.insert(newIndex.clamp(0, list.length), item);
        updateSettings(ref, (x) => x.copyWith(dashboardSections: list));
      },
      children: [
        for (final (i, section) in all.indexed)
          CheckboxListTile(
            key: ValueKey(section),
            value: sections.contains(section),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(dashboardSectionLabel(l, section)),
            secondary: i < sections.length
                ? ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle))
                : null,
            onChanged: (v) {
              final list = v! ? [...sections, section] : sections.where((s) => s != section).toList();
              updateSettings(ref, (x) => x.copyWith(dashboardSections: list));
            },
          ),
      ],
    );
  }
}
