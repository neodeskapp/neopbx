import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/calls/call_overlay.dart';
import 'package:neopbx/l10n/l10n.dart';

void main() {
  test("the phone's own call screens get the person's language", () {
    final de = telecomLabels(lookupAppLocalizations(const Locale('de')));
    expect(de['incomingCall'], 'Eingehender Anruf');
    expect(de['onHold'], 'Gehalten');
    expect(de['channelOngoing'], 'Laufende Anrufe');
    final en = telecomLabels(lookupAppLocalizations(const Locale('en')));
    expect(en['answer'], isNot(de['answer']));
    expect(en.keys, containsAll(<String>['answer', 'decline', 'inCall', 'muted', 'onHoldMuted', 'channelIncoming']));
    expect(en.values.where((v) => v.trim().isEmpty), isEmpty);
  });
}
