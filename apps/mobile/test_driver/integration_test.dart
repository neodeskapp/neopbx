// Runs integration_test/ on a device with `flutter drive` and saves the
// screenshots the test takes into build/screenshots/ (CI uploads them).
import 'dart:async';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  try {
    await integrationDriver(
      onScreenshot: (name, bytes, [args]) async {
        final file = File('build/screenshots/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes);
        return true;
      },
    ).timeout(const Duration(minutes: 5));
  } on TimeoutException {
    stderr.writeln('Timed out after 5 minutes waiting for integration_test driver response.');
    exit(1);
  }
}
