import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/expressive_list.dart';
import '../letters/letter_editor_page.dart';
import '../scan/scan_actions.dart';
import 'upload_actions.dart';

/// Ways to add a document, opened by the "+" button on the dashboard.
enum AddDocumentAction { scan, receipt, file, letter }

/// Shows the "Add document" sheet and runs the chosen action with the
/// caller's [context] (the sheet is closed first).
Future<void> showAddDocumentSheet(BuildContext context, WidgetRef ref) async {
  final action = await showModalBottomSheet<AddDocumentAction>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    // Above the (floating) navigation bar.
    useRootNavigator: true,
    builder: (_) => const AddDocumentSheet(),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case AddDocumentAction.scan:
      await scanAndUpload(context, ref);
    case AddDocumentAction.receipt:
      await scanReceipt(context, ref);
    case AddDocumentAction.file:
      await context.push(Routes.upload);
    case AddDocumentAction.letter:
      // Above the navigation bar, like the other full-screen editors.
      await Navigator.of(
        context,
        rootNavigator: true,
      ).push<void>(MaterialPageRoute(builder: (_) => const LetterEditorPage()));
  }
}

class AddDocumentSheet extends StatelessWidget {
  const AddDocumentSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    void choose(AddDocumentAction a) => Navigator.pop(context, a);
    final card = scheme.surfaceContainerHigh;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.addDocument, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: Insets.xs),
                  Text(
                    l.addDocumentSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            SettingsGroup(
              color: card,
              children: [
                SettingsTile(
                  icon: Icons.document_scanner_outlined,
                  tone: SettingsTone.blue,
                  title: l.addScanner,
                  subtitle: l.addScannerSubtitle,
                  chevron: false,
                  onTap: () => choose(AddDocumentAction.scan),
                ),
                SettingsTile(
                  icon: Icons.qr_code_scanner,
                  tone: SettingsTone.teal,
                  title: l.scanReceipt,
                  subtitle: l.addReceiptSubtitle,
                  chevron: false,
                  onTap: () => choose(AddDocumentAction.receipt),
                ),
                SettingsTile(
                  icon: Icons.upload_file_outlined,
                  tone: SettingsTone.green,
                  title: l.addFile,
                  subtitle: l.addFileSubtitle,
                  chevron: false,
                  onTap: () => choose(AddDocumentAction.file),
                ),
              ],
            ),
            SettingsGroup(
              color: card,
              children: [
                SettingsTile(
                  icon: Icons.edit_note,
                  tone: SettingsTone.pink,
                  title: l.writeLetter,
                  subtitle: l.writeLetterSubtitle,
                  chevron: false,
                  onTap: () => choose(AddDocumentAction.letter),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
