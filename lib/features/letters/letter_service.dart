import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../domain/models/app_settings.dart';
import '../../domain/models/label.dart';
import '../../domain/models/letter.dart';
import '../../domain/models/profile_options.dart';
import '../../domain/models/sync_models.dart';
import '../../services/profile_session.dart';
import 'letter_pdf.dart';

final Map<LetterFont, Future<LetterFonts>> _fontCache = {};

/// The bundled fonts (loaded once).
Future<LetterFonts> loadLetterFonts(LetterFont font) => _fontCache[font] ??= Future(() async {
  final data = [for (final path in letterFontAssets(font)) await rootBundle.load(path)];
  return LetterFonts.fromBytes(data);
});

Future<Uint8List> buildLetterPdf(LetterData letter, String languageCode) async =>
    renderLetterPdf(letter, fonts: await loadLetterFonts(letter.font), languageCode: languageCode);

/// A new letter with the user's defaults and own sender address.
LetterData newLetter(AppSettings settings, {PostalAddress? sender}) => LetterData(
  format: settings.letterFormat,
  font: settings.letterFont,
  fontSize: settings.letterFontSize,
  style: settings.letterStyle,
  sender: sender ?? PostalAddress(country: defaultCountryFor(settings.letterFormat)),
  date: DateTime.now(),
  signatureName: sender?.personName ?? '',
);

/// File name for the PDF: "2026-11-29 Kündigung Stadtwerke.pdf".
String letterFileName(LetterData letter) {
  final d = letter.date ?? DateTime.now();
  final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final subject = letter.subject.trim().isEmpty ? 'Brief' : letter.subject.trim();
  final safe = '$date $subject'.replaceAll(RegExp(r'[\\/:*?"<>|\n]'), ' ').replaceAll(RegExp(r'\s+'), ' ');
  return '${safe.length > 80 ? safe.substring(0, 80).trim() : safe}.pdf';
}

/// The correspondent matching the recipient (company, otherwise the name),
/// compared case-insensitively.
int? matchCorrespondent(LabelStore labels, PostalAddress recipient) {
  final candidates = [
    recipient.company,
    '${recipient.firstName} ${recipient.lastName}',
    recipient.lastName,
  ].map((s) => s.trim().toLowerCase()).where((s) => s.isNotEmpty);
  for (final candidate in candidates) {
    for (final label in labels.correspondents.values) {
      if (label.name.trim().toLowerCase() == candidate) return label.id;
    }
  }
  return null;
}

/// Renders the letter and queues it for upload to Paperless-ngx with title,
/// date, correspondent, document type and tags. Returns the upload job id.
Future<int> fileLetter(
  ProfileSession session,
  LetterData letter, {
  required String languageCode,
  required ProfileOptions options,
}) async {
  final bytes = await buildLetterPdf(letter, languageCode);
  final name = letterFileName(letter);
  final staging = session.uploads.stagingFile(name);
  await staging.writeAsBytes(bytes, flush: true);
  return session.uploads.enqueueStream(
    staging,
    fileName: name,
    alreadyCopied: true,
    metadata: UploadMetadata(
      title: letter.subject.trim().isEmpty ? null : letter.subject.trim(),
      created: letter.date ?? DateTime.now(),
      correspondentId: letter.correspondentId,
      documentTypeId: options.letterDocumentTypeId,
      tagIds: options.letterTagIds,
      removeInboxTags: !options.letterInbox,
    ),
  );
}

/// Writes the PDF to a temporary file for sharing or printing.
Future<File> exportLetter(LetterData letter, String languageCode, Directory dir) async {
  final bytes = await buildLetterPdf(letter, languageCode);
  final target = Directory(p.join(dir.path, 'share'))..createSync(recursive: true);
  final file = File(p.join(target.path, letterFileName(letter)));
  await file.writeAsBytes(bytes, flush: true);
  return file;
}
