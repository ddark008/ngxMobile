import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/sync_controller.dart';
import '../../core/errors/app_exception.dart';
import '../../core/l10n.dart';
import '../../domain/models/sync_models.dart';
import '../../shared/widgets/states.dart';
import '../upload/upload_page.dart';
import 'code_scanner_page.dart';
import 'receipt_import.dart';

/// Scans an ASN sticker on a paper original and opens the matching
/// document – from the local mirror when offline.
Future<void> scanAsnSticker(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final session = ref.read(sessionProvider);
  if (session == null) return;
  final raw = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => CodeScannerPage(
        title: l.scanAsn,
        hint: l.scanAsnHint,
        manualLabel: l.enterAsn,
        manualKeyboard: TextInputType.number,
      ),
    ),
  );
  if (raw == null || !context.mounted) return;
  final asn = parseAsn(raw, prefix: ref.read(settingsProvider).asnPrefix);
  if (asn == null) {
    showSnack(context, l.asnInvalid(raw));
    return;
  }
  try {
    final doc = await session.documents.findByAsn(asn);
    if (!context.mounted) return;
    if (doc != null) {
      await context.push(Routes.document(doc.id));
      return;
    }
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.qr_code_2),
        title: Text(l.asnNotFoundTitle(asn)),
        content: Text(ref.read(isOfflineProvider) ? l.asnNotFoundOffline : l.asnNotFoundMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, 'again'), child: Text(l.scanAgain)),
          FilledButton(onPressed: () => Navigator.pop(context, 'upload'), child: Text(l.asnUploadWith)),
        ],
      ),
    );
    if (!context.mounted) return;
    if (action == 'again') {
      await scanAsnSticker(context, ref);
    } else if (action == 'upload') {
      await context.push(Routes.upload, extra: UploadRequest(asn: asn));
    }
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
  }
}

/// Scans the QR code of a digital receipt, downloads the PDF/image and
/// files it (optionally straight away) with the configured tags.
Future<void> scanReceipt(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final session = ref.read(sessionProvider);
  if (session == null) return;
  final raw = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) =>
          CodeScannerPage(title: l.scanReceipt, hint: l.scanReceiptHint, formats: const [BarcodeFormat.qrCode]),
    ),
  );
  if (raw == null || !context.mounted) return;
  switch (classifyReceiptCode(raw)) {
    case ReceiptCodeKind.tseSignature:
      await _info(context, l.receiptTseTitle, l.receiptTseMessage);
      return;
    case ReceiptCodeKind.other:
      await _info(
        context,
        l.receiptNoLinkTitle,
        l.receiptNoLinkMessage(raw.length > 120 ? '${raw.substring(0, 120)}…' : raw),
      );
      return;
    case ReceiptCodeKind.link:
      break;
  }
  final url = Uri.parse(raw.trim());
  if (!context.mounted) return;
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
            const SizedBox(width: 20),
            Expanded(child: Text(l.receiptDownloading(url.host))),
          ],
        ),
      ),
    ),
  );
  DownloadedReceipt receipt;
  try {
    receipt = await downloadReceipt(url, targetDir: Directory(p.join(ref.read(storageDirProvider).path, 'tmp')));
  } catch (e) {
    navigator.pop();
    if (!context.mounted) return;
    final notFound = e is AppException && e.kind == AppErrorKind.notFound;
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.receipt_long_outlined),
        title: Text(l.receiptDownloadFailed),
        content: Text(notFound ? l.receiptNoDocumentFound : errorMessage(l, e)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.openInBrowser)),
        ],
      ),
    );
    if (open ?? false) await launchUrl(url, mode: LaunchMode.externalApplication);
    return;
  }
  navigator.pop();
  if (!context.mounted) return;
  final options = await ref.read(profileOptionsProvider.future);
  if (!context.mounted) return;
  if (options.receiptAutoUpload) {
    await session.uploads.enqueue(
      receipt.file,
      fileName: receipt.fileName,
      deleteSource: true,
      metadata: UploadMetadata(
        tagIds: options.receiptTagIds,
        documentTypeId: options.receiptDocumentTypeId,
        created: DateTime.now(),
      ),
    );
    ref.read(syncControllerProvider.notifier).schedulePush(delay: Duration.zero);
    if (context.mounted) showSnack(context, l.receiptQueued);
    return;
  }
  await context.push(
    Routes.upload,
    extra: UploadRequest(
      files: [SharedFile(path: receipt.file.path, name: receipt.fileName, temporary: true)],
      tagIds: options.receiptTagIds.toSet(),
      documentTypeId: options.receiptDocumentTypeId,
    ),
  );
}

Future<void> _info(BuildContext context, String title, String message) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    icon: const Icon(Icons.receipt_long_outlined),
    title: Text(title),
    content: Text(message),
    actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.ok))],
  ),
);
