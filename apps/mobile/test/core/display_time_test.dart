import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/display_time.dart';
import 'package:neopbx/features/chat/chat_logic.dart';

void main() {
  tearDown(() => setDisplayTimeConverter(toLocalDisplayTime));

  test('defaults to local time and allows overriding display time zone for deterministic formatting', () {
    final instant = DateTime.utc(2026, 12, 7, 9, 40);
    expect(toDisplayTime(instant), instant.toLocal());

    setDisplayTimeConverter(toUtcDisplayTime);
    expect(formatTimeOfDay('2026-12-07T09:40:00Z'), '09:40');
    expect(localDayKey('2026-12-07T00:30:00Z'), '2026-12-07');

    setDisplayTimeConverter((dt) => dt.toUtc().subtract(const Duration(hours: 8)));
    expect(formatTimeOfDay('2026-12-07T09:40:00Z'), '01:40');
    expect(localDayKey('2026-12-07T00:30:00Z'), '2026-12-06');
  });
}
