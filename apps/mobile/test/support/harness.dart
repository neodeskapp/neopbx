import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/app.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/core/phone_systems/phone_systems_repository.dart';
import 'package:neopbx/core/storage/stores.dart';

/// A phone system of the sample company, signed in.
PhoneSystem fernhill({bool signedIn = true}) => PhoneSystem(
  id: 'fernhill',
  address: ServerAddress.parse('pbx.fernhill.example')!.$1!,
  name: 'Fernhill IT',
  version: '0.0.92',
  username: 'e2e_owner',
  displayName: 'Clara Fernhill',
  extension: '200',
  signedIn: signedIn,
);

/// Stores that already hold [systems], the first one active.
(MemoryPreferencesStore, MemorySecretStore) storesWith(List<PhoneSystem> systems) {
  final prefs = MemoryPreferencesStore({
    PhoneSystemsRepository.key: jsonEncode({
      'systems': [for (final s in systems) s.toJson()],
      'active': systems.isEmpty ? null : systems.first.id,
    }),
  });
  final secrets = MemorySecretStore({
    for (final s in systems)
      if (s.signedIn) s.sessionKey: jsonEncode({'neopbx.sid': 'x' * 64}),
  });
  return (prefs, secrets);
}

/// Pumps the whole app at [size] with [systems] on the phone.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  List<PhoneSystem>? systems,
  Size size = const Size(390, 844),
  List<Override> overrides = const [],
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final (prefs, secrets) = storesWith(systems ?? [fernhill()]);
  final container = ProviderContainer(
    retry: (count, error) => null,
    overrides: [
      preferencesProvider.overrideWithValue(prefs),
      secretStoreProvider.overrideWithValue(secrets),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const NeoPbxApp()));
  await tester.pumpAndSettle();
  return container;
}
