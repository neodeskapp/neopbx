import 'dart:convert';

import '../api/app_session.dart';
import '../api/cookie_jar.dart';
import '../storage/stores.dart';
import 'phone_system.dart';

/// Where the phone systems live: the list and the active one in the
/// preferences, each session in the secret store.
class PhoneSystemsRepository {
  PhoneSystemsRepository({required this.preferences, required this.secrets, this.allowPlainHttp = false});

  /// The preference that holds the list.
  static const key = 'phone_systems';

  final PreferencesStore preferences;
  final SecretStore secrets;
  final bool allowPlainHttp;

  Future<PhoneSystems> load() async {
    final raw = await preferences.getString(key);
    if (raw == null || raw.isEmpty) return PhoneSystems.empty;
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      final list = <PhoneSystem>[];
      for (final item in (json['systems'] as List<Object?>?) ?? const []) {
        if (item is! Map<String, Object?>) continue;
        final system = PhoneSystem.fromJson(item, allowPlainHttp: allowPlainHttp);
        if (system != null) list.add(system);
      }
      return PhoneSystems(List.unmodifiable(list), json['active'] as String?);
    } on Object {
      return PhoneSystems.empty;
    }
  }

  Future<void> save(PhoneSystems value) => preferences.setString(
    key,
    jsonEncode({
      'systems': [for (final s in value.systems) s.toJson()],
      'active': value.activeId,
    }),
  );

  Future<AppSessionCredentials?> appSession(PhoneSystem system) async =>
      AppSessionCredentials.decode(await secrets.read(system.sessionKey));

  Future<bool> hasLegacyCookieSession(PhoneSystem system) async =>
      AppSessionCredentials.isLegacyCookieSession(await secrets.read(system.sessionKey));

  Future<void> saveAppSession(PhoneSystem system, AppSessionCredentials session) =>
      secrets.write(system.sessionKey, session.encode());

  Future<CookieJar> session(PhoneSystem system) async => CookieJar.decode(await secrets.read(system.sessionKey));

  Future<void> saveSession(PhoneSystem system, CookieJar cookies) async {
    if (cookies.hasSession) {
      await secrets.write(system.sessionKey, cookies.encode());
    } else {
      await secrets.delete(system.sessionKey);
    }
  }

  Future<void> forgetSession(PhoneSystem system) => secrets.delete(system.sessionKey);
}
