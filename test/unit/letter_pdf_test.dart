import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/domain/models/letter.dart';
import 'package:ngx_mobile/features/letters/letter_pdf.dart';
import 'package:ngx_mobile/features/letters/letter_templates.dart';

LetterFonts _fonts(LetterFont font) => LetterFonts.fromBytes([
  for (final path in letterFontAssets(font)) ByteData.sublistView(File(path).readAsBytesSync()),
]);

const _sender = PostalAddress(
  firstName: 'Erika',
  lastName: 'Mustermann',
  street: 'Heidestraße 17',
  postalCode: '51147',
  city: 'Köln',
  country: 'DE',
  phone: '0221 123456',
  email: 'erika@example.org',
);

const _recipient = PostalAddress(
  company: 'Stadtwerke Musterstadt GmbH',
  department: 'Kundenservice',
  salutation: 'mr',
  title: 'Dr.',
  firstName: 'Max',
  lastName: 'Müller',
  street: 'Hauptstraße 1',
  postalCode: '12345',
  city: 'Musterstadt',
  country: 'DE',
);

void main() {
  group('address formatting', () {
    final de = LetterTexts('de');
    test('German address with company and department', () {
      expect(formatAddress(_recipient, texts: de, senderCountry: 'DE'), [
        'Stadtwerke Musterstadt GmbH',
        'Kundenservice',
        'Herrn Dr. Max Müller',
        'Hauptstraße 1',
        '12345 Musterstadt',
      ]);
    });
    test('international mail gets the country in capitals', () {
      final lines = formatAddress(
        _recipient.copyWith(country: 'AT'),
        texts: de,
        senderCountry: 'DE',
      );
      expect(lines.last, 'ÖSTERREICH');
    });
    test('UK and US conventions', () {
      final en = LetterTexts('en');
      const uk = PostalAddress(
        firstName: 'John',
        lastName: 'Smith',
        street: '10 Downing Street',
        city: 'London',
        postalCode: 'sw1a 2aa',
        country: 'GB',
      );
      expect(formatAddress(uk, texts: en, senderCountry: 'GB'), [
        'John Smith',
        '10 Downing Street',
        'LONDON',
        'SW1A 2AA',
      ]);
      const us = PostalAddress(
        firstName: 'Jane',
        lastName: 'Doe',
        street: '1600 Amphitheatre Pkwy',
        city: 'Mountain View',
        state: 'CA',
        postalCode: '94043',
        country: 'US',
      );
      expect(formatAddress(us, texts: en, senderCountry: 'DE').sublist(2), [
        'Mountain View, CA 94043',
        'UNITED STATES',
      ]);
    });
    test('salutation and closing', () {
      expect(de.salutationFor(_recipient), 'Sehr geehrter Herr Dr. Müller,');
      expect(de.salutationFor(const PostalAddress(company: 'ACME')), 'Sehr geehrte Damen und Herren,');
      expect(LetterTexts('en').closingFor(const PostalAddress(salutation: 'ms', lastName: 'Smith')), 'Yours sincerely');
      expect(de.formatDate(DateTime(2026, 11, 9), LetterFormat.din5008B), '09.11.2026');
      expect(LetterTexts('en').formatDate(DateTime(2026, 11, 9), LetterFormat.usLetter), 'November 9, 2026');
    });
  });

  group('body markup', () {
    test('paragraphs, bullets and inline styles', () {
      final blocks = parseBody(
        'Erster **fetter** und *kursiver* Satz.\nZweite Zeile\n\n- Punkt __eins__\n- Punkt zwei\n\nEnde',
      );
      expect(blocks, hasLength(4));
      expect(blocks[0].plainText, 'Erster fetter und kursiver Satz.\nZweite Zeile');
      expect(blocks[0].runs.where((r) => r.bold).single.text, 'fetter');
      expect(blocks[0].runs.where((r) => r.italic).single.text, 'kursiver');
      expect(blocks[1].bullet, isTrue);
      expect(blocks[1].runs.where((r) => r.underline).single.text, 'eins');
      expect(blocks[3].plainText, 'Ende');
    });
    test('unbalanced markers stay literal', () {
      expect(parseInline('5 * 3 = 15').map((r) => r.text).join(), '5 * 3 = 15');
      expect(parseInline('**offen').map((r) => r.text).join(), '**offen');
    });
  });

  group('PDF', () {
    final outDir = Platform.environment['LETTER_PDF_OUT'];
    for (final format in LetterFormat.values) {
      for (final style in LetterStyle.values) {
        test('renders ${format.name} / ${style.name}', () async {
          final template = findBuiltInTemplate('builtin:data_access', 'de')!;
          final letter = LetterData(
            format: format,
            style: style,
            font: style == LetterStyle.classic ? LetterFont.serif : LetterFont.sans,
            sender: _sender,
            recipient: format == LetterFormat.usLetter
                ? const PostalAddress(
                    company: 'ACME Corp.',
                    street: '1 Main St',
                    city: 'Springfield',
                    state: 'IL',
                    postalCode: '62701',
                    country: 'US',
                  )
                : _recipient,
            subject: template.subject,
            // Long enough for a second page.
            body:
                '${template.body}\n\n${List.filled(6, 'Lorem ipsum dolor sit amet, **consetetur** sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat – 1.234,56 €.').join('\n\n')}',
            date: DateTime(2026, 11, 29),
            place: 'Köln',
            yourReference: 'AB-123',
            ourReference: 'EM/2026',
            enclosures: 'Kopie Personalausweis\nVertrag',
            footer: 'Erika Mustermann · IBAN DE02 1203 0000 0000 2020 51 · BIC BYLADEM1001',
          );
          final bytes = await renderLetterPdf(
            letter,
            fonts: _fonts(letter.font),
            languageCode: format == LetterFormat.usLetter || format == LetterFormat.uk ? 'en' : 'de',
          );
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
          expect(bytes.length, greaterThan(10000));
          if (outDir != null) File('$outDir/${format.name}_${style.name}.pdf').writeAsBytesSync(bytes);
        });
      }
    }
  });
}
