import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/licences.dart';
import 'core/storage/stores.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  runApp(
    ProviderScope(
      // Riverpod tries a failed provider again by itself; the app shows the
      // failure instead and lets the person try again.
      retry: (retryCount, error) => null,
      overrides: [
        secretStoreProvider.overrideWithValue(PlatformSecretStore()),
        preferencesProvider.overrideWithValue(PlatformPreferencesStore()),
      ],
      child: const NeoPbxApp(),
    ),
  );
}
