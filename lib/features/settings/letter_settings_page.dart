import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/label.dart';
import '../../domain/models/profile_options.dart';
import '../../shared/widgets/label_picker.dart';
import '../letters/address_book_page.dart';
import '../letters/letter_editor_page.dart';
import '../letters/letters_page.dart';
import 'settings_widgets.dart';

/// Tiles for a document type and tags of the active server.
List<Widget> filingTiles({
  required int? typeId,
  required List<int> tagIds,
  required ValueChanged<int?> onType,
  required ValueChanged<List<int>> onTags,
}) => [
  Consumer(
    builder: (context, ref, _) => SettingsTile(
      icon: Icons.category_outlined,
      title: context.l10n.documentType,
      value: ref.watch(labelStoreProvider).find(LabelKind.documentType, typeId)?.name ?? context.l10n.none,
      onTap: () async {
        final result = await pickLabel(context, kind: LabelKind.documentType, selected: typeId);
        if (result != null) onType(result.id);
      },
    ),
  ),
  Consumer(
    builder: (context, ref, _) {
      final labels = ref.watch(labelStoreProvider);
      final names = [for (final id in tagIds) labels.find(LabelKind.tag, id)?.name ?? '#$id'];
      return SettingsTile(
        icon: Icons.sell_outlined,
        title: context.l10n.tags,
        subtitle: names.isEmpty ? context.l10n.none : names.join(', '),
        onTap: () async {
          final result = await pickLabels(context, kind: LabelKind.tag, selected: tagIds.toSet());
          if (result != null) onTags(result.toList());
        },
      );
    },
  ),
];

/// Settings → Letters.
class LetterSettingsPage extends ConsumerWidget {
  const LetterSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final session = ref.watch(sessionProvider);
    final options = ref.watch(profileOptionsProvider).value ?? const ProfileOptions();
    void change(ProfileOptions Function(ProfileOptions o) update) =>
        ref.read(profileOptionsProvider.notifier).change(update);

    return SettingsScaffold(
      title: l.letters,
      children: [
        SettingsGroup(
          title: l.letterDefaults,
          tone: SettingsTone.pink,
          footer: l.letterDefaultsHint,
          children: [
            Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: LetterLayoutFields(
                format: s.letterFormat,
                font: s.letterFont,
                fontSize: s.letterFontSize,
                style: s.letterStyle,
                onChanged: (format, font, size, style) => updateSettings(
                  ref,
                  (x) => x.copyWith(letterFormat: format, letterFont: font, letterFontSize: size, letterStyle: style),
                ),
              ),
            ),
          ],
        ),
        if (session != null)
          SettingsGroup(
            title: l.letterFiling(session.profile.name),
            tone: SettingsTone.blue,
            children: [
              ...filingTiles(
                typeId: options.letterDocumentTypeId,
                tagIds: options.letterTagIds,
                onType: (id) => change((o) => o.copyWith(letterDocumentTypeId: id)),
                onTags: (ids) => change((o) => o.copyWith(letterTagIds: ids)),
              ),
              SwitchListTile(
                secondary: const SettingsIcon(Icons.inbox_outlined),
                title: Text(l.lettersToInbox),
                subtitle: Text(l.lettersToInboxSubtitle),
                value: options.letterInbox,
                onChanged: (v) => change((o) => o.copyWith(letterInbox: v)),
              ),
            ],
          ),
        SettingsGroup(
          title: l.more,
          tone: SettingsTone.violet,
          children: [
            SettingsTile(
              icon: Icons.description_outlined,
              title: l.letterTemplates,
              subtitle: l.letterTemplatesSubtitle,
              onTap: () =>
                  Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const LetterTemplatesPage())),
            ),
            SettingsTile(
              icon: Icons.contacts_outlined,
              title: l.addressBook,
              subtitle: l.addressBookSubtitle,
              onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const AddressBookPage())),
            ),
          ],
        ),
      ],
    );
  }
}

/// Settings → Receipts & ASN.
class ScannerSettingsPage extends ConsumerStatefulWidget {
  const ScannerSettingsPage({super.key});

  @override
  ConsumerState<ScannerSettingsPage> createState() => _ScannerSettingsPageState();
}

class _ScannerSettingsPageState extends ConsumerState<ScannerSettingsPage> {
  late final _prefix = TextEditingController(text: ref.read(settingsProvider).asnPrefix);

  @override
  void dispose() {
    _prefix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final options = ref.watch(profileOptionsProvider).value ?? const ProfileOptions();
    void change(ProfileOptions Function(ProfileOptions o) update) =>
        ref.read(profileOptionsProvider.notifier).change(update);
    return SettingsScaffold(
      title: l.receiptsAndAsn,
      children: [
        if (session != null)
          SettingsGroup(
            title: l.receiptFiling(session.profile.name),
            tone: SettingsTone.teal,
            children: [
              ...filingTiles(
                typeId: options.receiptDocumentTypeId,
                tagIds: options.receiptTagIds,
                onType: (id) => change((o) => o.copyWith(receiptDocumentTypeId: id)),
                onTags: (ids) => change((o) => o.copyWith(receiptTagIds: ids)),
              ),
              SwitchListTile(
                secondary: const SettingsIcon(Icons.bolt_outlined),
                title: Text(l.receiptAutoUpload),
                subtitle: Text(l.receiptAutoUploadSubtitle),
                value: options.receiptAutoUpload,
                onChanged: (v) => change((o) => o.copyWith(receiptAutoUpload: v)),
              ),
            ],
          ),
        SettingsGroup(
          title: l.asnStickers,
          children: [
            Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: TextField(
                controller: _prefix,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l.asnPrefix, helperText: l.asnPrefixHint, helperMaxLines: 3),
                onChanged: (v) => updateSettings(ref, (x) => x.copyWith(asnPrefix: v.trim())),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
