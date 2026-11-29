import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/letter.dart';

/// Measurements of a letter format in millimetres (origin top left).
class LetterLayout {
  const LetterLayout({
    required this.pageFormat,
    required this.addressLeft,
    required this.addressTop,
    required this.addressWidth,
    required this.addressHeight,
    required this.noteZoneHeight,
    required this.letterheadHeight,
    required this.contentTop,
    required this.foldMarks,
    this.punchMark,
    this.infoBlock,
    this.marginLeft = 25,
    this.marginRight = 20,
    this.dateRightAligned = true,
    this.subjectAfterSalutation = false,
    this.addressInset = 0,
  });

  final PdfPageFormat pageFormat;
  final double addressLeft;
  final double addressTop;
  final double addressWidth;
  final double addressHeight;

  /// Upper part of the address field for the return address and postal
  /// notes (DIN 5008: 5 lines, 17.7 mm). 0 = return address just above.
  final double noteZoneHeight;
  final double letterheadHeight;

  /// Where the text (date/subject) starts on the first page.
  final double contentTop;

  /// Positions of the fold marks from the top edge.
  final List<double> foldMarks;

  /// Punch (hole) mark – the middle of the page for A4.
  final double? punchMark;

  /// Information block next to the address (left, top, width).
  final ({double left, double top, double width})? infoBlock;
  final double marginLeft;
  final double marginRight;

  /// German/French style: "Place, date" right-aligned above the subject.
  /// UK/US: the date is left-aligned.
  final bool dateRightAligned;

  /// UK/US: salutation first, then the subject line.
  final bool subjectAfterSalutation;

  /// Blank margin inside the address field before the text (DIN 5008:
  /// field from 20 mm, text from 25 mm – aligned with the body text).
  final double addressInset;

  /// DIN 5008 address zone: at most 6 lines.
  static const addressZoneLines = 6;

  static const mm = PdfPageFormat.mm;

  static LetterLayout of(LetterFormat format) => switch (format) {
    // DIN 5008 Form B: letterhead 45 mm, address field 20/45 (85 × 45 mm
    // incl. 17.7 mm note zone), information block 125/50, fold marks
    // 105/210 mm, punch mark 148.5 mm.
    LetterFormat.din5008B => const LetterLayout(
      pageFormat: PdfPageFormat.a4,
      addressLeft: 20,
      addressTop: 45,
      addressWidth: 85,
      addressHeight: 45,
      noteZoneHeight: 17.7,
      letterheadHeight: 45,
      contentTop: 98.46,
      foldMarks: [105, 210],
      punchMark: 148.5,
      infoBlock: (left: 125, top: 50, width: 75),
      addressInset: 5,
    ),
    // DIN 5008 Form A: letterhead 27 mm, address field 20/27, information
    // block 125/32, fold marks 87/192 mm.
    LetterFormat.din5008A => const LetterLayout(
      pageFormat: PdfPageFormat.a4,
      addressLeft: 20,
      addressTop: 27,
      addressWidth: 85,
      addressHeight: 45,
      noteZoneHeight: 17.7,
      letterheadHeight: 27,
      contentTop: 80.46,
      foldMarks: [87, 192],
      punchMark: 148.5,
      infoBlock: (left: 125, top: 32, width: 75),
      addressInset: 5,
    ),
    // ÖNORM A 1080: window left, address field from 20/45 mm, fold marks
    // for C5/6 and DL envelopes at 105/210 mm.
    LetterFormat.austria => const LetterLayout(
      pageFormat: PdfPageFormat.a4,
      addressLeft: 20,
      addressTop: 45,
      addressWidth: 85,
      addressHeight: 45,
      noteZoneHeight: 12.7,
      letterheadHeight: 45,
      contentTop: 98.46,
      foldMarks: [105, 210],
      punchMark: 148.5,
      infoBlock: (left: 125, top: 50, width: 75),
      addressInset: 5,
    ),
    // SN 010130: window on the right, address from 118 mm.
    LetterFormat.switzerland => const LetterLayout(
      pageFormat: PdfPageFormat.a4,
      addressLeft: 118,
      addressTop: 50,
      addressWidth: 80,
      addressHeight: 40,
      noteZoneHeight: 0,
      letterheadHeight: 45,
      contentTop: 100,
      foldMarks: [105, 210],
      punchMark: 148.5,
      marginLeft: 22,
      dateRightAligned: false,
    ),
    // NF Z 11-001 (French DL window on the right), folded in thirds.
    LetterFormat.france => const LetterLayout(
      pageFormat: PdfPageFormat.a4,
      addressLeft: 110,
      addressTop: 50,
      addressWidth: 80,
      addressHeight: 40,
      noteZoneHeight: 0,
      letterheadHeight: 45,
      contentTop: 100,
      foldMarks: [99, 198],
      punchMark: 148.5,
    ),
    // British A4 in a DL window envelope (window left), folded in thirds.
    LetterFormat.uk => const LetterLayout(
      pageFormat: PdfPageFormat.a4,
      addressLeft: 20,
      addressTop: 50,
      addressWidth: 90,
      addressHeight: 40,
      noteZoneHeight: 0,
      letterheadHeight: 45,
      contentTop: 98,
      foldMarks: [99, 198],
      punchMark: 148.5,
      marginLeft: 20,
      dateRightAligned: false,
      subjectAfterSalutation: true,
    ),
    // US Letter in a #10 window envelope (window 7/8" from the left),
    // folded in thirds at 3 2/3" and 7 1/3".
    LetterFormat.usLetter => const LetterLayout(
      pageFormat: PdfPageFormat.letter,
      addressLeft: 22.2,
      addressTop: 50.8,
      addressWidth: 101.6,
      addressHeight: 28.6,
      noteZoneHeight: 0,
      letterheadHeight: 38,
      contentTop: 90,
      foldMarks: [93.1, 186.3],
      marginLeft: 25.4,
      marginRight: 25.4,
      dateRightAligned: false,
      subjectAfterSalutation: true,
    ),
  };
}

/// Fixed texts printed in the letter (in the letter's language).
class LetterTexts {
  const LetterTexts._(this.languageCode);

  factory LetterTexts(String languageCode) => LetterTexts._(languageCode == 'de' ? 'de' : 'en');

  final String languageCode;
  bool get _de => languageCode == 'de';

  String get yourReference => _de ? 'Ihr Zeichen' : 'Your ref.';
  String get yourMessage => _de ? 'Ihre Nachricht vom' : 'Your letter of';
  String get ourReference => _de ? 'Unser Zeichen' : 'Our ref.';
  String get phone => _de ? 'Telefon' : 'Phone';
  String get email => _de ? 'E-Mail' : 'Email';
  String get date => _de ? 'Datum' : 'Date';

  /// Column headings of the DIN 5008 reference line.
  String get refYours => _de ? 'Ihr Zeichen, Ihre Nachricht vom' : 'Your ref., your letter of';
  String get refOurs => _de ? 'Unser Zeichen, unsere Nachricht vom' : 'Our ref., our letter of';
  String get refPhone => _de ? 'Telefon, Name' : 'Phone, name';
  String get enclosure => _de ? 'Anlage' : 'Enclosure';
  String get enclosures => _de ? 'Anlagen' : 'Enclosures';
  String page(int n, int total) => _de ? 'Seite $n von $total' : 'Page $n of $total';
  String get defaultSalutation => _de ? 'Sehr geehrte Damen und Herren,' : 'Dear Sir or Madam,';
  String get defaultClosing => _de ? 'Mit freundlichen Grüßen' : 'Yours faithfully';

  /// "Sehr geehrter Herr Dr. Müller," / "Dear Ms Smith,".
  String salutationFor(PostalAddress a) {
    final last = [a.title, a.lastName].where((s) => s.trim().isNotEmpty).join(' ');
    if (a.lastName.trim().isEmpty) return defaultSalutation;
    return switch (a.salutation) {
      'mr' => _de ? 'Sehr geehrter Herr $last,' : 'Dear Mr $last,',
      'ms' => _de ? 'Sehr geehrte Frau $last,' : 'Dear Ms $last,',
      'mx' =>
        _de ? 'Guten Tag ${a.firstName} ${a.lastName},'.replaceAll('  ', ' ') : 'Dear ${a.firstName} ${a.lastName},',
      _ => defaultSalutation,
    };
  }

  /// "Yours sincerely" when the recipient is addressed by name (UK usage).
  String closingFor(PostalAddress a) =>
      !_de && a.lastName.trim().isNotEmpty && a.salutation.isNotEmpty ? 'Yours sincerely' : defaultClosing;

  String salutationWord(String key) => switch (key) {
    // DIN 5008: "Herrn" (an Herrn …) in the address.
    'mr' => _de ? 'Herrn' : 'Mr',
    'ms' => _de ? 'Frau' : 'Ms',
    _ => '',
  };

  static const _monthsDe = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', //
    'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember',
  ];
  static const _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  /// DIN 5008 numeric date (29.11.2026), British "29 November 2026",
  /// US "November 29, 2026".
  String formatDate(DateTime d, LetterFormat format) {
    if (_de) {
      return format == LetterFormat.switzerland || format == LetterFormat.austria
          ? '${d.day}. ${_monthsDe[d.month - 1]} ${d.year}'
          : '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
    }
    return format == LetterFormat.usLetter
        ? '${_monthsEn[d.month - 1]} ${d.day}, ${d.year}'
        : '${d.day} ${_monthsEn[d.month - 1]} ${d.year}';
  }
}

/// Country names for the last address line (international mail).
const Map<String, (String de, String en)> letterCountries = {
  'DE': ('Deutschland', 'Germany'),
  'AT': ('Österreich', 'Austria'),
  'CH': ('Schweiz', 'Switzerland'),
  'LI': ('Liechtenstein', 'Liechtenstein'),
  'LU': ('Luxemburg', 'Luxembourg'),
  'BE': ('Belgien', 'Belgium'),
  'NL': ('Niederlande', 'Netherlands'),
  'FR': ('Frankreich', 'France'),
  'IT': ('Italien', 'Italy'),
  'ES': ('Spanien', 'Spain'),
  'PT': ('Portugal', 'Portugal'),
  'DK': ('Dänemark', 'Denmark'),
  'SE': ('Schweden', 'Sweden'),
  'NO': ('Norwegen', 'Norway'),
  'FI': ('Finnland', 'Finland'),
  'PL': ('Polen', 'Poland'),
  'CZ': ('Tschechien', 'Czechia'),
  'SK': ('Slowakei', 'Slovakia'),
  'HU': ('Ungarn', 'Hungary'),
  'SI': ('Slowenien', 'Slovenia'),
  'HR': ('Kroatien', 'Croatia'),
  'GR': ('Griechenland', 'Greece'),
  'IE': ('Irland', 'Ireland'),
  'GB': ('Vereinigtes Königreich', 'United Kingdom'),
  'US': ('Vereinigte Staaten', 'United States'),
  'CA': ('Kanada', 'Canada'),
  'AU': ('Australien', 'Australia'),
  'TR': ('Türkei', 'Türkiye'),
};

/// The default country for a letter format.
String defaultCountryFor(LetterFormat format) => switch (format) {
  LetterFormat.din5008A || LetterFormat.din5008B => 'DE',
  LetterFormat.austria => 'AT',
  LetterFormat.switzerland => 'CH',
  LetterFormat.france => 'FR',
  LetterFormat.uk => 'GB',
  LetterFormat.usLetter => 'US',
};

/// Address lines in the order and form the destination country expects.
/// The country line is added (in capitals) for international mail.
List<String> formatAddress(
  PostalAddress a, {
  required LetterTexts texts,
  String senderCountry = '',
  bool includeCountry = true,
}) {
  final lines = <String>[];
  void add(String s) {
    if (s.trim().isNotEmpty) lines.add(s.trim());
  }

  add(a.company);
  if (a.company.trim().isNotEmpty) add(a.department);
  final name = [texts.salutationWord(a.salutation), a.personName].where((s) => s.trim().isNotEmpty).join(' ');
  add(name);
  if (a.company.trim().isEmpty) add(a.department);
  add(a.addressExtra);
  add(a.street);
  final city = a.city.trim();
  final code = a.postalCode.trim();
  switch (a.country) {
    case 'GB':
      add(city.toUpperCase());
      add(a.state);
      add(code.toUpperCase());
    case 'US' || 'CA' || 'AU':
      add(
        [
          city,
          [a.state.trim(), code].where((s) => s.isNotEmpty).join(' '),
        ].where((s) => s.isNotEmpty).join(', '),
      );
    case 'FR':
      add('$code ${city.toUpperCase()}'.trim());
    default:
      add('$code $city'.trim());
      add(a.state);
  }
  if (includeCountry && a.country.isNotEmpty && a.country != senderCountry) {
    final names = letterCountries[a.country];
    add((names == null ? a.country : (texts.languageCode == 'de' ? names.$1 : names.$2)).toUpperCase());
  }
  return lines;
}

/// One-line return address for the window ("Name · Street · Code City").
String returnAddressLine(PostalAddress s, {required LetterTexts texts}) {
  final name = s.company.trim().isNotEmpty && s.personName.trim().isEmpty ? s.company : s.personName;
  final city = s.country == 'GB' || s.country == 'US'
      ? [s.city, s.postalCode].where((v) => v.trim().isNotEmpty).join(' ')
      : [s.postalCode, s.city].where((v) => v.trim().isNotEmpty).join(' ');
  return [name, s.street, city].where((v) => v.trim().isNotEmpty).join(' · ');
}

/// Fonts used for the letter (regular, bold, italic, bold italic).
class LetterFonts {
  const LetterFonts({required this.regular, required this.bold, required this.italic, required this.boldItalic});

  factory LetterFonts.fromBytes(List<ByteData> styles) => LetterFonts(
    regular: pw.Font.ttf(styles[0]),
    bold: pw.Font.ttf(styles[1]),
    italic: pw.Font.ttf(styles[2]),
    boldItalic: pw.Font.ttf(styles[3]),
  );

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font italic;
  final pw.Font boldItalic;
}

/// Asset paths of the bundled fonts (OFL), regular/bold/italic/bold italic.
List<String> letterFontAssets(LetterFont font) {
  final base = font == LetterFont.serif ? 'PTSerif' : 'Lato';
  return [
    for (final s in ['Regular', 'Bold', 'Italic', 'BoldItalic']) 'assets/fonts/letter/$base-$s.ttf',
  ];
}

// -----------------------------------------------------------------------------
// Formatted body text
// -----------------------------------------------------------------------------

/// A block of the body: paragraph or bullet item, made of styled runs.
class BodyBlock {
  const BodyBlock(this.runs, {this.bullet = false});

  final List<BodyRun> runs;
  final bool bullet;

  String get plainText => runs.map((r) => r.text).join();
}

class BodyRun {
  const BodyRun(this.text, {this.bold = false, this.italic = false, this.underline = false});

  final String text;
  final bool bold;
  final bool italic;
  final bool underline;
}

/// Parses the editor's light markup: blank line = new paragraph, `- ` or
/// `• ` at the start of a line = bullet, `**bold**`, `*italic*`,
/// `__underlined__`. A single line break stays a line break.
List<BodyBlock> parseBody(String text) {
  final blocks = <BodyBlock>[];
  final paragraph = <String>[];

  void flush() {
    if (paragraph.isEmpty) return;
    blocks.add(BodyBlock(parseInline(paragraph.join('\n'))));
    paragraph.clear();
  }

  for (final raw in text.replaceAll('\r', '').split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) {
      flush();
      continue;
    }
    final bullet = RegExp(r'^\s*[-•*]\s+').firstMatch(line);
    if (bullet != null && !line.trimLeft().startsWith('**')) {
      flush();
      blocks.add(BodyBlock(parseInline(line.substring(bullet.end)), bullet: true));
    } else {
      paragraph.add(line);
    }
  }
  flush();
  return blocks;
}

/// Inline markup to styled runs. Unbalanced markers are kept literally.
List<BodyRun> parseInline(String text) {
  final runs = <BodyRun>[];
  var bold = false;
  var italic = false;
  var underline = false;
  final buffer = StringBuffer();

  void emit() {
    if (buffer.isEmpty) return;
    runs.add(BodyRun(buffer.toString(), bold: bold, italic: italic, underline: underline));
    buffer.clear();
  }

  bool closes(String marker, int from) => text.indexOf(marker, from) >= 0;

  var i = 0;
  while (i < text.length) {
    if (text.startsWith('**', i)) {
      if (bold || closes('**', i + 2)) {
        emit();
        bold = !bold;
      } else {
        buffer.write('**');
      }
      i += 2;
    } else if (text.startsWith('__', i)) {
      if (underline || closes('__', i + 2)) {
        emit();
        underline = !underline;
      } else {
        buffer.write('__');
      }
      i += 2;
    } else if (text[i] == '*' && (italic || closes('*', i + 1))) {
      emit();
      italic = !italic;
      i += 1;
    } else {
      buffer.write(text[i]);
      i += 1;
    }
  }
  emit();
  return runs;
}

// -----------------------------------------------------------------------------
// Rendering
// -----------------------------------------------------------------------------

/// Renders [letter] as PDF.
Future<Uint8List> renderLetterPdf(LetterData letter, {required LetterFonts fonts, required String languageCode}) {
  final texts = LetterTexts(languageCode);
  final layout = LetterLayout.of(letter.format);
  const mm = LetterLayout.mm;
  final size = letter.fontSize.toDouble();
  final small = size - 2.5;
  // Height of one (blank) line at single spacing (ascent + descent of the
  // bundled fonts: Lato 1.2 em, PT Serif 1.32 em).
  final blank = size * (letter.font == LetterFont.serif ? 1.32 : 1.2);
  // Modern: DIN 5008 information block next to the address. Classic: the
  // traditional reference line (Bezugszeichenzeile) above the subject.
  final useInfoBlock = layout.infoBlock != null && letter.style == LetterStyle.modern;
  final useReferenceLine = layout.infoBlock != null && letter.style == LetterStyle.classic;
  final grey = PdfColors.grey700;
  final sender = letter.sender;
  final date = letter.date ?? DateTime.now();
  final dateText = texts.formatDate(date, letter.format);
  final senderCountry = sender.country.isEmpty ? defaultCountryFor(letter.format) : sender.country;

  final theme =
      pw.ThemeData.withFont(
        base: fonts.regular,
        bold: fonts.bold,
        italic: fonts.italic,
        boldItalic: fonts.boldItalic,
      ).copyWith(
        defaultTextStyle: pw.TextStyle(font: fonts.regular, fontSize: size, lineSpacing: 0),
      );

  pw.TextStyle runStyle(BodyRun r) => pw.TextStyle(
    font: r.bold && r.italic
        ? fonts.boldItalic
        : r.bold
        ? fonts.bold
        : r.italic
        ? fonts.italic
        : fonts.regular,
    decoration: r.underline ? pw.TextDecoration.underline : null,
  );

  pw.Widget rich(List<BodyRun> runs) => pw.RichText(
    text: pw.TextSpan(
      children: [for (final r in runs) pw.TextSpan(text: r.text, style: runStyle(r))],
    ),
  );

  // --- Sender ---------------------------------------------------------------
  final senderName = sender.personName.trim().isNotEmpty ? sender.personName : sender.company;
  final signatureName = letter.signatureName.trim().isNotEmpty ? letter.signatureName.trim() : senderName;

  /// Plain sender address for formats without an information block
  /// (CH, FR, UK, US): no letterhead design, just the address as usual
  /// there – UK on the right, otherwise on the left. DIN 5008 / ÖNORM
  /// letters need none: the sender is in the return line and the
  /// information block.
  pw.Widget senderBlock() {
    final lines = [
      ...formatAddress(sender, texts: texts, senderCountry: defaultCountryFor(letter.format)),
      if (sender.phone.trim().isNotEmpty) '${texts.phone} ${sender.phone}',
      if (sender.email.trim().isNotEmpty) sender.email,
    ].where((l) => l.trim().isNotEmpty).toList();
    final rightAligned = letter.format == LetterFormat.uk;
    return pw.Column(
      crossAxisAlignment: rightAligned ? pw.CrossAxisAlignment.end : pw.CrossAxisAlignment.start,
      children: [
        for (final line in lines) pw.Text(line, textAlign: rightAligned ? pw.TextAlign.right : pw.TextAlign.left),
      ],
    );
  }

  // --- Information block ----------------------------------------------------
  final infoRows = <(String, String)>[
    if (letter.yourReference.trim().isNotEmpty) (texts.yourReference, letter.yourReference),
    if (letter.yourMessageDate.trim().isNotEmpty) (texts.yourMessage, letter.yourMessageDate),
    if (letter.ourReference.trim().isNotEmpty) (texts.ourReference, letter.ourReference),
    if (sender.phone.trim().isNotEmpty) (texts.phone, sender.phone),
    if (sender.email.trim().isNotEmpty) (texts.email, sender.email),
    (texts.date, dateText),
  ];

  /// DIN 5008 reference line: four fixed columns at 25/75/125/175 mm
  /// from the left edge (empty columns keep their place), followed by two
  /// blank lines.
  pw.Widget referenceLine() {
    String join(List<String> parts) => parts.map((e) => e.trim()).where((e) => e.isNotEmpty).join(', ');
    final cells = <(String, String)>[
      (texts.refYours, join([letter.yourReference, letter.yourMessageDate])),
      (texts.refOurs, join([letter.ourReference])),
      (texts.refPhone, [sender.phone.trim(), if (sender.phone.trim().isNotEmpty) signatureName].join('\n').trim()),
      (texts.date, dateText),
    ];
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: 2 * blank),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          for (final (i, (label, value)) in cells.indexed)
            pw.SizedBox(
              width: i == cells.length - 1 ? null : 50 * mm,
              child: value.isEmpty
                  ? pw.SizedBox()
                  : pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(label, maxLines: 1, style: pw.TextStyle(fontSize: 7, color: grey)),
                        pw.Text(value, style: pw.TextStyle(fontSize: size - 2)),
                      ],
                    ),
            ),
        ],
      ),
    );
  }

  pw.Widget infoBlock() => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final (label, value) in infoRows)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 1.5),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.SizedBox(
                width: 28 * mm,
                child: pw.Text(
                  label,
                  style: pw.TextStyle(fontSize: small, color: grey),
                ),
              ),
              pw.Expanded(
                child: pw.Text(value, style: pw.TextStyle(fontSize: small)),
              ),
            ],
          ),
        ),
    ],
  );

  // --- Address field --------------------------------------------------------
  final returnLine = returnAddressLine(sender, texts: texts);
  final addressLines = formatAddress(letter.recipient, texts: texts, senderCountry: senderCountry);

  // Address zone: 6 lines at a fixed pitch so they always fit the window.
  final addressPitch = (layout.addressHeight - layout.noteZoneHeight) / LetterLayout.addressZoneLines;
  final addressFontSize = size > 10.5 ? 10.5 : size;

  pw.Widget addressField() => pw.SizedBox(
    width: layout.addressWidth * mm,
    height: layout.addressHeight * mm,
    child: pw.Padding(
      padding: pw.EdgeInsets.only(left: layout.addressInset * mm),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Additional and note zone: the return address is its last line.
          pw.SizedBox(
            height: layout.noteZoneHeight > 0 ? layout.noteZoneHeight * mm : 5 * mm,
            child: pw.Align(
              alignment: pw.Alignment.bottomLeft,
              child: pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Text(returnLine, maxLines: 1, style: pw.TextStyle(fontSize: 7, color: grey)),
              ),
            ),
          ),
          for (final line in addressLines.take(LetterLayout.addressZoneLines))
            pw.SizedBox(
              height: (layout.noteZoneHeight > 0 ? addressPitch : 4.6) * mm,
              child: pw.Text(line, maxLines: 1, style: pw.TextStyle(fontSize: addressFontSize, lineSpacing: 0)),
            ),
        ],
      ),
    ),
  );

  // --- Background: letterhead, address, marks (first page) ------------------
  pw.Widget background(pw.Context context) {
    final marks = <pw.Widget>[
      for (final y in layout.foldMarks)
        pw.Positioned(
          left: 0,
          top: y * mm,
          child: pw.Container(width: 5 * mm, height: 0.4, color: PdfColors.grey500),
        ),
      if (layout.punchMark != null)
        pw.Positioned(
          left: 0,
          top: layout.punchMark! * mm,
          child: pw.Container(width: 8 * mm, height: 0.4, color: PdfColors.grey500),
        ),
    ];
    if (context.pageNumber > 1) return pw.Stack(children: marks);
    return pw.Stack(
      children: [
        ...marks,
        if (layout.infoBlock == null)
          pw.Positioned(
            left: layout.marginLeft * mm,
            right: layout.marginRight * mm,
            top: 12.7 * mm,
            child: pw.Container(
              alignment: letter.format == LetterFormat.uk ? pw.Alignment.topRight : pw.Alignment.topLeft,
              child: senderBlock(),
            ),
          ),
        pw.Positioned(left: layout.addressLeft * mm, top: layout.addressTop * mm, child: addressField()),
        if (useInfoBlock)
          pw.Positioned(
            left: layout.infoBlock!.left * mm,
            top: layout.infoBlock!.top * mm,
            child: pw.SizedBox(width: layout.infoBlock!.width * mm, child: infoBlock()),
          ),
      ],
    );
  }

  // --- Body flow ------------------------------------------------------------
  const topMargin = 20.0;
  final footerLines = letter.footer.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).take(3).toList();
  final bottomMargin = 12.0 + (footerLines.length * 4.2) + 6;
  final salutation = letter.salutationLine.trim().isNotEmpty
      ? letter.salutationLine.trim()
      : texts.salutationFor(letter.recipient);
  final closing = letter.closing.trim().isNotEmpty ? letter.closing.trim() : texts.closingFor(letter.recipient);
  // One blank line (single line spacing).
  final paragraphGap = blank;

  final subject = letter.subject.trim().isEmpty
      ? null
      : pw.Padding(
          // Subject, two blank lines, salutation.
          padding: pw.EdgeInsets.only(bottom: 2 * blank),
          child: pw.Text(letter.subject.trim(), style: pw.TextStyle(font: fonts.bold)),
        );

  final blocks = parseBody(letter.body);
  final datePlace = [letter.place.trim(), dateText].where((s) => s.isNotEmpty).join(', ');

  final flow = <pw.Widget>[
    // Space for letterhead/address on the first page.
    pw.SizedBox(height: (layout.contentTop - topMargin) * mm),
    if (layout.infoBlock == null)
      pw.Padding(
        padding: pw.EdgeInsets.only(bottom: 2 * blank),
        child: pw.Align(
          alignment: layout.dateRightAligned ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          child: pw.Text(datePlace),
        ),
      ),
    if (useReferenceLine) referenceLine(),
    if (!layout.subjectAfterSalutation && subject != null) subject,
    pw.Padding(
      padding: pw.EdgeInsets.only(bottom: paragraphGap),
      child: pw.Text(salutation),
    ),
    if (layout.subjectAfterSalutation && subject != null) subject,
    for (final (i, block) in blocks.indexed)
      block.bullet
          ? pw.Padding(
              // The last item of a list gets the paragraph gap.
              padding: pw.EdgeInsets.only(bottom: i + 1 < blocks.length && blocks[i + 1].bullet ? 0 : paragraphGap),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(width: 5 * mm, child: pw.Text('•')),
                  pw.Expanded(child: rich(block.runs)),
                ],
              ),
            )
          : pw.Padding(
              padding: pw.EdgeInsets.only(bottom: paragraphGap, top: 0),
              child: rich(block.runs),
            ),
    // Closing, three blank lines for the signature, name.
    pw.Text(closing),
    pw.SizedBox(height: 3 * blank),
    pw.Text(signatureName),
    if (letter.enclosureList.isNotEmpty) ...[
      pw.SizedBox(height: blank),
      pw.Text(
        letter.enclosureList.length == 1 ? texts.enclosure : texts.enclosures,
        style: pw.TextStyle(font: fonts.bold),
      ),
      for (final e in letter.enclosureList) pw.Text(e),
    ],
  ];

  final doc = pw.Document(
    title: letter.subject.trim().isEmpty ? null : letter.subject.trim(),
    author: senderName,
    creator: 'ngxMobile',
    theme: theme,
  );
  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: layout.pageFormat,
        theme: theme,
        margin: pw.EdgeInsets.fromLTRB(
          layout.marginLeft * mm,
          topMargin * mm,
          layout.marginRight * mm,
          bottomMargin * mm,
        ),
        buildBackground: (context) => pw.FullPage(ignoreMargins: true, child: background(context)),
      ),
      footer: (context) => pw.Column(
        children: [
          if (context.pagesCount > 1)
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                texts.page(context.pageNumber, context.pagesCount),
                style: pw.TextStyle(fontSize: small, color: grey),
              ),
            ),
          if (footerLines.isNotEmpty) ...[
            pw.SizedBox(height: 3 * mm),
            pw.Container(height: 0.4, color: PdfColors.grey400),
            pw.SizedBox(height: 1.5 * mm),
            for (final line in footerLines)
              pw.Center(
                child: pw.Text(
                  line,
                  style: pw.TextStyle(fontSize: small - 0.5, color: grey),
                ),
              ),
          ],
        ],
      ),
      build: (context) => flow,
    ),
  );
  return doc.save();
}
