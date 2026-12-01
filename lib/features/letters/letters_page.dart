import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/letter.dart';
import '../../shared/widgets/states.dart';
import 'address_book_page.dart';
import 'letter_editor_page.dart';
import 'letter_templates.dart';

Future<void> openLetterEditor(BuildContext context, {int? letterId, String? templateId}) => Navigator.of(context)
    .push<void>(
      MaterialPageRoute(
        builder: (_) => LetterEditorPage(letterId: letterId, templateId: templateId),
      ),
    );

/// Drafts and filed letters.
class LettersPage extends ConsumerWidget {
  const LettersPage({super.key});

  Future<void> _actions(BuildContext context, WidgetRef ref, Letter letter) async {
    final l = context.l10n;
    final action = await showModalBottomSheet<String>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: Text(l.duplicateLetter),
              onTap: () => Navigator.pop(context, 'copy'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l.delete),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    final repo = ref.read(letterRepositoryProvider);
    switch (action) {
      case 'copy':
        final id = await repo.saveLetter(letter.data.copyWith(date: DateTime.now()));
        if (context.mounted) await openLetterEditor(context, letterId: id);
      case 'delete':
        final ok = await confirm(
          context,
          title: l.deleteLetterTitle,
          message: letter.isFiled ? l.deleteLetterFiledMessage : l.deleteLetterMessage,
          confirmLabel: l.delete,
          destructive: true,
          icon: Icons.delete_outline,
        );
        if (ok) await repo.deleteLetter(letter.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final letters = ref.watch(lettersProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.letters),
        actions: [
          IconButton(
            tooltip: l.addressBook,
            icon: const Icon(Icons.contacts_outlined),
            onPressed: () =>
                Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const AddressBookPage())),
          ),
          IconButton(
            tooltip: l.letterTemplates,
            icon: const Icon(Icons.description_outlined),
            onPressed: () =>
                Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const LetterTemplatesPage())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-letter',
        onPressed: () => openLetterEditor(context),
        icon: const Icon(Icons.edit_outlined),
        label: Text(l.newLetter),
      ),
      body: letters.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorState(error: e),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(icon: Icons.mail_outline, title: l.lettersEmpty, message: l.lettersEmptyHint);
          }
          final drafts = list.where((x) => !x.isFiled).toList();
          final filed = list.where((x) => x.isFiled).toList();
          Widget tile(Letter letter) => ListTile(
            leading: CircleAvatar(child: Icon(letter.isFiled ? Icons.inventory_2_outlined : Icons.edit_note)),
            title: Text(letter.data.subject.trim().isEmpty ? l.untitledLetter : letter.data.subject),
            subtitle: Text(
              [
                if (letter.data.recipient.displayName.isNotEmpty) letter.data.recipient.displayName,
                formatDate(context, letter.isFiled ? letter.filedAt : letter.updatedAt),
              ].join(' · '),
              maxLines: 2,
            ),
            onTap: () => openLetterEditor(context, letterId: letter.id),
            onLongPress: () => _actions(context, ref, letter),
            trailing: IconButton(
              tooltip: l.moreActions,
              icon: const Icon(Icons.more_vert),
              onPressed: () => _actions(context, ref, letter),
            ),
          );
          return ListView(
            padding: EdgeInsets.only(bottom: 96 + MediaQuery.paddingOf(context).bottom),
            children: [
              if (drafts.isNotEmpty) ...[SectionHeader(title: l.letterDrafts), ...drafts.map(tile)],
              if (filed.isNotEmpty) ...[SectionHeader(title: l.lettersFiled), ...filed.map(tile)],
            ],
          );
        },
      ),
    );
  }
}

/// Built-in and own templates. Tapping starts a new letter.
class LetterTemplatesPage extends ConsumerWidget {
  const LetterTemplatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final builtIn = builtInTemplates(letterLanguage(context));
    final custom = ref.watch(customTemplatesProvider).value ?? const <LetterTemplate>[];

    Widget tile(LetterTemplate t) => ListTile(
      leading: Icon(t.builtIn ? Icons.description_outlined : Icons.edit_document),
      title: Text(t.name),
      subtitle: Text(t.subject, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => openLetterEditor(context, templateId: t.id),
      trailing: IconButton(
        tooltip: t.builtIn ? l.duplicateTemplate : l.edit,
        icon: Icon(t.builtIn ? Icons.copy_outlined : Icons.edit_outlined),
        onPressed: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => TemplateEditPage(template: t, copy: t.builtIn),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.letterTemplates)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-template',
        onPressed: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const TemplateEditPage())),
        icon: const Icon(Icons.add),
        label: Text(l.newTemplate),
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: 96 + MediaQuery.paddingOf(context).bottom),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, 0),
            child: Text(l.templateDisclaimer, style: Theme.of(context).textTheme.bodySmall),
          ),
          if (custom.isNotEmpty) ...[SectionHeader(title: l.ownTemplates), ...custom.map(tile)],
          SectionHeader(title: l.defaultTemplates),
          ...builtIn.map(tile),
        ],
      ),
    );
  }
}

/// Creates or edits an own template ([copy]: start from a built-in one).
class TemplateEditPage extends ConsumerStatefulWidget {
  const TemplateEditPage({super.key, this.template, this.copy = false});

  final LetterTemplate? template;
  final bool copy;

  @override
  ConsumerState<TemplateEditPage> createState() => _TemplateEditPageState();
}

class _TemplateEditPageState extends ConsumerState<TemplateEditPage> {
  late final _name = TextEditingController(
    text: widget.template == null ? '' : (widget.copy ? '${widget.template!.name} (2)' : widget.template!.name),
  );
  late final _subject = TextEditingController(text: widget.template?.subject ?? '');
  late final _body = TextEditingController(text: widget.template?.body ?? '');
  late final _enclosures = TextEditingController(text: widget.template?.enclosures ?? '');

  int? get _id => widget.copy ? null : widget.template?.customId;

  @override
  void dispose() {
    for (final c in [_name, _subject, _body, _enclosures]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      showSnack(context, context.l10n.fieldRequired);
      return;
    }
    await ref
        .read(letterRepositoryProvider)
        .saveTemplate(
          id: _id,
          name: _name.text,
          subject: _subject.text,
          body: _body.text,
          enclosures: _enclosures.text,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(letterRepositoryProvider).deleteTemplate(_id!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    InputDecoration deco(String label) => InputDecoration(labelText: label, alignLabelWithHint: true);
    return Scaffold(
      appBar: AppBar(
        title: Text(_id == null ? l.newTemplate : l.editTemplate),
        actions: [
          if (_id != null) IconButton(tooltip: l.delete, icon: const Icon(Icons.delete_outline), onPressed: _delete),
          TextButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Insets.page),
        children: [
          TextField(controller: _name, decoration: deco(l.templateName)),
          const SizedBox(height: Insets.md),
          TextField(controller: _subject, decoration: deco(l.letterSubject)),
          const SizedBox(height: Insets.md),
          TextField(controller: _body, minLines: 10, maxLines: null, decoration: deco(l.letterText)),
          const SizedBox(height: Insets.sm),
          Text(l.templatePlaceholderHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: Insets.md),
          TextField(controller: _enclosures, minLines: 2, maxLines: 5, decoration: deco(l.letterEnclosures)),
        ],
      ),
    );
  }
}
