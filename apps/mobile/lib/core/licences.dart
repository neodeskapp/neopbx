import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the fonts' licences to the app's licence page (Settings, Licences),
/// next to what Flutter collects from the packages.
void registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      ('Funnel Display', 'assets/fonts/OFL-FunnelDisplay.txt'),
      ('IBM Plex Sans', 'assets/fonts/OFL-IBMPlexSans.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString(file));
    }
  });
}
