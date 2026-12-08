import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/platform/device_contacts.dart';
import '../dialpad/dial_controller.dart';
import 'contacts_models.dart';
import 'contacts_repository.dart';

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  final system = ref.watch(activeSystemProvider);
  final connection = (system == null || !system.signedIn) ? null : ref.watch(connectionProvider(system.id)).value;
  return ServerContactsRepository(connection: connection);
});

/// UI state of the Contacts tab.
@immutable
class ContactsState {
  const ContactsState({
    required this.phonebook,
    this.section = ContactsSection.phonebook,
    this.query = '',
    this.phonePermission,
    this.phoneContacts = const [],
    this.phoneLoading = false,
    this.selectedContactId,
  });

  final PhonebookSnapshot phonebook;
  final ContactsSection section;
  final String query;

  /// Null until the person opens the "On this phone" section.
  final ContactsPermission? phonePermission;
  final List<ContactRecord> phoneContacts;
  final bool phoneLoading;
  final String? selectedContactId;

  List<ContactRecord> get filteredCompany => [
    for (final c in phonebook.company)
      if (c.matches(query)) c,
  ];

  List<ContactRecord> get filteredPersonal => [
    for (final c in phonebook.personal)
      if (c.matches(query)) c,
  ];

  List<ContactRecord> get filteredPhoneContacts => [
    for (final c in phoneContacts)
      if (c.matches(query)) c,
  ];

  List<ContactRecord> get activeList => switch (section) {
    ContactsSection.phonebook => [...filteredCompany, ...filteredPersonal],
    ContactsSection.phone => filteredPhoneContacts,
  };

  ContactRecord? byId(String id) {
    final fromPhonebook = phonebook.byId(id);
    if (fromPhonebook != null) return fromPhonebook;
    for (final c in phoneContacts) {
      if (c.id == id) return c;
    }
    return null;
  }

  ContactsState copyWith({
    PhonebookSnapshot? phonebook,
    ContactsSection? section,
    String? query,
    ContactsPermission? phonePermission,
    List<ContactRecord>? phoneContacts,
    bool? phoneLoading,
    String? selectedContactId,
    bool clearSelection = false,
  }) => ContactsState(
    phonebook: phonebook ?? this.phonebook,
    section: section ?? this.section,
    query: query ?? this.query,
    phonePermission: phonePermission ?? this.phonePermission,
    phoneContacts: phoneContacts ?? this.phoneContacts,
    phoneLoading: phoneLoading ?? this.phoneLoading,
    selectedContactId: clearSelection ? null : (selectedContactId ?? this.selectedContactId),
  );
}

class _ContactsResumeObserver with WidgetsBindingObserver {
  _ContactsResumeObserver(this._onResume);

  final VoidCallback _onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }
}

final contactsProvider = AsyncNotifierProvider<ContactsController, ContactsState>(ContactsController.new);

class ContactsController extends AsyncNotifier<ContactsState> {
  Timer? _searchDebounce;
  int _searchGen = 0;
  String _loadedPhonebookQuery = '';

  @override
  Future<ContactsState> build() async {
    ref.watch(activeSystemProvider.select((s) => (s?.id, s?.signedIn, s?.username)));
    final repo = ref.watch(contactsRepositoryProvider);
    ref.onDispose(() => _searchDebounce?.cancel());

    try {
      final binding = WidgetsBinding.instance;
      final observer = _ContactsResumeObserver(() => unawaited(_refreshPhonePermissionIfOpened()));
      binding.addObserver(observer);
      ref.onDispose(() => binding.removeObserver(observer));
    } on FlutterError {
      // Pure Dart unit tests run without a WidgetsBinding.
    }

    _loadedPhonebookQuery = '';
    final snapshot = await repo.loadPhonebook();
    return ContactsState(phonebook: snapshot);
  }

  /// Switches between the phonebook and the phone's own contacts. Checking
  /// device contacts permission happens only when the person opens the phone
  /// section.
  Future<void> setSection(ContactsSection section) async {
    final current = state.value;
    if (current == null || current.section == section) return;
    _searchDebounce?.cancel();
    state = AsyncData(current.copyWith(section: section, clearSelection: true));
    if (section == ContactsSection.phone && current.phonePermission == null) {
      await _loadPhoneSection();
    } else if (section == ContactsSection.phonebook && current.query.trim() != _loadedPhonebookQuery) {
      await _searchPhonebook(current.query, ++_searchGen);
    }
  }

  Future<void> _loadPhoneSection() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(phoneLoading: true));
    final deviceContacts = ref.read(deviceContactsProvider);
    final perm = await deviceContacts.permissionStatus();
    if (!ref.mounted) return;
    if (perm != ContactsPermission.granted) {
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(latest.copyWith(phonePermission: perm, phoneContacts: const [], phoneLoading: false));
      return;
    }
    final raw = await deviceContacts.readAll();
    if (!ref.mounted) return;
    final latest = state.value;
    if (latest == null) return;
    final sorted = [for (final c in raw) ContactRecord.fromDeviceContact(c)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = AsyncData(
      latest.copyWith(phonePermission: perm, phoneContacts: List.unmodifiable(sorted), phoneLoading: false),
    );
  }

  /// Requests OS contacts permission from the explicit prompt in the phone
  /// contacts section, then loads contacts locally on the device.
  Future<void> requestPhonePermission() async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(phoneLoading: true));
    final deviceContacts = ref.read(deviceContactsProvider);
    final perm = await deviceContacts.requestPermission();
    if (!ref.mounted) return;
    if (perm != ContactsPermission.granted) {
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(latest.copyWith(phonePermission: perm, phoneContacts: const [], phoneLoading: false));
      return;
    }
    final raw = await deviceContacts.readAll();
    if (!ref.mounted) return;
    final latest = state.value;
    if (latest == null) return;
    final sorted = [for (final c in raw) ContactRecord.fromDeviceContact(c)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = AsyncData(
      latest.copyWith(phonePermission: perm, phoneContacts: List.unmodifiable(sorted), phoneLoading: false),
    );
    // Keep dial pad suggestions in sync once permission is granted.
    ref.invalidate(dialContactsProvider);
  }

  Future<void> _refreshPhonePermissionIfOpened() async {
    final current = state.value;
    if (current == null || current.phonePermission == null) return;
    final deviceContacts = ref.read(deviceContactsProvider);
    final perm = await deviceContacts.permissionStatus();
    if (!ref.mounted) return;
    if (perm != current.phonePermission) {
      await _loadPhoneSection();
    }
  }

  void setQuery(String query) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(query: query));
    if (current.section != ContactsSection.phonebook) return;
    _searchDebounce?.cancel();
    final gen = ++_searchGen;
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      unawaited(_searchPhonebook(query, gen));
    });
  }

  Future<void> _searchPhonebook(String query, int gen) async {
    final repo = ref.read(contactsRepositoryProvider);
    final trimmed = query.trim();
    try {
      final snapshot = await repo.loadPhonebook(search: trimmed.isEmpty ? null : trimmed);
      if (!ref.mounted || gen != _searchGen) return;
      final current = state.value;
      if (current == null) return;
      _loadedPhonebookQuery = trimmed;
      state = AsyncData(current.copyWith(phonebook: snapshot));
    } on Object {
      // Keep current results when a background search fails.
    }
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current == null) {
      ref.invalidateSelf();
      return;
    }
    if (current.section == ContactsSection.phone) {
      await _loadPhoneSection();
      return;
    }
    final repo = ref.read(contactsRepositoryProvider);
    final q = current.query.trim();
    final snapshot = await repo.loadPhonebook(search: q.isEmpty ? null : q);
    if (!ref.mounted) return;
    final latest = state.value;
    if (latest == null) return;
    _loadedPhonebookQuery = q;
    state = AsyncData(latest.copyWith(phonebook: snapshot));
  }

  void selectContact(String? id) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedContactId: id, clearSelection: id == null));
  }
}

/// Resolves one contact for `/contacts/:id`, preferring the loaded list and
/// falling back to `GET /api/phonebook/{id}` for deep links.
final contactDetailProvider = FutureProvider.family<ContactRecord?, String>((ref, id) async {
  final loaded = ref.watch(contactsProvider).value;
  final cached = loaded?.byId(id);
  if (cached != null) return cached;
  if (id.startsWith('phone:')) return null;
  return ref.read(contactsRepositoryProvider).getPhonebookEntry(id);
});
