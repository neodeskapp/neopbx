import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/cookie_jar.dart';

import '../support/harness.dart';

void main() {
  ProviderContainer containerWith(List<Object> systems) {
    final (prefs, secrets) = storesWith(systems.cast());
    final c = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs), secretStoreProvider.overrideWithValue(secrets)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('a signed-in phone system has a connection with its stored session', () async {
    final c = containerWith([fernhill()]);
    final connection = await c.read(connectionProvider('fernhill').future);
    expect(connection, isNotNull);
    expect(connection!.address.origin, 'https://pbx.fernhill.example');
    expect(connection.cookies.hasSession, isTrue);
    expect(await c.read(activeConnectionProvider.future), isNotNull);
  });

  test('a signed-out or unknown phone system has none', () async {
    final c = containerWith([fernhill(signedIn: false)]);
    expect(await c.read(connectionProvider('fernhill').future), isNull);
    expect(await c.read(connectionProvider('nobody').future), isNull);
  });

  test('the list and the active one survive a new start', () async {
    final c = containerWith([fernhill()]);
    final systems = await c.read(phoneSystemsProvider.future);
    expect(systems.active!.name, 'Fernhill IT');
    await c.read(phoneSystemsProvider.notifier).markSignedOut('fernhill');
    final again = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(c.read(preferencesProvider)),
        secretStoreProvider.overrideWithValue(c.read(secretStoreProvider)),
      ],
    );
    addTearDown(again.dispose);
    final reloaded = await again.read(phoneSystemsProvider.future);
    expect(reloaded.active!.signedIn, isFalse);
    expect(await again.read(secretStoreProvider).read(fernhill().sessionKey), isNull);
  });

  test('signing in as another account on the same server reloads connectionProvider', () async {
    final c = containerWith([fernhill()]);
    final first = await c.read(connectionProvider('fernhill').future);
    expect(first, isNotNull);
    final firstHeader = first!.cookies.header;
    expect(firstHeader, isNotEmpty);
    expect(firstHeader, isNot('neopbx.sid=ada-session'));

    // Keep connectionProvider alive while the user signs in as a second account
    // on the same server address without signing out first.
    final sub = c.listen(connectionProvider('fernhill'), (_, _) {});
    addTearDown(sub.close);

    final secondSystem = fernhill().copyWith(username: 'ada');
    await c.read(phoneSystemsProvider.notifier).add(secondSystem, CookieJar({'neopbx.sid': 'ada-session'}));

    final second = await c.read(connectionProvider('fernhill').future);
    expect(second, isNotNull);
    expect(second, isNot(same(first)));
    expect(second!.cookies.header, 'neopbx.sid=ada-session');
  });
}
