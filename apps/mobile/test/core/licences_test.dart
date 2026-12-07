import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/licences.g.dart';

import '../../tool/src/licences_gen.dart';
import '../../tool/src/paths.dart';
import '../support/files.dart';

void main() {
  test('licences.g.dart is what tool/gen_licences.dart makes from pubspec.lock and THIRD_PARTY_NOTICES.md', () {
    final made = generateLicences(readText(pubspecLockPath), readText(thirdPartyNoticesPath));
    expect(
      readText(licencesDartPath),
      made,
      reason: 'pubspec.lock or THIRD_PARTY_NOTICES.md changed: run `dart run tool/gen_licences.dart` in apps/mobile',
    );
  });

  test('the generated licences include the pinned direct dependencies and font notices', () {
    final names = appPackageLicences.map((p) => p.name).toSet();
    expect(names, containsAll(['flutter_riverpod', 'go_router', 'local_auth', 'material_ui', 'shared_preferences']));
    expect(names, isNot(contains('flutter_lints')));
    final riverpod = appPackageLicences.firstWhere((p) => p.name == 'flutter_riverpod');
    expect(riverpod.licence, 'MIT');
    final notices = appThirdPartyNotices.map((n) => n.name).toList();
    expect(notices, contains('Funnel Display (variable)'));
    expect(notices, contains('IBM Plex Sans Regular, Medium and SemiBold'));
  });

  test('a changed package version makes different Dart', () {
    final lock = readText(pubspecLockPath);
    final notices = readText(thirdPartyNoticesPath);
    expect(generateLicences(lock.replaceFirst('3.0.2', '9.9.9'), notices), isNot(generateLicences(lock, notices)));
  });
}
