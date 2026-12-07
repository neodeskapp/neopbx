import 'dart:async';

import '../../core/api/generated/neopbx_api.g.dart';
import '../../core/phone_systems/connection.dart';
import '../../core/platform/device_contacts.dart';
import '../../design/widgets/avatar.dart';
import 'dial_contacts.dart';
import 'matching.dart';
import 'number_format.dart';

/// Maps a server [PresenceEntry]'s line (or live `extension.presence` state)
/// and user status to the Quiet design presence mark. Matches
/// `web-ui/src/lib/webcaller/lamp.ts`.
PresenceKind presenceKindFor({required String line, required String status, required bool ringing}) {
  if (ringing ||
      line == 'ringing' ||
      line == 'in_call' ||
      line == 'on_call' ||
      line == 'calling' ||
      line == 'on_hold') {
    return PresenceKind.onCall;
  }
  if (line == 'offline') return PresenceKind.offline;
  if (status == 'dnd') return PresenceKind.doNotDisturb;
  if (status != 'available') return PresenceKind.away;
  return PresenceKind.available;
}

class _MergedEntry {
  _MergedEntry({required this.contact, required this.canonicalKey});

  DialContact contact;
  final String canonicalKey;
}

class _Snapshot {
  const _Snapshot({required this.contacts, required this.index, required this.lastDialled});

  final List<DialContact> contacts;
  final ContactSearchIndex index;
  final DialContact? lastDialled;
}

/// Real [DialContactsRepository] merging colleagues, personal and company
/// phonebooks, recent calls and on-device contacts (read with permission and
/// never uploaded).
class RealDialContactsRepository implements DialContactsRepository {
  RealDialContactsRepository({
    required this.connection,
    required this.deviceContacts,
    this.ownExtensionNumber,
    this.pageSize = 200,
    this.maxPerSource = 2000,
  });

  final ServerConnection? connection;
  final DeviceContacts deviceContacts;
  final String? ownExtensionNumber;
  final int pageSize;
  final int maxPerSource;

  _Snapshot? _snapshot;
  Future<_Snapshot>? _loading;
  int _generation = 0;

  /// Drops the cached index so the next search or redial lookup reloads.
  void invalidate() {
    _generation++;
    _snapshot = null;
    _loading = null;
  }

  /// Updates one colleague's live line presence in memory without refetching
  /// phonebooks or device contacts.
  void applyPresenceUpdate({required String extensionId, required String line, required bool ringing}) {
    final current = _snapshot;
    if (current == null) return;
    final targetId = 'ext:$extensionId';
    var changed = false;
    final updated = [
      for (final c in current.contacts)
        if (c.id == targetId)
          () {
            final next = presenceKindFor(line: line, status: _statusFromPresence(c.presence), ringing: ringing);
            if (next != c.presence) {
              changed = true;
              return DialContact(
                id: c.id,
                name: c.name,
                number: c.number,
                source: c.source,
                extension: c.extension,
                presence: next,
                presenceLabel: c.presenceLabel,
                recentRank: c.recentRank,
              );
            }
            return c;
          }()
        else
          c,
    ];
    if (!changed) return;
    final redial = current.lastDialled;
    final nextRedial = redial == null ? null : updated.where((c) => c.id == redial.id).firstOrNull ?? redial;
    _snapshot = _Snapshot(contacts: updated, index: ContactSearchIndex(updated), lastDialled: nextRedial);
  }

  static String _statusFromPresence(PresenceKind? kind) => switch (kind) {
    PresenceKind.doNotDisturb => 'dnd',
    PresenceKind.away => 'away',
    _ => 'available',
  };

  @override
  Future<List<DialContact>> candidates(String query) async {
    if (query.trim().isEmpty) return const [];
    final snapshot = await _ensureLoaded();
    return snapshot.index.search(query, limit: 12);
  }

  @override
  Future<DialContact?> lastDialled() async => (await _ensureLoaded()).lastDialled;

  Future<_Snapshot> _ensureLoaded() {
    final cached = _snapshot;
    if (cached != null) return Future.value(cached);
    final pending = _loading;
    if (pending != null) return pending;
    final gen = _generation;
    final future = _load().then((snap) {
      if (_generation == gen) {
        _snapshot = snap;
        _loading = null;
      }
      return snap;
    });
    _loading = future;
    return future;
  }

  Future<_Snapshot> _load() async {
    final api = connection?.api;

    // Load every source independently so a 403 or temporary failure on one
    // source never hides the others. Device contacts stay strictly in memory.
    final colleaguesFuture = api == null ? Future.value(const <PresenceEntry>[]) : _loadColleagues(api);
    final personalFuture = api == null ? Future.value(const <PhonebookEntry>[]) : _loadPhonebook(api, 'personal');
    final companyFuture = api == null ? Future.value(const <PhonebookEntry>[]) : _loadPhonebook(api, 'company');
    final recentFuture = api == null ? Future.value((ownExtId: '', calls: const <Call>[])) : _loadRecent(api);
    final deviceFuture = _loadDeviceContacts();

    final colleagues = await colleaguesFuture;
    final personal = await personalFuture;
    final company = await companyFuture;
    final recent = await recentFuture;
    final device = await deviceFuture;

    final byKey = <String, _MergedEntry>{};
    final ordered = <_MergedEntry>[];
    final extNumberById = <String, String>{};

    void addIfAbsent(DialContact contact) {
      final key = canonicalNumber(contact.number);
      if (key.isEmpty || byKey.containsKey(key)) return;
      final entry = _MergedEntry(contact: contact, canonicalKey: key);
      byKey[key] = entry;
      ordered.add(entry);
    }

    // 1. Colleagues (highest priority: carry extension and live presence).
    for (final p in colleagues) {
      if (p.number.isEmpty) continue;
      extNumberById[p.extensionId] = p.number;
      addIfAbsent(
        DialContact(
          id: 'ext:${p.extensionId}',
          name: p.name.isNotEmpty ? p.name : p.number,
          number: p.number,
          extension: p.number,
          source: DialSource.colleague,
          presence: presenceKindFor(line: p.line, status: p.status, ringing: p.ringing),
        ),
      );
    }

    // 2. Personal and company phonebooks.
    void addPhonebookEntries(List<PhonebookEntry> entries) {
      for (final entry in entries) {
        final name = _phonebookDisplayName(entry);
        for (var i = 0; i < entry.numbers.length; i++) {
          final raw = entry.numbers[i].number.trim();
          final dialable = normalizePastedNumber(raw);
          if (dialable.isEmpty) continue;
          addIfAbsent(
            DialContact(
              id: 'pb:${entry.id}:$i',
              name: name.isNotEmpty ? name : formatNumber(dialable),
              number: dialable,
              source: DialSource.phonebook,
            ),
          );
        }
      }
    }

    addPhonebookEntries(personal);
    addPhonebookEntries(company);

    // 3. Phone's own contacts (read on device with permission, never uploaded).
    for (final c in device) {
      for (var i = 0; i < c.numbers.length; i++) {
        final dialable = normalizePastedNumber(c.numbers[i].number);
        if (dialable.isEmpty) continue;
        addIfAbsent(
          DialContact(
            id: 'dev:${c.id}:$i',
            name: c.name.isNotEmpty ? c.name : formatNumber(dialable),
            number: dialable,
            source: DialSource.device,
          ),
        );
      }
    }

    // 4. Recent calls: boost existing contacts and add unknown recent numbers.
    DialContact? lastDialled;
    String? lastDialledKey;
    final seenRecentKeys = <String>{};
    var nextRank = 0;

    for (final call in recent.calls) {
      final outgoing = _isOutgoing(call, recent.ownExtId);
      final hidden = call.anonymous && !outgoing;
      if (hidden) continue;
      final rawNumber = outgoing
          ? (call.toNumber.isNotEmpty ? call.toNumber : (extNumberById[call.toExtensionId] ?? ''))
          : (call.fromNumber.isNotEmpty ? call.fromNumber : (extNumberById[call.fromExtensionId] ?? ''));
      final dialable = normalizePastedNumber(rawNumber);
      if (dialable.isEmpty) continue;
      final key = canonicalNumber(dialable);
      if (key.isEmpty) continue;

      final rawName = (outgoing ? call.toName : call.fromName).trim();
      final fallbackName = rawName.isNotEmpty ? rawName : formatNumber(dialable);

      if (outgoing && lastDialled == null) {
        lastDialledKey = key;
        lastDialled = DialContact(
          id: 'recent:${call.id}',
          name: fallbackName,
          number: dialable,
          source: DialSource.recent,
          recentRank: 0,
        );
      }

      if (seenRecentKeys.add(key) && nextRank < 20) {
        final rank = nextRank++;
        final existing = byKey[key];
        if (existing != null) {
          final c = existing.contact;
          existing.contact = DialContact(
            id: c.id,
            name: c.name,
            number: c.number,
            source: c.source,
            extension: c.extension,
            presence: c.presence,
            presenceLabel: c.presenceLabel,
            recentRank: rank,
          );
        } else {
          final entry = _MergedEntry(
            canonicalKey: key,
            contact: DialContact(
              id: 'recent:${call.id}',
              name: fallbackName,
              number: dialable,
              source: DialSource.recent,
              recentRank: rank,
            ),
          );
          byKey[key] = entry;
          ordered.add(entry);
        }
      }
    }

    if (lastDialledKey != null && byKey.containsKey(lastDialledKey)) {
      lastDialled = byKey[lastDialledKey]!.contact;
    }

    final contacts = [for (final e in ordered) e.contact];
    return _Snapshot(contacts: contacts, index: ContactSearchIndex(contacts), lastDialled: lastDialled);
  }

  bool _isOutgoing(Call call, String ownExtId) {
    if (ownExtId.isNotEmpty) return call.fromExtensionId == ownExtId;
    if (ownExtensionNumber != null && ownExtensionNumber!.isNotEmpty && call.fromNumber == ownExtensionNumber) {
      return true;
    }
    return call.direction == 'outbound';
  }

  static String _phonebookDisplayName(PhonebookEntry entry) {
    if (entry.displayName.trim().isNotEmpty) return entry.displayName.trim();
    final full = '${entry.firstName} ${entry.lastName}'.trim();
    if (full.isNotEmpty) return full;
    return entry.company.trim();
  }

  Future<List<PresenceEntry>> _loadColleagues(NeoPbxApi api) async {
    try {
      final out = <PresenceEntry>[];
      var offset = 0;
      while (out.length < maxPerSource) {
        final page = await api.listPresence(limit: pageSize, offset: offset);
        out.addAll(page.items);
        if (page.items.isEmpty || out.length >= page.total) break;
        offset += page.items.length;
      }
      return out;
    } on Object {
      return const [];
    }
  }

  Future<List<PhonebookEntry>> _loadPhonebook(NeoPbxApi api, String scope) async {
    try {
      final out = <PhonebookEntry>[];
      var offset = 0;
      while (out.length < maxPerSource) {
        final page = await api.listPhonebook(scope: scope, limit: pageSize, offset: offset);
        out.addAll(page.items);
        if (page.items.isEmpty || out.length >= page.total) break;
        offset += page.items.length;
      }
      return out;
    } on Object {
      return const [];
    }
  }

  Future<({String ownExtId, List<Call> calls})> _loadRecent(NeoPbxApi api) async {
    var ownExtId = '';
    try {
      final profile = await api.getWebCallerProfile();
      ownExtId = profile.extension?.id ?? '';
    } on Object {
      ownExtId = '';
    }
    try {
      final page = await api.listCalls(extensionId: ownExtId.isEmpty ? null : ownExtId, limit: 100);
      return (ownExtId: ownExtId, calls: page.items);
    } on Object {
      return (ownExtId: ownExtId, calls: const <Call>[]);
    }
  }

  Future<List<DeviceContact>> _loadDeviceContacts() async {
    try {
      if (await deviceContacts.permissionStatus() != ContactsPermission.granted) {
        return const [];
      }
      return await deviceContacts.readAll();
    } on Object {
      return const [];
    }
  }
}
