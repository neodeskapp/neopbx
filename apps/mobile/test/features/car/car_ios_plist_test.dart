import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The CarPlay build (NEOPBX_ENABLE_CARPLAY=1) uses ios/Runner/Info-CarPlay.plist:
// the app's Info.plist plus the CarPlay scene and Siri. Whoever changes
// Info.plist changes Info-CarPlay.plist the same way, or this test fails.
void main() {
  test('Info-CarPlay.plist is Info.plist with the CarPlay scene and Siri only', () {
    final normal = File('ios/Runner/Info.plist').readAsStringSync();
    var carPlay = File('ios/Runner/Info-CarPlay.plist').readAsStringSync();
    const scene = '''
			<key>CPTemplateApplicationSceneSessionRoleApplication</key>
			<array>
				<dict>
					<key>UISceneClassName</key>
					<string>CPTemplateApplicationScene</string>
					<key>UISceneConfigurationName</key>
					<string>neopbx-carplay</string>
					<key>UISceneDelegateClassName</key>
					<string>NeoPbxCarPlaySceneDelegate</string>
				</dict>
			</array>''';
    const siri = '''
	<key>INIntentsSupported</key>
	<array>
		<string>INStartCallIntent</string>
	</array>
	<key>NSUserActivityTypes</key>
	<array>
		<string>INStartCallIntent</string>
	</array>
	<key>NSSiriUsageDescription</key>
	<string>Start calls with NeoPBX by asking Siri.</string>
	<key>NeoPbxCarPlayEnabled</key>
	<true/>
	<key>NeoPbxSiriEnabled</key>
	<true/>''';
    const multipleOn = '<key>UIApplicationSupportsMultipleScenes</key>\n\t\t<true/>';
    const multipleOff = '<key>UIApplicationSupportsMultipleScenes</key>\n\t\t<false/>';
    for (final part in [scene, siri, multipleOn]) {
      expect(carPlay, contains(part));
    }
    carPlay = carPlay.replaceFirst('\n$scene', '').replaceFirst('$siri\n', '').replaceFirst(multipleOn, multipleOff);
    expect(carPlay, normal);
    expect(normal, isNot(contains('CPTemplateApplicationScene')));
    expect(normal, isNot(contains('INStartCallIntent')));
  });
}
