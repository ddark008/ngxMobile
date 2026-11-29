import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../app/sync_controller.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/label.dart';
import '../../domain/models/letter.dart';
import '../../shared/widgets/label_picker.dart';
import '../../shared/widgets/states.dart';
import '../lock/app_lock_controller.dart';
import 'address_book_page.dart';
import 'letter_pdf.dart';
import 'letter_service.dart';
import 'letter_templates.dart';

String letterFormatLabel(AppLocalizations l, LetterFormat f) => switch (f) {
  LetterFormat.din5008B => l.letterFormatDinB,
  LetterFormat.din5008A => l.letterFormatDinA,
  LetterFormat.austria => l.letterFormatAustria,
  LetterFormat.switzerland => l.letterFormatSwitzerland,
  LetterFormat.france => l.letterFormatFrance,
  LetterFormat.uk => l.letterFormatUk,
  LetterFormat.usLetter => l.letterFormatUs,
};

String letterFontLabel(AppLocalizations l, LetterFont f) => switch (f) {
  LetterFont.sans => l.letterFontSans,
  LetterFont.serif => l.letterFontSerif,
};

String letterStyleLabel(AppLocalizations l, LetterStyle s) => switch (s) {
  LetterStyle.modern => l.letterStyleModern,
  LetterStyle.classic => l.letterStyleClassic,
};

/// Language of the printed texts (date, labels, default salutation).
String letterLanguage(BuildContext context) => context.l10n.localeName.startsWith('de') ? 'de' : 'en';

/// Writes or edits a letter. Drafts are saved automatically when leaving.
class LetterEditorPage extends ConsumerStatefulWidget {
  const LetterEditorPage({super.key, this.letterId, this.templateId});

  final int? letterId;

  /// Start a new letter from this template.
  final String? templateId;

  @override
  ConsumerState<LetterEditorPage> createState() => _LetterEditorPageState();
}

class _LetterEditorPageState extends ConsumerState<LetterEditorPage> {
  int? _id;
  LetterData? _data;
  LetterData? _saved;
  bool _filed = false;
  bool _busy = false;

  final _subject = TextEditingController();
  final _body = TextEditingController();
  final _place = TextEditingController();
  final _yourRef = TextEditingController();
  final _yourMessage = TextEditingController();
  final _ourRef = TextEditingController();
  final _salutation = TextEditingController();
  final _closing = TextEditingController();
  final _signature = TextEditingController();
  final _enclosures = TextEditingController();
  final _footer = TextEditingController();

  List<TextEditingController> get _controllers => [
    _subject,
    _body,
    _place,
    _yourRef,
    _yourMessage,
    _ourRef,
    _salutation,
    _closing,
    _signature,
    _enclosures,
    _footer,
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(letterRepositoryProvider);
    LetterData data;
    if (widget.letterId != null) {
      final letter = await repo.letter(widget.letterId!);
      if (letter == null) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      _id = letter.id;
      _filed = letter.isFiled;
      data = letter.data;
    } else {
      final sender = await repo.defaultSender();
      data = newLetter(ref.read(settingsProvider), sender: sender?.address);
      if (sender != null) {
        // Footer from the previous letter of this sender keeps bank details.
        final previous = (await repo.watchLetters().first).firstOrNull;
        if (previous != null && previous.data.sender == sender.address) {
          data = data.copyWith(footer: previous.data.footer);
        }
      }
    }
    if (!mounted) return;
    _fill(data);
    setState(() {
      _data = data;
      _saved = widget.letterId == null ? null : _current;
    });
    if (widget.templateId != null) await _applyTemplate(widget.templateId!, ask: false);
  }

  void _fill(LetterData d) {
    _subject.text = d.subject;
    _body.text = d.body;
    _place.text = d.place;
    _yourRef.text = d.yourReference;
    _yourMessage.text = d.yourMessageDate;
    _ourRef.text = d.ourReference;
    _salutation.text = d.salutationLine;
    _closing.text = d.closing;
    _signature.text = d.signatureName;
    _enclosures.text = d.enclosures;
    _footer.text = d.footer;
  }

  LetterData get _current => _data!.copyWith(
    subject: _subject.text,
    body: _body.text,
    place: _place.text,
    yourReference: _yourRef.text,
    yourMessageDate: _yourMessage.text,
    ourReference: _ourRef.text,
    salutationLine: _salutation.text,
    closing: _closing.text,
    signatureName: _signature.text,
    enclosures: _enclosures.text,
    footer: _footer.text,
  );

  bool get _isBlank {
    final d = _current;
    return d.subject.trim().isEmpty && d.body.trim().isEmpty && d.recipient.isEmpty;
  }

  bool get _dirty =>
      _data != null && !_isBlank && (_saved == null || _saved!.toJson().toString() != _current.toJson().toString());

  Future<int> _save({bool quiet = false}) async {
    final data = _current;
    final id = await ref.read(letterRepositoryProvider).saveLetter(data, id: _id);
    _id = id;
    _saved = data;
    if (!quiet && mounted) showSnack(context, context.l10n.letterSaved);
    return id;
  }

  // --- Templates --------------------------------------------------------------

  List<LetterTemplate> _templates(BuildContext context) => [
    ...builtInTemplates(letterLanguage(context)),
    ...?ref.watch(customTemplatesProvider).value,
  ];

  Future<void> _applyTemplate(String id, {bool ask = true}) async {
    final template = _templates(context).where((t) => t.id == id).firstOrNull;
    if (template == null) return;
    final l = context.l10n;
    if (ask && (_subject.text.trim().isNotEmpty || _body.text.trim().isNotEmpty)) {
      final ok = await confirm(
        context,
        title: l.applyTemplateTitle(template.name),
        message: l.applyTemplateMessage,
        confirmLabel: l.apply,
        icon: Icons.description_outlined,
      );
      if (!ok) return;
    }
    setState(() {
      _subject.text = template.subject;
      _body.text = template.body;
      if (template.enclosures.isNotEmpty) _enclosures.text = template.enclosures;
      _data = _current.copyWith(templateId: template.id);
    });
  }

  // --- Addresses --------------------------------------------------------------

  Future<void> _editAddress({required bool sender}) async {
    final data = _current;
    final result = await Navigator.of(context).push<PostalAddress>(
      MaterialPageRoute(
        builder: (_) => LetterAddressPage(initial: sender ? data.sender : data.recipient, sender: sender),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (sender) {
        _data = _current.copyWith(sender: result);
        if (_signature.text.trim().isEmpty) _signature.text = result.personName;
      } else {
        final labels = ref.read(labelStoreProvider);
        _data = _current.copyWith(
          recipient: result,
          correspondentId: _data!.correspondentId ?? matchCorrespondent(labels, result),
        );
      }
    });
  }

  // --- Formatting -------------------------------------------------------------

  void _wrapSelection(String marker) {
    final sel = _body.selection;
    final text = _body.text;
    if (!sel.isValid) return;
    final selected = sel.textInside(text);
    final replacement = '$marker${selected.isEmpty ? '' : selected}$marker';
    _body.value = TextEditingValue(
      text: sel.textBefore(text) + replacement + sel.textAfter(text),
      selection: selected.isEmpty
          ? TextSelection.collapsed(offset: sel.start + marker.length)
          : TextSelection(baseOffset: sel.start, extentOffset: sel.start + replacement.length),
    );
  }

  void _toggleBullet() {
    final sel = _body.selection;
    final text = _body.text;
    final offset = sel.isValid ? sel.start : text.length;
    final lineStart = text.lastIndexOf('\n', offset == 0 ? 0 : offset - 1) + 1;
    final isBullet = text.startsWith('- ', lineStart);
    final next = isBullet
        ? text.replaceRange(lineStart, lineStart + 2, '')
        : text.replaceRange(lineStart, lineStart, '- ');
    _body.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: (offset + (isBullet ? -2 : 2)).clamp(0, next.length)),
    );
  }

  // --- Actions ----------------------------------------------------------------

  Future<void> _preview() async {
    final data = _current;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => LetterPreviewPage(letter: data, languageCode: letterLanguage(context)),
      ),
    );
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final file = await exportLetter(_current, letterLanguage(context), ref.read(storageDirProvider));
      await ref
          .read(appLockProvider.notifier)
          .withoutLocking(
            () => SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')])),
          );
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _file() async {
    final l = context.l10n;
    final session = ref.read(sessionProvider);
    if (session == null) return;
    final data = _current;
    if (data.sender.isEmpty || data.recipient.isEmpty || data.subject.trim().isEmpty || data.body.trim().isEmpty) {
      showSnack(context, l.letterIncomplete);
      return;
    }
    final ok = await confirm(
      context,
      title: l.fileLetterTitle,
      message: l.fileLetterMessage(session.profile.name),
      confirmLabel: l.fileLetter,
      icon: Icons.archive_outlined,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final id = await _save(quiet: true);
      final options = await ref.read(profileOptionsProvider.future);
      if (!mounted) return;
      final job = await fileLetter(session, data, languageCode: letterLanguage(context), options: options);
      await ref.read(letterRepositoryProvider).markFiled(id, profileId: session.profileId, uploadJobId: job);
      ref.read(syncControllerProvider.notifier).schedulePush(delay: Duration.zero);
      if (!mounted) return;
      _filed = true;
      showSnack(context, ref.read(isOfflineProvider) ? l.letterQueuedOffline : l.letterFiled);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _data!.date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _data = _current.copyWith(date: picked));
  }

  Future<void> _pickCorrespondent() async {
    final result = await pickLabel(context, kind: LabelKind.correspondent, selected: _data!.correspondentId);
    if (result != null) setState(() => _data = _current.copyWith(correspondentId: result.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = _data;
    if (data == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final templates = _templates(context);
    final template = templates.where((t) => t.id == data.templateId).firstOrNull;
    final labels = ref.watch(labelStoreProvider);
    final texts = LetterTexts(letterLanguage(context));

    Widget field(
      TextEditingController c,
      String label, {
      String? hint,
      int? maxLines = 1,
      int? minLines,
      IconData? icon,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        minLines: minLines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon == null ? null : Icon(icon),
          alignLabelWithHint: maxLines != 1,
        ),
      ),
    );

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        // Drafts are never lost: unsaved changes are stored when leaving.
        if (didPop && !_filed && _dirty) unawaited(_save(quiet: true));
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.letterId == null ? l.newLetter : l.editLetter),
          actions: [
            IconButton(
              tooltip: l.preview,
              icon: const Icon(Icons.visibility_outlined),
              onPressed: _busy ? null : _preview,
            ),
            IconButton(tooltip: l.saveDraft, icon: const Icon(Icons.save_outlined), onPressed: _busy ? null : _save),
            IconButton(tooltip: l.share, icon: const Icon(Icons.share_outlined), onPressed: _busy ? null : _share),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, Insets.sm),
            child: FilledButton.icon(
              onPressed: _busy || ref.watch(sessionProvider) == null ? null : _file,
              icon: _busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.archive_outlined),
              label: Text(l.fileLetter),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, Insets.xl),
          children: [
            if (_filed)
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.md),
                child: Card(
                  color: scheme.secondaryContainer,
                  child: ListTile(leading: const Icon(Icons.inventory_2_outlined), title: Text(l.letterAlreadyFiled)),
                ),
              ),
            _AddressCard(
              title: l.letterSender,
              icon: Icons.outbox_outlined,
              lines: formatAddress(data.sender, texts: texts, includeCountry: false),
              emptyText: l.letterSenderEmpty,
              onTap: () => _editAddress(sender: true),
            ),
            const SizedBox(height: Insets.sm),
            _AddressCard(
              title: l.letterRecipient,
              icon: Icons.move_to_inbox_outlined,
              lines: formatAddress(data.recipient, texts: texts, senderCountry: data.sender.country),
              emptyText: l.letterRecipientEmpty,
              onTap: () => _editAddress(sender: false),
            ),
            SectionHeader(title: l.letterContent),
            DropdownButtonFormField<String>(
              initialValue: template?.id,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l.letterTemplate,
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              items: [
                DropdownMenuItem<String>(child: Text(l.noTemplate)),
                for (final t in templates) DropdownMenuItem(value: t.id, child: Text(t.name)),
              ],
              onChanged: (id) {
                if (id == null) {
                  setState(() => _data = _current.copyWith(templateId: null));
                } else {
                  _applyTemplate(id);
                }
              },
            ),
            if (template?.builtIn ?? false)
              Padding(
                padding: const EdgeInsets.only(top: Insets.sm),
                child: Container(
                  padding: const EdgeInsets.all(Insets.md),
                  decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: Radii.all(Radii.md)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.gavel_outlined, size: 18, color: scheme.onTertiaryContainer),
                      const SizedBox(width: Insets.sm),
                      Expanded(
                        child: Text(
                          l.templateDisclaimer,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onTertiaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: Insets.md),
            field(_subject, l.letterSubject, icon: Icons.subject),
            Row(
              children: [
                IconButton(
                  tooltip: l.formatBold,
                  icon: const Icon(Icons.format_bold),
                  onPressed: () => _wrapSelection('**'),
                ),
                IconButton(
                  tooltip: l.formatItalic,
                  icon: const Icon(Icons.format_italic),
                  onPressed: () => _wrapSelection('*'),
                ),
                IconButton(
                  tooltip: l.formatUnderline,
                  icon: const Icon(Icons.format_underline),
                  onPressed: () => _wrapSelection('__'),
                ),
                IconButton(
                  tooltip: l.formatBullet,
                  icon: const Icon(Icons.format_list_bulleted),
                  onPressed: _toggleBullet,
                ),
              ],
            ),
            field(_body, l.letterText, maxLines: null, minLines: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: Insets.md),
              child: Text(l.letterTextHint, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l.letterMoreOptions),
              subtitle: Text(l.letterMoreOptionsSubtitle),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(l.letterDate),
                  subtitle: Text(formatDate(context, data.date ?? DateTime.now())),
                  onTap: _pickDate,
                ),
                field(_place, l.letterPlace),
                field(_yourRef, l.letterYourReference),
                field(_yourMessage, l.letterYourMessage),
                field(_ourRef, l.letterOurReference),
                field(_salutation, l.letterSalutationLine, hint: texts.salutationFor(data.recipient)),
                field(_closing, l.letterClosing, hint: texts.closingFor(data.recipient)),
                field(_signature, l.letterSignatureName, hint: data.sender.personName),
                field(_enclosures, l.letterEnclosures, hint: l.letterEnclosuresHint, maxLines: 5, minLines: 2),
                field(_footer, l.letterFooter, hint: l.letterFooterHint, maxLines: 3, minLines: 1),
              ],
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l.letterLayout),
              subtitle: Text(
                '${letterFormatLabel(l, data.format)} · ${letterFontLabel(l, data.font)} ${data.fontSize} pt · '
                '${letterStyleLabel(l, data.style)}',
              ),
              children: [
                _LayoutFields(
                  value: data,
                  onChanged: (v) => setState(
                    () =>
                        _data = _current.copyWith(format: v.format, font: v.font, fontSize: v.fontSize, style: v.style),
                  ),
                ),
              ],
            ),
            SectionHeader(title: l.letterPaperless),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: Text(l.correspondent),
              subtitle: Text(labels.find(LabelKind.correspondent, data.correspondentId)?.name ?? l.none),
              onTap: _pickCorrespondent,
            ),
            Text(l.letterPaperlessHint, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.title,
    required this.icon,
    required this.lines,
    required this.emptyText,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final List<String> lines;
  final String emptyText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: Radii.all(Radii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 2),
                    Text(lines.isEmpty ? emptyText : lines.join('\n'), style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.edit_outlined, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// Format, style, font and size – used in the editor and the settings.
class _LayoutFields extends StatelessWidget {
  const _LayoutFields({required this.value, required this.onChanged});

  final LetterData value;
  final ValueChanged<LetterData> onChanged;

  @override
  Widget build(BuildContext context) => LetterLayoutFields(
    format: value.format,
    font: value.font,
    fontSize: value.fontSize,
    style: value.style,
    onChanged: (format, font, size, style) =>
        onChanged(value.copyWith(format: format, font: font, fontSize: size, style: style)),
  );
}

class LetterLayoutFields extends StatelessWidget {
  const LetterLayoutFields({
    super.key,
    required this.format,
    required this.font,
    required this.fontSize,
    required this.style,
    required this.onChanged,
  });

  final LetterFormat format;
  final LetterFont font;
  final int fontSize;
  final LetterStyle style;
  final void Function(LetterFormat format, LetterFont font, int size, LetterStyle style) onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<LetterFormat>(
          initialValue: format,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.letterFormat, prefixIcon: const Icon(Icons.article_outlined)),
          items: [
            for (final f in LetterFormat.values) DropdownMenuItem(value: f, child: Text(letterFormatLabel(l, f))),
          ],
          onChanged: (v) => onChanged(v ?? format, font, fontSize, style),
        ),
        const SizedBox(height: Insets.md),
        SegmentedButton<LetterStyle>(
          segments: [for (final s in LetterStyle.values) ButtonSegment(value: s, label: Text(letterStyleLabel(l, s)))],
          selected: {style},
          onSelectionChanged: (v) => onChanged(format, font, fontSize, v.first),
        ),
        const SizedBox(height: Insets.md),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<LetterFont>(
                initialValue: font,
                decoration: InputDecoration(labelText: l.letterFont),
                items: [
                  for (final f in LetterFont.values) DropdownMenuItem(value: f, child: Text(letterFontLabel(l, f))),
                ],
                onChanged: (v) => onChanged(format, v ?? font, fontSize, style),
              ),
            ),
            const SizedBox(width: Insets.md),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int>(
                initialValue: fontSize,
                decoration: InputDecoration(labelText: l.letterFontSize),
                items: [
                  for (final s in const [10, 11, 12]) DropdownMenuItem(value: s, child: Text('$s pt')),
                ],
                onChanged: (v) => onChanged(format, font, v ?? fontSize, style),
              ),
            ),
          ],
        ),
        const SizedBox(height: Insets.md),
      ],
    );
  }
}

/// Shows the rendered PDF.
class LetterPreviewPage extends StatelessWidget {
  const LetterPreviewPage({super.key, required this.letter, required this.languageCode});

  final LetterData letter;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.preview)),
      body: FutureBuilder(
        future: buildLetterPdf(letter, languageCode),
        builder: (context, snapshot) {
          if (snapshot.hasError) return ErrorState(error: snapshot.error!);
          final bytes = snapshot.data;
          if (bytes == null) return const Center(child: CircularProgressIndicator());
          return PdfViewer.data(bytes, sourceName: letterFileName(letter));
        },
      ),
    );
  }
}
