import 'dart:io';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../../shared/widgets/states.dart';
import '../lock/app_lock_controller.dart';
import 'upload_page.dart';

/// Opens the system document scanner (ML Kit on Android, VisionKit on iOS),
/// which returns a multi-page PDF with edge detection and perspective
/// correction. Paperless-ngx performs OCR on the server.
Future<SharedFile?> scanDocument(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  try {
    final result = await ref
        .read(appLockProvider.notifier)
        .withoutLocking(() => CunningDocumentScanner.scanDocuments(output: ScanOutput.pdf));
    final pdf = result?.pdf;
    if (pdf == null) return null;
    final name = 'Scan ${DateFormat('yyyy-MM-dd HH-mm').format(DateTime.now())}.pdf';
    return SharedFile(path: pdf, name: name, temporary: true);
  } on PlatformException catch (e) {
    AppLogger.warning('Scanner', 'Scanner unavailable', e.message);
    if (context.mounted) showSnack(context, l.scannerUnavailable);
  } on MissingPluginException {
    if (context.mounted) showSnack(context, l.scannerUnavailable);
  }
  return null;
}

/// Scans and opens the upload page with the result.
Future<void> scanAndUpload(BuildContext context, WidgetRef ref) async {
  final file = await scanDocument(context, ref);
  if (file == null || !context.mounted) return;
  await context.push(Routes.upload, extra: [file]);
}

/// Picks documents via the system file picker. Content URIs are copied to a
/// staging file because their access grant may expire.
Future<List<SharedFile>> pickDocumentFiles(WidgetRef ref) async {
  final files = await ref.read(appLockProvider.notifier).withoutLocking(() => FilePicker.pickFiles(type: FileType.any));
  final session = ref.read(sessionProvider);
  if (session == null) return const [];
  final result = <SharedFile>[];
  for (final f in files) {
    final path = f.path;
    if (path != null && File(path).existsSync()) {
      result.add(SharedFile(path: path, name: f.name));
      continue;
    }
    final staging = session.uploads.stagingFile(f.name);
    final sink = staging.openWrite();
    await sink.addStream(f.readAsByteStream());
    await sink.close();
    result.add(SharedFile(path: staging.path, name: f.name, temporary: true));
  }
  return result;
}

Future<List<SharedFile>> pickImages(WidgetRef ref) async {
  final images = await ref.read(appLockProvider.notifier).withoutLocking(() => ImagePicker().pickMultiImage());
  return [for (final i in images) SharedFile(path: i.path, name: p.basename(i.path), temporary: true)];
}

Future<SharedFile?> takePhoto(WidgetRef ref) async {
  final image = await ref
      .read(appLockProvider.notifier)
      .withoutLocking(() => ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 90));
  if (image == null) return null;
  final name = 'Photo ${DateFormat('yyyy-MM-dd HH-mm').format(DateTime.now())}${p.extension(image.path)}';
  return SharedFile(path: image.path, name: name, temporary: true);
}
