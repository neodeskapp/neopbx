import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/licences.dart';
import 'core/storage/stores.dart';
import 'features/push/push_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  final container = ProviderContainer(
    // Riverpod tries a failed provider again by itself; the app shows the
    // failure instead and lets the person try again.
    retry: (retryCount, error) => null,
    overrides: [
      secretStoreProvider.overrideWithValue(PlatformSecretStore()),
      preferencesProvider.overrideWithValue(PlatformPreferencesStore()),
    ],
  );
  // A push may start the app with no screen (a call on a locked phone): push
  // and calls run with the app, not with a screen.
  container.read(pushServiceProvider);
  runApp(UncontrolledProviderScope(container: container, child: const NeoPbxApp()));
}
