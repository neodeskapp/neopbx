import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../api/server_address.dart';

/// A phone system the app knows, with the one account signed in there.
/// Everything here is no secret; the session is in the SecretStore under
/// [sessionKey].
@immutable
class PhoneSystem {
  const PhoneSystem({
    required this.id,
    required this.address,
    required this.name,
    this.version = '',
    this.username = '',
    this.displayName = '',
    this.extension = '',
    this.signedIn = false,
  });

  /// Reads what [toJson] wrote; null when it no longer reads.
  static PhoneSystem? fromJson(Map<String, Object?> json, {bool allowPlainHttp = false}) {
    final address = ServerAddress.stored(json['address'] as String? ?? '', allowPlainHttp: allowPlainHttp);
    final id = json['id'];
    if (address == null || id is! String || id.isEmpty) return null;
    return PhoneSystem(
      id: id,
      address: address,
      name: json['name'] as String? ?? address.display,
      version: json['version'] as String? ?? '',
      username: json['username'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      extension: json['extension'] as String? ?? '',
      signedIn: json['signed_in'] as bool? ?? false,
    );
  }

  /// Random and local to this phone; never sent anywhere.
  final String id;
  final ServerAddress address;

  /// The server's name ("Fernhill IT"), or its host until it is known.
  final String name;

  /// The server's version when it was last checked.
  final String version;
  final String username;

  /// The person's name there ("Clara Fernhill").
  final String displayName;

  /// The person's extension there ("200"), empty without one.
  final String extension;

  /// A session is stored for it.
  final bool signedIn;

  /// The key of its session in the SecretStore.
  String get sessionKey => 'session.$id';

  PhoneSystem copyWith({
    String? name,
    String? version,
    String? username,
    String? displayName,
    String? extension,
    bool? signedIn,
  }) => PhoneSystem(
    id: id,
    address: address,
    name: name ?? this.name,
    version: version ?? this.version,
    username: username ?? this.username,
    displayName: displayName ?? this.displayName,
    extension: extension ?? this.extension,
    signedIn: signedIn ?? this.signedIn,
  );

  /// The same phone system under another id (signing in again to one the
  /// app has).
  PhoneSystem withId(String newId) => PhoneSystem(
    id: newId,
    address: address,
    name: name,
    version: version,
    username: username,
    displayName: displayName,
    extension: extension,
    signedIn: signedIn,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'address': address.origin,
    'name': name,
    'version': version,
    'username': username,
    'display_name': displayName,
    'extension': extension,
    'signed_in': signedIn,
  };

  @override
  bool operator ==(Object other) => other is PhoneSystem && jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

/// The phone systems on this phone and the one the app shows.
@immutable
class PhoneSystems {
  const PhoneSystems(this.systems, this.activeId);

  static const empty = PhoneSystems([], null);

  final List<PhoneSystem> systems;
  final String? activeId;

  PhoneSystem? get active {
    for (final s in systems) {
      if (s.id == activeId) return s;
    }
    return systems.isEmpty ? null : systems.first;
  }

  PhoneSystem? byId(String id) {
    for (final s in systems) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// The one at [address], if the app has it.
  PhoneSystem? byAddress(ServerAddress address) {
    for (final s in systems) {
      if (s.address == address) return s;
    }
    return null;
  }
}
