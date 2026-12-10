import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/app/router.dart';
import 'package:neopbx/core/storage/linux_secret_store.dart';
import 'package:neopbx/core/storage/stores.dart';

import '../support/harness.dart';

/// The computer's keyring, locked until [locked] is false.
class _LockedKeyring implements SecretStore {
  _LockedKeyring(this.inner);

  final SecretStore inner;
  bool locked = true;

  Future<T> _open<T>(Future<T> Function() f) =>
      locked ? Future.error(const SecretStoreException(SecretStoreFailure.locked)) : f();

  @override
  Future<String?> read(String key) => _open(() => inner.read(key));

  @override
  Future<void> write(String key, String value) => _open(() => inner.write(key, value));

  @override
  Future<void> delete(String key) => _open(() => inner.delete(key));
}

void main() {
  testWidgets('a locked keyring at the start says so, keeps the sign-in and can be tried again', (tester) async {
    final (_, secrets) = storesWith([fernhill()]);
    final keyring = _LockedKeyring(secrets);
    final container = await pumpApp(tester, overrides: [secretStoreProvider.overrideWithValue(keyring)]);
    expect(find.textContaining('no keyring to keep your sign-in safe'), findsOneWidget);

    keyring.locked = false;
    await tester.tap(find.byKey(const ValueKey('keyring-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('keyring-retry')), findsNothing);
    expect(container.read(phoneSystemsProvider).value?.systems.single.signedIn, isTrue);
    expect(container.read(routerProvider).state.uri.path, isNot('/'));
  });
}
