import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/repositories/letter_repository.dart';
import '../../domain/models/letter.dart';
import '../../shared/widgets/states.dart';
import 'letter_pdf.dart';

/// Localised country name ('' = not specified).
String countryName(AppLocalizations l, String code) {
  if (code.isEmpty) return l.countryNotSpecified;
  final names = letterCountries[code];
  if (names == null) return code;
  return l.localeName.startsWith('de') ? names.$1 : names.$2;
}

String salutationLabel(AppLocalizations l, String key) => switch (key) {
  'mr' => l.salutationMr,
  'ms' => l.salutationMs,
  'mx' => l.salutationMx,
  _ => l.salutationNone,
};

/// The address book. In [pick] mode tapping an entry returns it.
class AddressBookPage extends ConsumerStatefulWidget {
  const AddressBookPage({super.key, this.pick = false, this.ownOnly = false});

  final bool pick;

  /// Only own sender addresses (choosing the sender).
  final bool ownOnly;

  @override
  ConsumerState<AddressBookPage> createState() => _AddressBookPageState();
}

class _AddressBookPageState extends ConsumerState<AddressBookPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _edit([Contact? contact]) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ContactEditPage(
          contact: contact ?? Contact(address: const PostalAddress(), isOwn: widget.ownOnly),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final all = ref.watch(contactsProvider).value ?? const <Contact>[];
    final scoped = widget.ownOnly ? all.where((c) => c.isOwn).toList() : all;
    final contacts = LetterRepository.search(scoped, _search.text);
    return Scaffold(
      appBar: AppBar(title: Text(widget.ownOnly ? l.chooseSender : (widget.pick ? l.chooseRecipient : l.addressBook))),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new-contact',
        onPressed: _edit,
        icon: const Icon(Icons.person_add_alt),
        label: Text(widget.ownOnly ? l.newSenderAddress : l.newContact),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, Insets.sm),
            child: SearchBar(
              controller: _search,
              hintText: l.searchContacts,
              leading: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
              trailing: [
                if (_search.text.isNotEmpty)
                  IconButton(tooltip: l.clear, icon: const Icon(Icons.close), onPressed: () => setState(_search.clear)),
              ],
            ),
          ),
          Expanded(
            child: contacts.isEmpty
                ? EmptyState(
                    icon: Icons.contacts_outlined,
                    title: _search.text.isEmpty ? l.addressBookEmpty : l.noResults,
                    message: _search.text.isEmpty ? l.addressBookEmptyHint : null,
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(bottom: 96 + MediaQuery.paddingOf(context).bottom),
                    itemCount: contacts.length,
                    itemBuilder: (context, i) {
                      final c = contacts[i];
                      final a = c.address;
                      final subtitle = [
                        a.street,
                        [a.postalCode, a.city].where((s) => s.isNotEmpty).join(' '),
                      ].where((s) => s.trim().isNotEmpty).join(', ');
                      return ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            c.isOwn
                                ? Icons.home_outlined
                                : (a.company.isNotEmpty ? Icons.business : Icons.person_outline),
                          ),
                        ),
                        title: Text(a.displayName.isEmpty ? '—' : a.displayName),
                        subtitle: Text(c.isOwn ? '${l.ownAddress} · $subtitle' : subtitle, maxLines: 2),
                        trailing: IconButton(
                          tooltip: c.favorite ? l.removeFavorite : l.addFavorite,
                          icon: Icon(c.favorite ? Icons.star : Icons.star_border),
                          onPressed: () => ref.read(letterRepositoryProvider).setFavorite(c.id!, !c.favorite),
                        ),
                        onTap: widget.pick ? () => Navigator.of(context).pop(c) : () => _edit(c),
                        onLongPress: widget.pick ? () => _edit(c) : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Creates or edits an address book entry.
class ContactEditPage extends ConsumerStatefulWidget {
  const ContactEditPage({super.key, required this.contact});

  final Contact contact;

  @override
  ConsumerState<ContactEditPage> createState() => _ContactEditPageState();
}

class _ContactEditPageState extends ConsumerState<ContactEditPage> {
  final _form = GlobalKey<AddressFormState>();
  late bool _favorite = widget.contact.favorite;
  late bool _own = widget.contact.isOwn;

  Future<void> _save() async {
    final address = _form.currentState!.value;
    if (address.isEmpty) {
      showSnack(context, context.l10n.addressIncomplete);
      return;
    }
    await ref
        .read(letterRepositoryProvider)
        .saveContact(widget.contact.copyWith(address: address, favorite: _favorite, isOwn: _own));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.deleteContactTitle,
      message: widget.contact.address.displayName,
      confirmLabel: l.delete,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!ok) return;
    await ref.read(letterRepositoryProvider).deleteContact(widget.contact.id!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contact.id == null ? l.newContact : l.editContact),
        actions: [
          if (widget.contact.id != null)
            IconButton(tooltip: l.delete, icon: const Icon(Icons.delete_outline), onPressed: _delete),
          TextButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, MediaQuery.paddingOf(context).bottom + 24),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.home_outlined),
            title: Text(l.ownAddress),
            subtitle: Text(l.ownAddressHint),
            value: _own,
            onChanged: (v) => setState(() => _own = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.star_border),
            title: Text(l.navFavorites),
            value: _favorite,
            onChanged: (v) => setState(() => _favorite = v),
          ),
          const SizedBox(height: Insets.sm),
          AddressForm(key: _form, initial: widget.contact.address, sender: _own),
        ],
      ),
    );
  }
}

/// Edits a single address for one letter (sender or recipient), with the
/// option to store it in the address book. Returns the address.
class LetterAddressPage extends ConsumerStatefulWidget {
  const LetterAddressPage({super.key, required this.initial, required this.sender});

  final PostalAddress initial;
  final bool sender;

  @override
  ConsumerState<LetterAddressPage> createState() => _LetterAddressPageState();
}

class _LetterAddressPageState extends ConsumerState<LetterAddressPage> {
  final _form = GlobalKey<AddressFormState>();
  bool _saveToBook = false;

  Future<void> _done() async {
    final address = _form.currentState!.value;
    if (_saveToBook && !address.isEmpty) {
      await ref.read(letterRepositoryProvider).saveContact(Contact(address: address, isOwn: widget.sender));
    }
    if (mounted) Navigator.of(context).pop(address);
  }

  Future<void> _pick() async {
    final contact = await Navigator.of(context)
        .push<Contact>(MaterialPageRoute(builder: (_) => AddressBookPage(pick: true, ownOnly: widget.sender)));
    if (contact != null && mounted) Navigator.of(context).pop(contact.address);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sender ? l.letterSender : l.letterRecipient),
        actions: [TextButton(onPressed: _done, child: Text(l.apply))],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, MediaQuery.paddingOf(context).bottom + 24),
        children: [
          OutlinedButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.contacts_outlined),
            label: Text(l.fromAddressBook),
          ),
          const SizedBox(height: Insets.lg),
          AddressForm(key: _form, initial: widget.initial, sender: widget.sender),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _saveToBook,
            title: Text(l.saveToAddressBook),
            onChanged: (v) => setState(() => _saveToBook = v ?? false),
          ),
        ],
      ),
    );
  }
}

/// All address fields. [sender] shows phone/e-mail and "further details";
/// recipients get salutation, title, department and address supplement.
class AddressForm extends StatefulWidget {
  const AddressForm({super.key, required this.initial, required this.sender});

  final PostalAddress initial;
  final bool sender;

  @override
  State<AddressForm> createState() => AddressFormState();
}

class AddressFormState extends State<AddressForm> {
  late final Map<String, TextEditingController> _c = {
    for (final e in widget.initial.toJson().entries) e.key: TextEditingController(text: '${e.value}'),
  };
  late String _salutation = widget.initial.salutation;
  late String _country = widget.initial.country;

  TextEditingController _ctl(String key) => _c.putIfAbsent(key, TextEditingController.new);

  PostalAddress get value => PostalAddress(
    company: _ctl('company').text.trim(),
    salutation: _salutation,
    title: _ctl('title').text.trim(),
    firstName: _ctl('firstName').text.trim(),
    lastName: _ctl('lastName').text.trim(),
    department: _ctl('department').text.trim(),
    street: _ctl('street').text.trim(),
    addressExtra: _ctl('addressExtra').text.trim(),
    postalCode: _ctl('postalCode').text.trim(),
    city: _ctl('city').text.trim(),
    state: _ctl('state').text.trim(),
    country: _country,
    extra: _ctl('extra').text.trim(),
    phone: _ctl('phone').text.trim(),
    email: _ctl('email').text.trim(),
  );

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(String key, String label, {TextInputType? keyboard, IconData? icon, TextCapitalization? caps}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: Insets.md),
        child: TextField(
          controller: _ctl(key),
          keyboardType: keyboard,
          textCapitalization: caps ?? TextCapitalization.words,
          decoration: InputDecoration(labelText: label, prefixIcon: icon == null ? null : Icon(icon)),
        ),
      );

  Widget _row(List<Widget> children, {List<int>? flex}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, c) in children.indexed) ...[
        if (i > 0) const SizedBox(width: Insets.md),
        Expanded(flex: flex?[i] ?? 1, child: c),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final countries = ['', ...letterCountries.keys];
    final showState = const {'US', 'CA', 'AU', 'GB'}.contains(_country);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field('company', widget.sender ? l.addressCompany : l.addressCompanyOptional, icon: Icons.business),
        if (!widget.sender) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.md),
            child: DropdownButtonFormField<String>(
              initialValue: _salutation,
              decoration: InputDecoration(labelText: l.addressSalutation),
              items: [
                for (final key in const ['', 'mr', 'ms', 'mx'])
                  DropdownMenuItem(value: key, child: Text(salutationLabel(l, key))),
              ],
              onChanged: (v) => setState(() => _salutation = v ?? ''),
            ),
          ),
          _field('title', l.addressTitle),
        ],
        _row([_field('firstName', l.addressFirstName), _field('lastName', l.addressLastName)]),
        if (!widget.sender) _field('department', l.addressDepartment),
        _field('street', l.addressStreet, icon: Icons.signpost_outlined),
        if (!widget.sender) _field('addressExtra', l.addressExtraLine),
        _row(
          [
            _field(
              'postalCode',
              l.addressPostalCode,
              keyboard: TextInputType.streetAddress,
              caps: TextCapitalization.characters,
            ),
            _field('city', l.addressCity),
          ],
          flex: [2, 3],
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.md),
          child: DropdownButtonFormField<String>(
            initialValue: countries.contains(_country) ? _country : '',
            isExpanded: true,
            decoration: InputDecoration(labelText: l.addressCountry, prefixIcon: const Icon(Icons.public)),
            items: [for (final code in countries) DropdownMenuItem(value: code, child: Text(countryName(l, code)))],
            onChanged: (v) => setState(() => _country = v ?? ''),
          ),
        ),
        if (showState) _field('state', l.addressState),
        _field('extra', l.addressFurtherDetails, caps: TextCapitalization.sentences),
        if (widget.sender) ...[
          _field('phone', l.addressPhone, keyboard: TextInputType.phone, icon: Icons.phone_outlined),
          _field(
            'email',
            l.addressEmail,
            keyboard: TextInputType.emailAddress,
            icon: Icons.mail_outline,
            caps: TextCapitalization.none,
          ),
        ],
      ],
    );
  }
}
