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

  test('the generated licences include what ships on phones and computers and exclude test tools', () {
    final names = appPackageLicences.map((p) => p.name).toSet();
    expect(
      names,
      containsAll([
        'dart_webrtc',
        'flutter_riverpod',
        'flutter_webrtc',
        'go_router',
        'local_auth',
        'local_auth_android',
        'local_auth_darwin',
        'logger',
        'material_ui',
        'shared_preferences',
        'webrtc_interface',
        // The desktop app's parts.
        'dbus',
        'file_selector_windows',
        'local_auth_windows',
        'pointycastle',
        'shared_preferences_linux',
        'win32',
        'xdg_directories',
      ]),
    );
    for (final unbundled in [
      'call_engine',
      'telecom',
      'flutter_lints',
      'lints',
      'webdriver',
      'sync_http',
      'test_api',
      'matcher',
      'leak_tracker',
      'vm_service',
      'shared_preferences_web',
    ]) {
      expect(names, isNot(contains(unbundled)), reason: 'must not list unbundled package $unbundled');
    }
    final riverpod = appPackageLicences.firstWhere((p) => p.name == 'flutter_riverpod');
    expect(riverpod.licence, 'MIT');
    for (final webrtcPkg in ['flutter_webrtc', 'dart_webrtc', 'webrtc_interface', 'logger']) {
      final entry = appPackageLicences.firstWhere((p) => p.name == webrtcPkg);
      expect(entry.licence, 'MIT');
    }
    final notices = appThirdPartyNotices.map((n) => n.name).toList();
    expect(notices, contains('Funnel Display (variable)'));
    expect(notices, contains('IBM Plex Sans Regular, Medium and SemiBold'));
  });

  test('a changed package version makes different Dart', () {
    final lock = readText(pubspecLockPath);
    final notices = readText(thirdPartyNoticesPath);
    expect(generateLicences(lock.replaceFirst('18.1.5', '9.9.9'), notices), isNot(generateLicences(lock, notices)));
  });
}
