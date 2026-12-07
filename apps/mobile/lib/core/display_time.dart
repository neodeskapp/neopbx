/// Converts a [DateTime] into the time zone shown to the person on screen.
///
/// Production code always uses [toLocalDisplayTime] (`dt.toLocal()`). Golden
/// tests override the converter with [setDisplayTimeConverter] (for example to
/// [toUtcDisplayTime]) so rendered timestamps do not depend on the host
/// machine's `TZ`.
DateTime toDisplayTime(DateTime dt) => _displayTimeConverter(dt);

/// Production display-time converter: uses the device's local time zone.
DateTime toLocalDisplayTime(DateTime dt) => dt.toLocal();

/// Deterministic UTC display-time converter for timezone-independent goldens.
DateTime toUtcDisplayTime(DateTime dt) => dt.toUtc();

DateTime Function(DateTime dt) _displayTimeConverter = toLocalDisplayTime;

/// Replaces the converter used by [toDisplayTime]. Call with
/// [toLocalDisplayTime] in test tearDown to restore the default.
void setDisplayTimeConverter(DateTime Function(DateTime dt) converter) {
  _displayTimeConverter = converter;
}
