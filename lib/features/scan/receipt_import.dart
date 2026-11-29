import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../core/errors/app_exception.dart';

/// What a scanned receipt QR code contains.
enum ReceiptCodeKind {
  /// A link to the digital receipt (PDF/image or a page offering it).
  link,

  /// The TSE signature code of a German paper receipt (`V0;…`) – proof of
  /// the cash register entry, not a download.
  tseSignature,

  other,
}

ReceiptCodeKind classifyReceiptCode(String raw) {
  final value = raw.trim();
  final uri = Uri.tryParse(value);
  if (uri != null && (uri.isScheme('https') || uri.isScheme('http')) && uri.host.isNotEmpty) return ReceiptCodeKind.link;
  if (RegExp(r'^V0;', caseSensitive: false).hasMatch(value)) return ReceiptCodeKind.tseSignature;
  return ReceiptCodeKind.other;
}

/// Parses an ASN sticker: `ASN00123`, `ASN 123`, `123` (with [prefix] being
/// Paperless' `PAPERLESS_CONSUMER_ASN_BARCODE_PREFIX`, default "ASN").
int? parseAsn(String raw, {String prefix = 'ASN'}) {
  var value = raw.trim().toUpperCase();
  final pre = prefix.trim().toUpperCase();
  if (pre.isNotEmpty && value.startsWith(pre)) value = value.substring(pre.length);
  value = value.replaceAll(RegExp(r'^[\s:#\-_]+'), '');
  if (!RegExp(r'^\d{1,10}$').hasMatch(value)) return null;
  final asn = int.parse(value);
  return asn > 0 && asn <= 4294967295 ? asn : null;
}

/// Candidate download links in an HTML receipt page: PDF links first, then
/// embedded documents and download buttons.
List<Uri> extractReceiptLinks(String html, Uri base) {
  final found = <Uri>[];
  final pattern = RegExp(r'''(?:href|src|data)\s*=\s*["']([^"']+)["']''', caseSensitive: false);
  for (final m in pattern.allMatches(html)) {
    final raw = m.group(1)!.replaceAll('&amp;', '&').trim();
    if (raw.isEmpty || raw.startsWith('#') || raw.startsWith('javascript:') || raw.startsWith('mailto:')) continue;
    final uri = base.resolve(raw);
    if (!(uri.isScheme('https') || uri.isScheme('http'))) continue;
    if (!found.contains(uri)) found.add(uri);
  }
  int score(Uri u) {
    final s = u.toString().toLowerCase();
    if (s.contains('.pdf')) return 0;
    if (s.contains('pdf')) return 1;
    if (s.contains('download') || s.contains('receipt') || s.contains('beleg') || s.contains('bon')) return 2;
    return 9;
  }

  return found.where((u) => score(u) < 9).toList()..sort((a, b) => score(a).compareTo(score(b)));
}

class DownloadedReceipt {
  const DownloadedReceipt({required this.file, required this.fileName, required this.mimeType});

  final File file;
  final String fileName;
  final String mimeType;
}

/// Downloads a digital receipt. HTML pages are searched for the actual PDF
/// (one level deep). Max. 25 MB. Throws [AppException] with kind
/// `notFound` when no document could be found.
Future<DownloadedReceipt> downloadReceipt(
  Uri url, {
  required Directory targetDir,
  Dio? dio,
  DateTime? now,
}) async {
  final client =
      dio ??
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 60),
          followRedirects: true,
          maxRedirects: 6,
          headers: {'User-Agent': 'ngxMobile', 'Accept': 'application/pdf,image/*,text/html;q=0.8,*/*;q=0.5'},
        ),
      );
  const maxBytes = 25 * 1024 * 1024;

  Future<(Uint8List, String, Uri, String?)> fetch(Uri u) async {
    final cancel = CancelToken();
    final r = await client.getUri<List<int>>(
      u,
      options: Options(responseType: ResponseType.bytes),
      cancelToken: cancel,
      onReceiveProgress: (received, _) {
        if (received > maxBytes) cancel.cancel('too large');
      },
    );
    final type = (r.headers.value(Headers.contentTypeHeader) ?? '').split(';').first.trim().toLowerCase();
    final disposition = r.headers.value('content-disposition');
    final name = disposition == null
        ? null
        : RegExp(r'''filename\*?=(?:UTF-8'')?["']?([^"';]+)''', caseSensitive: false).firstMatch(disposition)?.group(1);
    return (Uint8List.fromList(r.data ?? const []), type, r.realUri, name == null ? null : Uri.decodeComponent(name));
  }

  bool isDocument(String type, Uint8List bytes) =>
      type == 'application/pdf' ||
      type.startsWith('image/') ||
      (bytes.length > 4 && String.fromCharCodes(bytes.take(4)) == '%PDF');

  try {
    var (bytes, type, finalUri, name) = await fetch(url);
    if (!isDocument(type, bytes)) {
      final html = String.fromCharCodes(bytes.take(512 * 1024));
      Uri? match;
      for (final candidate in extractReceiptLinks(html, finalUri).take(5)) {
        final (b, t, u, n) = await fetch(candidate);
        if (isDocument(t, b)) {
          (bytes, type, finalUri, name) = (b, t, u, n);
          match = candidate;
          break;
        }
      }
      if (match == null) throw const AppException(AppErrorKind.notFound, message: 'No receipt document found');
    }
    if (type.isEmpty || type == 'application/octet-stream') type = 'application/pdf';
    final ext = switch (type) {
      'application/pdf' => '.pdf',
      'image/png' => '.png',
      'image/webp' => '.webp',
      'image/heic' => '.heic',
      _ when type.startsWith('image/') => '.jpg',
      _ => '.pdf',
    };
    final d = now ?? DateTime.now();
    final stamp = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    var fileName = name ?? p.basename(finalUri.path);
    if (!fileName.toLowerCase().endsWith(ext) || fileName.length < 5) fileName = 'Kassenbon $stamp$ext';
    fileName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    targetDir.createSync(recursive: true);
    final file = File(p.join(targetDir.path, '${d.microsecondsSinceEpoch}_$fileName'));
    await file.writeAsBytes(bytes, flush: true);
    return DownloadedReceipt(file: file, fileName: fileName, mimeType: type);
  } catch (e) {
    throw AppException.from(e);
  } finally {
    if (dio == null) client.close();
  }
}
