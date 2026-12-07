// Writes lib/core/licences.g.dart from pubspec.lock and THIRD_PARTY_NOTICES.md.
//
//   dart run tool/gen_licences.dart
import 'dart:io';

import 'src/licences_gen.dart';
import 'src/paths.dart';

void main() {
  final lock = File(pubspecLockPath).readAsStringSync();
  final notices = File(thirdPartyNoticesPath).readAsStringSync();
  File(licencesDartPath).writeAsStringSync(generateLicences(lock, notices));
  stdout.writeln('wrote $licencesDartPath');
}
