import '../../domain/models/letter.dart';

/// Built-in letter templates. Non-binding samples – the editor shows a
/// disclaimer. Placeholders are written in `[square brackets]`.
List<LetterTemplate> builtInTemplates(String languageCode) => languageCode == 'de' ? _de : _en;

LetterTemplate? findBuiltInTemplate(String id, String languageCode) =>
    builtInTemplates(languageCode).where((t) => t.id == id).firstOrNull;

const _de = [
  LetterTemplate(
    id: 'builtin:cancellation',
    name: 'Kündigung',
    builtIn: true,
    subject: 'Kündigung [Vertragsart], Vertragsnummer [Nummer]',
    body: '''hiermit kündige ich meinen oben genannten Vertrag fristgerecht zum nächstmöglichen Zeitpunkt, hilfsweise zum [Datum].

Bitte bestätigen Sie mir den Eingang dieser Kündigung sowie das Vertragsende schriftlich.

Einer weiteren Nutzung meiner Daten zu Werbezwecken widerspreche ich. Eine erteilte Einzugsermächtigung widerrufe ich zum Vertragsende.''',
  ),
  LetterTemplate(
    id: 'builtin:withdrawal',
    name: 'Widerruf',
    builtIn: true,
    subject: 'Widerruf des Vertrags vom [Datum], Bestellnummer [Nummer]',
    body: '''hiermit widerrufe ich den von mir abgeschlossenen Vertrag über den Kauf der folgenden Waren bzw. die Erbringung der folgenden Dienstleistung:

- [Ware / Dienstleistung]
- bestellt am [Datum], erhalten am [Datum]

Bitte erstatten Sie mir den Kaufpreis einschließlich der Versandkosten innerhalb von 14 Tagen auf das mir bekannte Zahlungsmittel bzw. auf mein Konto [IBAN].

Bitte bestätigen Sie mir den Eingang dieses Widerrufs.''',
  ),
  LetterTemplate(
    id: 'builtin:objection',
    name: 'Widerspruch',
    builtIn: true,
    subject: 'Widerspruch gegen Ihren Bescheid vom [Datum], Aktenzeichen [Aktenzeichen]',
    body: '''gegen Ihren oben genannten Bescheid, mir zugegangen am [Datum], lege ich hiermit fristgerecht Widerspruch ein.

Begründung:
[Begründung]

Ich beantrage, den Bescheid aufzuheben bzw. wie folgt zu ändern: [Antrag]

Bitte bestätigen Sie mir den Eingang dieses Widerspruchs.''',
  ),
  LetterTemplate(
    id: 'builtin:data_access',
    name: 'Datenauskunft (DSGVO)',
    builtIn: true,
    subject: 'Auskunftsersuchen nach Art. 15 DSGVO',
    body: '''ich bitte Sie um Auskunft nach Art. 15 der Datenschutz-Grundverordnung (DSGVO), ob Sie personenbezogene Daten über mich verarbeiten. Falls ja, bitte ich um Auskunft über:

- die personenbezogenen Daten selbst (Art. 15 Abs. 1 und 3 DSGVO, als Kopie)
- die Verarbeitungszwecke
- die Kategorien der verarbeiteten Daten
- die Empfänger bzw. Kategorien von Empfängern
- die geplante Speicherdauer bzw. die Kriterien dafür
- die Herkunft der Daten, sofern sie nicht bei mir erhoben wurden
- das Bestehen einer automatisierten Entscheidungsfindung einschließlich Profiling

Bitte antworten Sie innerhalb eines Monats nach Eingang dieses Schreibens (Art. 12 Abs. 3 DSGVO). Zur Identifizierung: [Kundennummer / Geburtsdatum].''',
  ),
  LetterTemplate(
    id: 'builtin:address_change',
    name: 'Adressänderung',
    builtIn: true,
    subject: 'Änderung meiner Anschrift, Kundennummer [Nummer]',
    body: '''bitte beachten Sie, dass sich meine Anschrift ab dem [Datum] wie folgt ändert:

[Straße und Hausnummer]
[PLZ Ort]

Bitte senden Sie Post ab diesem Zeitpunkt nur noch an die neue Anschrift und passen Sie Ihre Unterlagen entsprechend an. Meine übrigen Kontaktdaten bleiben unverändert.''',
  ),
  LetterTemplate(
    id: 'builtin:payment_reminder',
    name: 'Zahlungserinnerung',
    builtIn: true,
    subject: 'Zahlungserinnerung zur Rechnung [Rechnungsnummer] vom [Datum]',
    body: '''sicher haben Sie es nur übersehen: Für die oben genannte Rechnung über [Betrag] € konnte ich bis heute keinen Zahlungseingang feststellen.

Bitte überweisen Sie den offenen Betrag bis zum [Datum] auf folgendes Konto:

IBAN: [IBAN]
Verwendungszweck: [Rechnungsnummer]

Sollten Sie die Zahlung inzwischen veranlasst haben, betrachten Sie dieses Schreiben bitte als gegenstandslos.''',
    enclosures: 'Kopie der Rechnung',
  ),
  LetterTemplate(
    id: 'builtin:parcel_authorization',
    name: 'Vollmacht Paketabholung',
    builtIn: true,
    subject: 'Vollmacht zur Abholung einer Sendung',
    body: '''hiermit bevollmächtige ich

[Vorname Nachname], geboren am [Datum],
wohnhaft [Anschrift],

die für mich bestimmte Sendung mit der Sendungsnummer [Sendungsnummer] in meinem Namen abzuholen und den Empfang zu bestätigen.

Die bevollmächtigte Person weist sich mit ihrem Personalausweis aus. Eine Kopie meines Ausweises liegt bei.''',
    enclosures: 'Kopie meines Personalausweises',
  ),
  LetterTemplate(
    id: 'builtin:general',
    name: 'Allgemeines Anschreiben',
    builtIn: true,
    subject: '[Betreff]',
    body: '''[Ihr Text]''',
  ),
];

const _en = [
  LetterTemplate(
    id: 'builtin:cancellation',
    name: 'Cancellation',
    builtIn: true,
    subject: 'Cancellation of [contract], contract number [number]',
    body: '''I hereby cancel the contract referred to above with effect from the earliest possible date, alternatively from [date].

Please confirm receipt of this cancellation and the end date of the contract in writing.

I object to any further use of my data for advertising purposes. Any direct debit mandate is revoked as of the end of the contract.''',
  ),
  LetterTemplate(
    id: 'builtin:withdrawal',
    name: 'Withdrawal',
    builtIn: true,
    subject: 'Withdrawal from the contract of [date], order number [number]',
    body: '''I hereby withdraw from the contract concluded by me for the purchase of the following goods or the provision of the following service:

- [goods / service]
- ordered on [date], received on [date]

Please refund the purchase price including delivery costs within 14 days using the original means of payment or to my account [IBAN].

Please confirm receipt of this withdrawal.''',
  ),
  LetterTemplate(
    id: 'builtin:objection',
    name: 'Objection',
    builtIn: true,
    subject: 'Objection to your decision of [date], reference [reference]',
    body: '''I hereby object, within the time limit, to your decision referred to above, which I received on [date].

Reasons:
[reasons]

I request that the decision be withdrawn or amended as follows: [request]

Please confirm receipt of this objection.''',
  ),
  LetterTemplate(
    id: 'builtin:data_access',
    name: 'Data access request (GDPR)',
    builtIn: true,
    subject: 'Subject access request under Art. 15 GDPR',
    body: '''Under Article 15 of the General Data Protection Regulation (GDPR) I request confirmation whether you process personal data concerning me. If so, please provide:

- a copy of the personal data (Art. 15(1) and (3) GDPR)
- the purposes of the processing
- the categories of personal data concerned
- the recipients or categories of recipients
- the envisaged storage period or the criteria used to determine it
- the source of the data, where it was not collected from me
- the existence of automated decision-making, including profiling

Please reply within one month of receipt of this letter (Art. 12(3) GDPR). For identification: [customer number / date of birth].''',
  ),
  LetterTemplate(
    id: 'builtin:address_change',
    name: 'Change of address',
    builtIn: true,
    subject: 'Change of address, customer number [number]',
    body: '''Please note that from [date] my address will change to:

[street and number]
[postcode and town]

Please send all correspondence to the new address from that date and update your records accordingly. My other contact details remain unchanged.''',
  ),
  LetterTemplate(
    id: 'builtin:payment_reminder',
    name: 'Payment reminder',
    builtIn: true,
    subject: 'Payment reminder: invoice [invoice number] of [date]',
    body: '''You have probably simply overlooked it: I have not yet received payment for the invoice referred to above amounting to [amount].

Please transfer the outstanding amount by [date] to the following account:

IBAN: [IBAN]
Reference: [invoice number]

If you have already made the payment, please disregard this letter.''',
    enclosures: 'Copy of the invoice',
  ),
  LetterTemplate(
    id: 'builtin:parcel_authorization',
    name: 'Parcel collection authorisation',
    builtIn: true,
    subject: 'Authorisation to collect a parcel',
    body: '''I hereby authorise

[first name last name], born on [date],
residing at [address],

to collect the parcel addressed to me with the tracking number [tracking number] on my behalf and to confirm its receipt.

The authorised person will identify themselves with their ID card. A copy of my ID is enclosed.''',
    enclosures: 'Copy of my ID card',
  ),
  LetterTemplate(
    id: 'builtin:general',
    name: 'General letter',
    builtIn: true,
    subject: '[subject]',
    body: '''[your text]''',
  ),
];
