import '../../core/api/api_caller.dart';
import '../../core/phone_systems/connection.dart';
import 'contacts_models.dart';

/// Reads the phone system's company and personal phonebooks.
abstract interface class ContactsRepository {
  Future<PhonebookSnapshot> loadPhonebook({String? search});

  Future<ContactRecord?> getPhonebookEntry(String id);
}

/// Real [ContactsRepository] backed by `/api/phonebook` and `/api/phonebook/{id}`.
class ServerContactsRepository implements ContactsRepository {
  const ServerContactsRepository({required this.connection, this.limit = 200});

  final ServerConnection? connection;
  final int limit;

  @override
  Future<PhonebookSnapshot> loadPhonebook({String? search}) async {
    final api = connection?.api;
    if (api == null) return PhonebookSnapshot.empty;
    final trimmed = search?.trim();
    final query = (trimmed == null || trimmed.isEmpty) ? null : trimmed;

    Object? companyError;
    Object? personalError;
    List<ContactRecord> company = const [];
    List<ContactRecord> personal = const [];
    var companyTotal = 0;
    var personalTotal = 0;

    final results = await Future.wait<void>([
      () async {
        try {
          final page = await api.listPhonebook(scope: 'company', search: query, limit: limit);
          company = [for (final e in page.items) ContactRecord.fromPhonebookEntry(e)];
          companyTotal = page.total;
        } on Object catch (e) {
          companyError = e;
        }
      }(),
      () async {
        try {
          final page = await api.listPhonebook(scope: 'personal', search: query, limit: limit);
          personal = [for (final e in page.items) ContactRecord.fromPhonebookEntry(e)];
          personalTotal = page.total;
        } on Object catch (e) {
          personalError = e;
        }
      }(),
    ]);
    assert(results.length == 2);

    // If only the company scope is forbidden (no phonebook.view), still show
    // the person's own personal phonebook. If both fail, surface the error.
    if (companyError != null && personalError != null) {
      throw companyError!;
    }
    if (personalError != null && !(companyError is ApiException && (companyError! as ApiException).status == 403)) {
      throw personalError!;
    }
    if (companyError != null && !(companyError is ApiException && (companyError! as ApiException).status == 403)) {
      throw companyError!;
    }

    return PhonebookSnapshot(
      company: List.unmodifiable(company),
      personal: List.unmodifiable(personal),
      companyTotal: companyTotal,
      personalTotal: personalTotal,
    );
  }

  @override
  Future<ContactRecord?> getPhonebookEntry(String id) async {
    final api = connection?.api;
    if (api == null) return null;
    final cleanId = id.startsWith('pb:') ? id.substring(3) : id;
    if (cleanId.isEmpty) return null;
    try {
      final entry = await api.getPhonebookEntry(id: cleanId);
      return ContactRecord.fromPhonebookEntry(entry);
    } on ApiException catch (e) {
      if (e.status == 404) return null;
      rethrow;
    }
  }
}

/// In-memory [ContactsRepository] for tests and the gallery.
class FakeContactsRepository implements ContactsRepository {
  FakeContactsRepository({this.snapshot = PhonebookSnapshot.empty, this.error});

  factory FakeContactsRepository.empty() => FakeContactsRepository();

  factory FakeContactsRepository.sample() => FakeContactsRepository(
    snapshot: const PhonebookSnapshot(
      company: [
        ContactRecord(
          id: 'pb:101',
          serverId: '101',
          name: 'Kanzlei Voss & Partner',
          origin: ContactOrigin.company,
          company: 'Kanzlei Voss & Partner',
          email: 'post@voss-partner.example',
          numbers: [
            ContactNumber(number: '+493023125682', kind: 'work'),
            ContactNumber(number: '+493023125689', kind: 'fax'),
          ],
        ),
        ContactRecord(
          id: 'pb:102',
          serverId: '102',
          name: 'Nordlicht Bäckerei',
          origin: ContactOrigin.company,
          company: 'Nordlicht Bäckerei',
          email: 'bestellung@nordlicht.example',
          numbers: [
            ContactNumber(number: '+493023125417', kind: 'work'),
            ContactNumber(number: '+493023125418', kind: 'mobile'),
          ],
        ),
        ContactRecord(
          id: 'pb:103',
          serverId: '103',
          name: 'Praxis Dr. Albrecht',
          origin: ContactOrigin.company,
          company: 'Praxis Dr. Albrecht',
          numbers: [ContactNumber(number: '03023125234', kind: 'work')],
        ),
      ],
      personal: [
        ContactRecord(
          id: 'pb:201',
          serverId: '201',
          name: 'Greta Hansen',
          origin: ContactOrigin.personal,
          company: 'Nordlicht Bäckerei',
          email: 'greta@nordlicht.example',
          numbers: [
            ContactNumber(number: '+493023125420', kind: 'mobile'),
            ContactNumber(number: '+493023125421', kind: 'home'),
          ],
        ),
      ],
      companyTotal: 3,
      personalTotal: 1,
    ),
  );

  final PhonebookSnapshot snapshot;
  final Object? error;
  final List<String?> searchQueries = [];

  @override
  Future<PhonebookSnapshot> loadPhonebook({String? search}) async {
    searchQueries.add(search);
    if (error != null) throw error!;
    final q = search?.trim() ?? '';
    if (q.isEmpty) return snapshot;
    final company = snapshot.company.where((c) => c.matches(q)).toList();
    final personal = snapshot.personal.where((c) => c.matches(q)).toList();
    return PhonebookSnapshot(
      company: List.unmodifiable(company),
      personal: List.unmodifiable(personal),
      companyTotal: company.length,
      personalTotal: personal.length,
    );
  }

  @override
  Future<ContactRecord?> getPhonebookEntry(String id) async {
    if (error != null) throw error!;
    return snapshot.byId(id);
  }
}
