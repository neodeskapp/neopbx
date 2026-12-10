import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/licences.dart';
import 'core/storage/stores.dart';
import 'features/car/car_wiring.dart';
import 'features/desktop/desktop_providers.dart';
import 'features/push/push_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  final container = createAppContainer();
  runApp(UncontrolledProviderScope(container: container, child: const NeoPbxApp()));
}

/// The app's providers with the platform's stores. A push may start the app
/// with no screen (a call on a locked phone), so push and calls start here,
/// with the app, not with a screen.
ProviderContainer createAppContainer() {
  final container = ProviderContainer(
    // Riverpod tries a failed provider again by itself; the app shows the
    // failure instead and lets the person try again.
    retry: (retryCount, error) => null,
    overrides: [
      secretStoreProvider.overrideWithValue(platformSecretStore()),
      preferencesProvider.overrideWithValue(PlatformPreferencesStore()),
    ],
  );
  container.read(pushServiceProvider);
  // Listened, not read: a provider nobody listens to is paused, and the car
  // must follow the app all the time.
  container.listen(carServiceProvider, (_, _) {});
  startDesktopIntegration(container);
  return container;
}
