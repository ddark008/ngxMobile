import 'package:flutter/foundation.dart';

import '../../core/utils/json.dart';

/// Page layouts for letters with window envelopes.
///
/// Positions follow the respective standards (DIN 5008 forms A/B, ÖNORM
/// A 1080, SN 010130, NF Z 11-001, British DL window, US #10 window); see
/// `LetterLayout` for the exact measurements.
enum LetterFormat { din5008B, din5008A, austria, switzerland, france, uk, usLetter }

enum LetterFont { sans, serif }

/// Modern: sender as a bold header with an accent rule. Classic: centred
/// letterhead in small caps style with thin rules.
enum LetterStyle { modern, classic }

/// A postal address (sender or recipient) as used in a letter. Also the
/// shape of an address book entry.
@immutable
class PostalAddress {
  const PostalAddress({
    this.company = '',
    this.salutation = '',
    this.title = '',
    this.firstName = '',
    this.lastName = '',
    this.department = '',
    this.street = '',
    this.addressExtra = '',
    this.postalCode = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.extra = '',
    this.phone = '',
    this.email = '',
  });

  factory PostalAddress.fromJson(Map<String, Object?> j) {
    String s(String k) => asString(j[k]) ?? '';
    return PostalAddress(
      company: s('company'),
      salutation: s('salutation'),
      title: s('title'),
      firstName: s('firstName'),
      lastName: s('lastName'),
      department: s('department'),
      street: s('street'),
      addressExtra: s('addressExtra'),
      postalCode: s('postalCode'),
      city: s('city'),
      state: s('state'),
      country: s('country'),
      extra: s('extra'),
      phone: s('phone'),
      email: s('email'),
    );
  }

  final String company;

  /// `mr`, `ms`, `mx` or empty (none).
  final String salutation;
  final String title;
  final String firstName;
  final String lastName;
  final String department;
  final String street;

  /// Second address line (c/o, building, apartment …).
  final String addressExtra;
  final String postalCode;
  final String city;

  /// State / province / county (US, CA, AU, GB …).
  final String state;

  /// ISO 3166-1 alpha-2 code, empty = not specified.
  final String country;

  /// Free text ("Weitere Angaben"), e.g. customer number or a slogan.
  final String extra;
  final String phone;
  final String email;

  String get personName => [title, firstName, lastName].where((s) => s.trim().isNotEmpty).join(' ');

  /// Name for lists: person, otherwise company.
  String get displayName {
    final person = [firstName, lastName].where((s) => s.trim().isNotEmpty).join(' ');
    if (person.isNotEmpty && company.isNotEmpty) return '$person ($company)';
    return person.isNotEmpty ? person : company;
  }

  bool get isEmpty => displayName.trim().isEmpty && street.trim().isEmpty && city.trim().isEmpty;

  PostalAddress copyWith({
    String? company,
    String? salutation,
    String? title,
    String? firstName,
    String? lastName,
    String? department,
    String? street,
    String? addressExtra,
    String? postalCode,
    String? city,
    String? state,
    String? country,
    String? extra,
    String? phone,
    String? email,
  }) => PostalAddress(
    company: company ?? this.company,
    salutation: salutation ?? this.salutation,
    title: title ?? this.title,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    department: department ?? this.department,
    street: street ?? this.street,
    addressExtra: addressExtra ?? this.addressExtra,
    postalCode: postalCode ?? this.postalCode,
    city: city ?? this.city,
    state: state ?? this.state,
    country: country ?? this.country,
    extra: extra ?? this.extra,
    phone: phone ?? this.phone,
    email: email ?? this.email,
  );

  Map<String, Object?> toJson() => {
    for (final e in {
      'company': company,
      'salutation': salutation,
      'title': title,
      'firstName': firstName,
      'lastName': lastName,
      'department': department,
      'street': street,
      'addressExtra': addressExtra,
      'postalCode': postalCode,
      'city': city,
      'state': state,
      'country': country,
      'extra': extra,
      'phone': phone,
      'email': email,
    }.entries)
      if (e.value.isNotEmpty) e.key: e.value,
  };

  @override
  bool operator ==(Object other) => other is PostalAddress && mapEquals(other.toJson(), toJson());

  @override
  int get hashCode => Object.hashAll(toJson().values);
}

/// An address book entry.
@immutable
class Contact {
  const Contact({this.id, required this.address, this.favorite = false, this.isOwn = false});

  final int? id;
  final PostalAddress address;
  final bool favorite;

  /// One of the user's own sender addresses.
  final bool isOwn;

  Contact copyWith({PostalAddress? address, bool? favorite, bool? isOwn}) => Contact(
    id: id,
    address: address ?? this.address,
    favorite: favorite ?? this.favorite,
    isOwn: isOwn ?? this.isOwn,
  );
}

/// Everything needed to render a letter. Stored as JSON so drafts and filed
/// letters can be edited again.
@immutable
class LetterData {
  const LetterData({
    this.format = LetterFormat.din5008B,
    this.font = LetterFont.sans,
    this.fontSize = 11,
    this.style = LetterStyle.modern,
    this.sender = const PostalAddress(),
    this.recipient = const PostalAddress(),
    this.templateId,
    this.subject = '',
    this.body = '',
    this.date,
    this.place = '',
    this.yourReference = '',
    this.yourMessageDate = '',
    this.ourReference = '',
    this.salutationLine = '',
    this.closing = '',
    this.signatureName = '',
    this.enclosures = '',
    this.footer = '',
    this.correspondentId,
  });

  factory LetterData.fromJson(Map<String, Object?> j) {
    E pick<E extends Enum>(List<E> values, String key, E fallback) => values.asNameMap()[j[key]] ?? fallback;
    String s(String k) => asString(j[k]) ?? '';
    return LetterData(
      format: pick(LetterFormat.values, 'format', LetterFormat.din5008B),
      font: pick(LetterFont.values, 'font', LetterFont.sans),
      fontSize: asInt(j['fontSize']) ?? 11,
      style: pick(LetterStyle.values, 'style', LetterStyle.modern),
      sender: PostalAddress.fromJson(asMap(j['sender'])),
      recipient: PostalAddress.fromJson(asMap(j['recipient'])),
      templateId: asString(j['templateId']),
      subject: s('subject'),
      body: s('body'),
      date: asDate(j['date']),
      place: s('place'),
      yourReference: s('yourReference'),
      yourMessageDate: s('yourMessageDate'),
      ourReference: s('ourReference'),
      salutationLine: s('salutationLine'),
      closing: s('closing'),
      signatureName: s('signatureName'),
      enclosures: s('enclosures'),
      footer: s('footer'),
      correspondentId: asInt(j['correspondentId']),
    );
  }

  final LetterFormat format;
  final LetterFont font;

  /// Point size of the body text (10–12).
  final int fontSize;
  final LetterStyle style;
  final PostalAddress sender;
  final PostalAddress recipient;
  final String? templateId;
  final String subject;

  /// Formatted text: blank line = new paragraph, `- ` = bullet, `**bold**`,
  /// `*italic*`, `__underlined__`.
  final String body;
  final DateTime? date;
  final String place;
  final String yourReference;
  final String yourMessageDate;
  final String ourReference;
  final String salutationLine;
  final String closing;
  final String signatureName;

  /// One enclosure per line.
  final String enclosures;

  /// Up to three lines, e.g. bank details.
  final String footer;

  /// Paperless correspondent the filed letter is assigned to.
  final int? correspondentId;

  List<String> get enclosureList => enclosures.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  static const _unset = Object();

  LetterData copyWith({
    LetterFormat? format,
    LetterFont? font,
    int? fontSize,
    LetterStyle? style,
    PostalAddress? sender,
    PostalAddress? recipient,
    Object? templateId = _unset,
    String? subject,
    String? body,
    Object? date = _unset,
    String? place,
    String? yourReference,
    String? yourMessageDate,
    String? ourReference,
    String? salutationLine,
    String? closing,
    String? signatureName,
    String? enclosures,
    String? footer,
    Object? correspondentId = _unset,
  }) => LetterData(
    format: format ?? this.format,
    font: font ?? this.font,
    fontSize: fontSize ?? this.fontSize,
    style: style ?? this.style,
    sender: sender ?? this.sender,
    recipient: recipient ?? this.recipient,
    templateId: identical(templateId, _unset) ? this.templateId : templateId as String?,
    subject: subject ?? this.subject,
    body: body ?? this.body,
    date: identical(date, _unset) ? this.date : date as DateTime?,
    place: place ?? this.place,
    yourReference: yourReference ?? this.yourReference,
    yourMessageDate: yourMessageDate ?? this.yourMessageDate,
    ourReference: ourReference ?? this.ourReference,
    salutationLine: salutationLine ?? this.salutationLine,
    closing: closing ?? this.closing,
    signatureName: signatureName ?? this.signatureName,
    enclosures: enclosures ?? this.enclosures,
    footer: footer ?? this.footer,
    correspondentId: identical(correspondentId, _unset) ? this.correspondentId : correspondentId as int?,
  );

  Map<String, Object?> toJson() => {
    'format': format.name,
    'font': font.name,
    'fontSize': fontSize,
    'style': style.name,
    'sender': sender.toJson(),
    'recipient': recipient.toJson(),
    if (templateId != null) 'templateId': templateId,
    'subject': subject,
    'body': body,
    if (date != null) 'date': formatApiDate(date!),
    'place': place,
    'yourReference': yourReference,
    'yourMessageDate': yourMessageDate,
    'ourReference': ourReference,
    'salutationLine': salutationLine,
    'closing': closing,
    'signatureName': signatureName,
    'enclosures': enclosures,
    'footer': footer,
    if (correspondentId != null) 'correspondentId': correspondentId,
  };
}

/// A stored letter (draft or filed in Paperless-ngx).
@immutable
class Letter {
  const Letter({
    required this.id,
    required this.data,
    required this.updatedAt,
    this.profileId,
    this.uploadJobId,
    this.filedAt,
  });

  final int id;
  final LetterData data;
  final DateTime updatedAt;
  final int? profileId;
  final int? uploadJobId;
  final DateTime? filedAt;

  bool get isFiled => filedAt != null;
}

/// A letter template: subject, text and enclosures with `[placeholders]`.
@immutable
class LetterTemplate {
  const LetterTemplate({
    required this.id,
    required this.name,
    this.subject = '',
    this.body = '',
    this.enclosures = '',
    this.builtIn = false,
  });

  /// `builtin:<key>` or `custom:<row id>`.
  final String id;
  final String name;
  final String subject;
  final String body;
  final String enclosures;
  final bool builtIn;

  int? get customId => id.startsWith('custom:') ? int.tryParse(id.substring(7)) : null;
}
