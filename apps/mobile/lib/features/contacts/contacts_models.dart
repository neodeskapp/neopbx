import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/neopbx_api.g.dart';
import '../../core/platform/device_contacts.dart';
import '../dialpad/number_format.dart';

/// Which section of the Contacts tab is open.
enum ContactsSection {
  /// The phone system's company and personal phonebooks.
  phonebook,

  /// Contacts stored in the phone's own address book (never uploaded).
  phone,
}

/// Where a [ContactRecord] comes from.
enum ContactOrigin { company, personal, phone }

/// One phone number on a [ContactRecord].
@immutable
class ContactNumber {
  const ContactNumber({required this.number, this.kind = ''});

  final String number;

  /// Standard phonebook kind (`work`, `mobile`, `home`, `fax`, `other`) or
  /// the label from the phone's address book.
  final String kind;

  bool get isFax => kind.trim().toLowerCase() == 'fax';
}

/// A contact from the phone system's phonebook or the phone's own address book.
@immutable
class ContactRecord {
  const ContactRecord({
    required this.id,
    required this.name,
    required this.origin,
    required this.numbers,
    this.serverId,
    this.company = '',
    this.email = '',
  });

  factory ContactRecord.fromPhonebookEntry(PhonebookEntry entry) {
    final numbers = [
      for (final n in entry.numbers)
        if (n.number.trim().isNotEmpty) ContactNumber(number: n.number.trim(), kind: n.kind),
    ];
    var name = entry.displayName.trim();
    if (name.isEmpty) {
      name = '${entry.firstName} ${entry.lastName}'.trim();
    }
    if (name.isEmpty) {
      name = entry.company.trim();
    }
    if (name.isEmpty && numbers.isNotEmpty) {
      name = formatNumber(numbers.first.number);
    }
    return ContactRecord(
      id: 'pb:${entry.id}',
      serverId: entry.id,
      name: name,
      origin: entry.scope == 'personal' ? ContactOrigin.personal : ContactOrigin.company,
      company: entry.company.trim(),
      email: entry.email.trim(),
      numbers: List.unmodifiable(numbers),
    );
  }

  factory ContactRecord.fromDeviceContact(DeviceContact contact) => ContactRecord(
    id: 'phone:${contact.id}',
    name: contact.name.trim(),
    origin: ContactOrigin.phone,
    numbers: List.unmodifiable([
      for (final n in contact.numbers)
        if (n.number.trim().isNotEmpty) ContactNumber(number: n.number.trim(), kind: n.label),
    ]),
  );

  final String id;

  /// The server's phonebook entry id, or null for an on-device contact.
  final String? serverId;
  final String name;
  final ContactOrigin origin;
  final String company;
  final String email;
  final List<ContactNumber> numbers;

  /// The first non-fax number that can be dialled, or null if none.
  ContactNumber? get primaryCallableNumber {
    for (final n in numbers) {
      if (!n.isFax && n.number.trim().isNotEmpty) return n;
    }
    return null;
  }

  /// Whether [query] matches the contact's name, company, email or any number.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (name.toLowerCase().contains(q)) return true;
    if (company.toLowerCase().contains(q)) return true;
    if (email.toLowerCase().contains(q)) return true;
    final digits = dialDigits(q);
    for (final n in numbers) {
      if (n.number.toLowerCase().contains(q)) return true;
      if (digits.isNotEmpty && dialDigits(n.number).contains(digits)) return true;
    }
    return false;
  }
}

/// Company and personal phonebook entries visible to the signed-in person.
@immutable
class PhonebookSnapshot {
  const PhonebookSnapshot({
    required this.company,
    required this.personal,
    this.companyTotal = 0,
    this.personalTotal = 0,
  });

  static const empty = PhonebookSnapshot(company: [], personal: []);

  final List<ContactRecord> company;
  final List<ContactRecord> personal;
  final int companyTotal;
  final int personalTotal;

  bool get isEmpty => company.isEmpty && personal.isEmpty;

  bool get hasMore => companyTotal > company.length || personalTotal > personal.length;

  int get shownCount => company.length + personal.length;

  List<ContactRecord> get all => [...company, ...personal];

  ContactRecord? byId(String id) {
    for (final c in company) {
      if (c.id == id || c.serverId == id) return c;
    }
    for (final c in personal) {
      if (c.id == id || c.serverId == id) return c;
    }
    return null;
  }
}
