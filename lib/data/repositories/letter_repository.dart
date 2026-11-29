import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/utils/json.dart';
import '../../domain/models/letter.dart';
import '../db/app_database.dart';

/// Address book, letters and user-defined templates. Independent of the
/// server profile: the address book is the user's, a letter remembers the
/// profile it was filed to.
class LetterRepository {
  LetterRepository(this.db);

  final AppDatabase db;

  // ---------------------------------------------------------------------------
  // Address book
  // ---------------------------------------------------------------------------

  static Contact _contact(ContactRow r) => Contact(
    id: r.id,
    favorite: r.favorite,
    isOwn: r.isOwn,
    address: PostalAddress(
      company: r.company,
      salutation: r.salutation,
      title: r.title,
      firstName: r.firstName,
      lastName: r.lastName,
      department: r.department,
      street: r.street,
      addressExtra: r.addressExtra,
      postalCode: r.postalCode,
      city: r.city,
      state: r.state,
      country: r.country,
      extra: r.extra,
      phone: r.phone,
      email: r.email,
    ),
  );

  static ContactsCompanion _companion(Contact c) {
    final a = c.address;
    return ContactsCompanion(
      company: Value(a.company.trim()),
      salutation: Value(a.salutation),
      title: Value(a.title.trim()),
      firstName: Value(a.firstName.trim()),
      lastName: Value(a.lastName.trim()),
      department: Value(a.department.trim()),
      street: Value(a.street.trim()),
      addressExtra: Value(a.addressExtra.trim()),
      postalCode: Value(a.postalCode.trim()),
      city: Value(a.city.trim()),
      state: Value(a.state.trim()),
      country: Value(a.country),
      extra: Value(a.extra.trim()),
      phone: Value(a.phone.trim()),
      email: Value(a.email.trim()),
      favorite: Value(c.favorite),
      isOwn: Value(c.isOwn),
      updatedAt: Value(DateTime.now()),
    );
  }

  /// Own addresses first, then favourites, then alphabetically.
  Stream<List<Contact>> watchContacts() => db.select(db.contacts).watch().map((rows) {
    final list = rows.map(_contact).toList()
      ..sort((a, b) {
        if (a.isOwn != b.isOwn) return a.isOwn ? -1 : 1;
        if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
        return a.address.displayName.toLowerCase().compareTo(b.address.displayName.toLowerCase());
      });
    return list;
  });

  Future<List<Contact>> contacts() => watchContacts().first;

  /// Matches name, company, street, city and e-mail.
  static List<Contact> search(List<Contact> contacts, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return contacts;
    return contacts.where((c) {
      final a = c.address;
      return [
        a.firstName,
        a.lastName,
        a.company,
        a.department,
        a.street,
        a.city,
        a.postalCode,
        a.email,
      ].any((v) => v.toLowerCase().contains(q));
    }).toList();
  }

  Future<int> saveContact(Contact contact) async {
    final id = contact.id;
    if (id == null) return db.into(db.contacts).insert(_companion(contact));
    await (db.update(db.contacts)..where((t) => t.id.equals(id))).write(_companion(contact));
    return id;
  }

  Future<void> setFavorite(int id, bool favorite) =>
      (db.update(db.contacts)..where((t) => t.id.equals(id))).write(ContactsCompanion(favorite: Value(favorite)));

  Future<void> deleteContact(int id) => (db.delete(db.contacts)..where((t) => t.id.equals(id))).go();

  /// The default sender: the most recently edited own address.
  Future<Contact?> defaultSender() async {
    final rows =
        await (db.select(db.contacts)
              ..where((t) => t.isOwn.equals(true))
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
              ..limit(1))
            .get();
    return rows.isEmpty ? null : _contact(rows.first);
  }

  // ---------------------------------------------------------------------------
  // Letters
  // ---------------------------------------------------------------------------

  static Letter _letter(LetterRow r) => Letter(
    id: r.id,
    data: LetterData.fromJson(asMap(jsonDecode(r.data))),
    updatedAt: r.updatedAt,
    profileId: r.profileId,
    uploadJobId: r.uploadJobId,
    filedAt: r.filedAt,
  );

  Stream<List<Letter>> watchLetters() => (db.select(
    db.letters,
  )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch().map((rows) => rows.map(_letter).toList());

  Future<Letter?> letter(int id) async {
    final row = await (db.select(db.letters)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _letter(row);
  }

  /// Creates ([id] null) or updates a letter and returns its id.
  Future<int> saveLetter(LetterData data, {int? id}) async {
    final companion = LettersCompanion(
      subject: Value(data.subject.trim()),
      recipient: Value(data.recipient.displayName),
      data: Value(jsonEncode(data.toJson())),
      updatedAt: Value(DateTime.now()),
    );
    if (id == null) return db.into(db.letters).insert(companion);
    await (db.update(db.letters)..where((t) => t.id.equals(id))).write(companion);
    return id;
  }

  Future<void> markFiled(int id, {required int profileId, required int uploadJobId}) =>
      (db.update(db.letters)..where((t) => t.id.equals(id))).write(
        LettersCompanion(profileId: Value(profileId), uploadJobId: Value(uploadJobId), filedAt: Value(DateTime.now())),
      );

  Future<void> deleteLetter(int id) => (db.delete(db.letters)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------------
  // Custom templates
  // ---------------------------------------------------------------------------

  Stream<List<LetterTemplate>> watchCustomTemplates() =>
      (db.select(db.letterTemplates)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch().map(
        (rows) => [
          for (final r in rows)
            LetterTemplate(
              id: 'custom:${r.id}',
              name: r.name,
              subject: r.subject,
              body: r.body,
              enclosures: r.enclosures,
            ),
        ],
      );

  Future<int> saveTemplate({
    int? id,
    required String name,
    String subject = '',
    String body = '',
    String enclosures = '',
  }) async {
    final companion = LetterTemplatesCompanion(
      name: Value(name.trim()),
      subject: Value(subject),
      body: Value(body),
      enclosures: Value(enclosures),
      updatedAt: Value(DateTime.now()),
    );
    if (id == null) return db.into(db.letterTemplates).insert(companion);
    await (db.update(db.letterTemplates)..where((t) => t.id.equals(id))).write(companion);
    return id;
  }

  Future<void> deleteTemplate(int id) => (db.delete(db.letterTemplates)..where((t) => t.id.equals(id))).go();
}
