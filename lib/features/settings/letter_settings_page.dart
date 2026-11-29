import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/label.dart';
import '../../domain/models/profile_options.dart';
import '../../shared/widgets/label_picker.dart';
import '../../shared/widgets/states.dart';
import '../letters/address_book_page.dart';
import '../letters/letter_editor_page.dart';
import '../letters/letters_page.dart';
import 'settings_widgets.dart';

/// Tiles for a document type and tags of the active server.
class _FilingTiles extends ConsumerWidget {
  const _FilingTiles({
    required this.typeId,
    required this.tagIds,
    required this.onType,
    required this.onTags,
  });

  final int? typeId;
  final List<int> tagIds;
  final ValueChanged<int?> onType;
  final ValueChanged<List<int>> onTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final labels = ref.watch(labelStoreProvider);
    final tagNames = [for (final id in tagIds) labels.find(LabelKind.tag, id)?.name ?? '#$id'];
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.category_outlined),
          title: Text(l.documentType),
          subtitle: Text(labels.find(LabelKind.documentType, typeId)?.name ?? l.none),
          onTap: () async {
            final result = await pickLabel(context, kind: LabelKind.documentType, selected: typeId);
            if (result != null) onType(result.id);
          },
        ),
        ListTile(
          leading: const Icon(Icons.sell_outlined),
          title: Text(l.tags),
          subtitle: Text(tagNames.isEmpty ? l.none : tagNames.join(', ')),
          onTap: () async {
            final result = await pickLabels(context, kind: LabelKind.tag, selected: tagIds.toSet());
            if (result != null) onTags(result.toList());
          },
        ),
      ],
    );
  }
}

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
        SectionHeader(title: l.letterDefaults),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.page),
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.page),
          child: Text(l.letterDefaultsHint, style: Theme.of(context).textTheme.bodySmall),
        ),
        if (session != null) ...[
          SectionHeader(title: l.letterFiling(session.profile.name)),
          _FilingTiles(
            typeId: options.letterDocumentTypeId,
            tagIds: options.letterTagIds,
            onType: (id) => change((o) => o.copyWith(letterDocumentTypeId: id)),
            onTags: (ids) => change((o) => o.copyWith(letterTagIds: ids)),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.inbox_outlined),
            title: Text(l.lettersToInbox),
            subtitle: Text(l.lettersToInboxSubtitle),
            value: options.letterInbox,
            onChanged: (v) => change((o) => o.copyWith(letterInbox: v)),
          ),
        ],
        SectionHeader(title: l.more),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: Text(l.letterTemplates),
          subtitle: Text(l.letterTemplatesSubtitle),
          onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const LetterTemplatesPage())),
        ),
        ListTile(
          leading: const Icon(Icons.contacts_outlined),
          title: Text(l.addressBook),
          subtitle: Text(l.addressBookSubtitle),
          onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const AddressBookPage())),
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
        if (session != null) ...[
          SectionHeader(title: l.receiptFiling(session.profile.name)),
          _FilingTiles(
            typeId: options.receiptDocumentTypeId,
            tagIds: options.receiptTagIds,
            onType: (id) => change((o) => o.copyWith(receiptDocumentTypeId: id)),
            onTags: (ids) => change((o) => o.copyWith(receiptTagIds: ids)),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.bolt_outlined),
            title: Text(l.receiptAutoUpload),
            subtitle: Text(l.receiptAutoUploadSubtitle),
            value: options.receiptAutoUpload,
            onChanged: (v) => change((o) => o.copyWith(receiptAutoUpload: v)),
          ),
        ],
        SectionHeader(title: l.asnStickers),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.page),
          child: TextField(
            controller: _prefix,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l.asnPrefix, helperText: l.asnPrefixHint, helperMaxLines: 3),
            onChanged: (v) => updateSettings(ref, (x) => x.copyWith(asnPrefix: v.trim())),
          ),
        ),
      ],
    );
  }
}
