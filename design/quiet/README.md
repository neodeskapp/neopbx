# Quiet: the design of the web caller and the apps

`tokens.json` holds every colour, size, radius, spacing and timing of the design "Quiet" that the
web caller, the desktop app and the phone apps share. It is the one source of these values:

- The phone app turns it into `apps/mobile/lib/design/tokens.g.dart` with
  `dart run tool/gen_tokens.dart` (in `apps/mobile`); a test fails when the two differ.

The rules for builders (when colour appears, how numbers are written, sizes, motion) are in
[docs/mobile.md](../../docs/mobile.md#the-design-system).
