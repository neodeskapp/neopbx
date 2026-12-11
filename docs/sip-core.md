# Native SIP engine

`apps/mobile/packages/sip_core` is the SIP engine of the native apps (the phone app and the
desktop app): baresip and libre (BSD-3-Clause) behind a small C interface, built for Android, iOS,
macOS, Windows and Linux by a Dart build hook and reached through FFI. It registers at NeoPBX and
at any ordinary SIP server, over UDP, TCP or TLS, with RTP or SRTP.

| Folder | What it is |
|---|---|
| `native/include/sipcore.h` | The C interface |
| `native/src/sipcore.c` | The engine thread, accounts, calls, busy lamps, audio choice, the event queue |
| `native/src/speexaec.c` | Echo cancellation and noise suppression for the desktops (speexdsp) |
| `native/src/testaudio.c` | The test audio driver `sctest`: tones, noise, a simulated echo, and players that measure what they hear |
| `native/build.sh`, `native/versions.env` | The build of every target from pinned sources |
| `native/patches` | Our change to baresip (the message lamp's timer), with its test in `native/test/patches_test.c` |
| `native/cli` | `sipcore-cli`: the engine on standard input and output, its self-test and device list |
| `hook/build.dart` | The build hook Flutter and Dart run; it bundles `libsipcore` with the app |
| `lib/sip_core.dart` | The Dart interface (`SipCore.instance`) |
| `example` | A Flutter app whose integration test calls over the loopback on each system |

## What it does

- TLS checks the server's certificate and host name, with TLS 1.2 at least, against the
  authorities in the engine's CA file. The system's trust store is not loaded yet (#1353): without
  a CA file no TLS account registers.
- Accounts by address, password, outbound proxy, transport (UDP, TCP, TLS, WS, WSS), media
  encryption (RTP, SDES-SRTP optional or required, DTLS-SRTP), STUN, TURN and ICE, codecs, the
  message lamp and RFC 5626 keep-alives. Several at once.
- Calls out and in, answer, decline, hold and resume, mute, RFC 4733 keys, blind transfer,
  attended transfer (REFER with Replaces), a local conference of every call (mixminus), call waiting.
- Busy lamps: dialog-info subscriptions to other extensions.
- Codecs: Opus, G.722, G.711 A-law and µ-law.
- Audio: the system's drivers (PulseAudio and ALSA on Linux, Core Audio on macOS, WASAPI on
  Windows, AAudio and OpenSL ES on Android, Audio Unit on iOS), their device lists, and the choice
  of input, output and ringer, also during a call. On the desktops speexdsp cancels the echo and
  suppresses noise; on the phones the system's voice processing does (AAudio's voice
  communication preset, iOS's voice processing unit).

Every function runs on the engine's thread and returns when it is done there. Events (a call
rings, a registration fails, a lamp changes) come in order on `SipCore.events`.

```dart
final core = SipCore.instance..start();
core.events.listen(print);
core.addAccount('office', const SipAccountConfig(
  aor: 'sip:201@pbx.example.com',
  password: '…',
  transport: SipTransport.tls,
  mediaEncryption: SipMediaEncryption.sdes,
  messageWaiting: true,
));
final call = core.dial('office', 'sip:202@pbx.example.com');
core.hold(call);
core.attendedTransfer(call, consult);
```

## The call engine on it

`apps/mobile/packages/native_call_engine` is `NativeCallEngine`, the app's `CallEngine` interface
(docs/mobile-call-engine.md) for one plain SIP account on this engine. Each one adds its account
when it starts and takes it out when it stops; all of them share `SipCore.instance`, which stops
with the last. Numbers are dialled at the account's own server (`201` from
`sip:200@pbx.example.com;transport=tls` calls `sip:201@pbx.example.com` over TLS); SIP addresses
are dialled as they are. Answering or dialling holds the other calls, merging puts two calls in the
engine's own mix, and the account's STUN or TURN server comes from its `SipAccountConfig`.

```dart
final engine = NativeCallEngine(NativeCallEngineConfig(
  accountId: 'office',
  account: const SipAccountConfig(aor: 'sip:201@pbx.example.com', password: '…',
      transport: SipTransport.tls, mediaEncryption: SipMediaEncryption.sdes),
  audioRouteController: myAudioRouteController,
));
await engine.start();
final call = await engine.dial('202');
```

Its tests: `test/native_call_engine_test.dart` with a stand-in for the engine, and
`test/loopback_test.dart`, where two accounts call each other through the real engine and the test
audio checks what each side hears, also while muted (`flutter test`; the build hook builds the
engine first).

## Building

Flutter and Dart run the build hook when a build or test needs the library. The first build of a
target takes some minutes and is kept in the hooks' folder (`.dart_tool/hooks_runner`) until
`native/` changes. The hook needs:

- bash (on Windows the one of Git for Windows), git, CMake 3.18 and a C compiler;
- perl and make for OpenSSL on Android, iOS and macOS, which is built from source there;
- OpenSSL 3 on Linux (`libssl-dev`) and on Windows (`C:\Program Files\OpenSSL`, for example from
  `choco install openssl`; its DLLs are bundled next to the engine's);
- on Linux `libpulse-dev` and `libasound2-dev` for the sound drivers;
- for Android the NDK the app builds with, and a Linux or macOS machine (OpenSSL's build needs
  make).

By hand, for one target:

```sh
native/build.sh linux-x64 /tmp/sipcore              # also macos-arm64, windows-x64, android-arm64-v8a, ios-sim-arm64 …
native/selftest.sh /tmp/sipcore/prefix/bin/sipcore-cli
/tmp/sipcore/prefix/bin/sipcore-cli --devices
```

## Tests

- `native/selftest.sh`: two accounts of one engine call each other over the loopback with the
  audio checked by frequency both ways (the phone farm's tones and checks): UDP with G.711, TLS
  with SRTP and G.722, UDP with SRTP and Opus, TCP; and echo cancellation (the echo of a simulated
  speaker must drop by 20 dB) and noise suppression (by 10 dB) at 8 and 48 kHz. The echo variants
  run on Linux and Windows: macOS runners stall ordinary threads for up to 300 ms, which the test
  audio cannot ride out (`SIPCORE_SELFTEST_NO_AEC=1` leaves them out). `SIPCORE_AEC_DEBUG=1` prints
  the echo canceller's alignment every second.
- `native/test/patches_test.c`: the baresip patch, failing without it.
- `neopbx-server/calls/sipcore`: the engine as an ordinary SIP device of NeoPBX's Asterisk, with
  phones of the farm at the other end: registration over UDP and over TLS, the busy lamp and the
  message lamp, calls both ways with Opus and with G.722 over SRTP, hold both ways, keys both
  ways, blind and attended transfer, a local conference of three
  (`NEOPBX_SIPCORE_DIR=<build>/bin go test -tags calls ./calls/sipcore/`).
- `test/sip_core_test.dart` (`dart test`) and `example/integration_test` (`flutter test
  integration_test -d <device>`): the loopback call through the Dart interface.

CI runs them in the jobs "sip core on Linux" (with the call engine's tests), "… on macOS", "… on
Windows", "… on Android" (the example app built for arm, arm64 and x86_64, the call in the
emulator) and "… on iOS" (built for devices; the self-test and the example app's call in the
simulator).
