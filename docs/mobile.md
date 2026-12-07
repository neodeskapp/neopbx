# The phone app

`apps/mobile` is NeoPBX's phone app for iOS and Android: one Flutter app with the app id
`org.neopbx.app` and the name NeoPBX. It talks to the person's own phone systems and to nothing
else. This page is for people who work on it: how it is built, where things are and how to add a
screen, a feature, a text or a platform channel. Each part of the app adds its section here.

The app opens on the dial pad. Recent calls, team, chat and voicemail are tabs next to it, and
settings are behind the gear in the top bar. A tablet shows two columns: the dial pad on the
start side and the tabs on the end side.

## Versions and requirements

| What | Version | Why |
|---|---|---|
| Flutter | 3.50.2 (Dart 3.14.2), pinned in `pubspec.yaml` (`environment.flutter`) | The stable release at the start; CI reads it from there |
| iOS | 16.0 and later, iPhone and iPad | CallKit with PushKit (iOS 13 and later), passkeys through `ASAuthorizationPlatformPublicKeyCredentialProvider` (16 and later), `ASWebAuthenticationSession` with ephemeral sessions |
| Android | 9 (API 28) and later, phones and tablets | A self-managed `ConnectionService` (8.0 and later) and passkeys through the Credential Manager (9 and later) |

Material lives in the package `material_ui` since Flutter 3.47; the app imports
`package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.

## Folder map

```
apps/mobile/
  lib/
    main.dart              starts the app with the platform's stores
    app/                   the app, the router (router.dart) and the DI root (providers.dart)
    core/                  everything that talks to the server or the platform, no widgets
      api/                 the HTTP client, the envelope, cookies and CSRF, the address rules
        generated/         the typed client from openapi.json (tool/gen_api.dart), never edited
      events/              the live event socket with its reconnect
      net/                 websocket handshakes with the session (/ws/console-events, /ws/sip)
      phone_systems/       the phone systems on this phone, their sessions, ServerConnection
      platform/            interfaces to native code and their channel implementations
      storage/             SecretStore (keychain, keystore) and PreferencesStore
    design/                the design system "Quiet": tokens.g.dart, theme, icons, layout, widgets/
    features/<name>/       one folder per feature: screens, its providers, its repository interfaces
    l10n/                  arb/ (written by tool/l10n.dart), gen/ (by flutter gen-l10n), l10n.dart
  packages/                call_engine, telecom and car: packages of their own (their workstreams)
  test/                    unit, widget and golden tests; test/support has the harness
  integration_test/        flows on an emulator or simulator against a real server
  tool/                    generators (tokens, API, languages) and the fake server
  l10n/keys.json           the product's text keys the app uses, with their names in the app
```

`lib/features/` holds `dialpad`, `recent`, `team`, `chat`, `voicemail`, `settings`, `status`,
`sign_in`, `calls`, `shell` and `gallery`. A feature imports `core/`, `design/` and `l10n/`, and
other features only through their providers.

## State, data and navigation

**State and dependency injection: Riverpod 3** (`flutter_riverpod`, no code generation). Every
service is a provider: `lib/app/providers.dart` holds the app-wide ones (stores, the phone
systems, the connection to the active one), and each feature declares its own next to its code.
`main.dart` overrides the platform ones; a test overrides whatever it fakes with
`ProviderScope(overrides: [...])`, as `test/support/harness.dart` does.

**How a feature gets its data.** Everything that touches the server or the platform is behind an
interface (`abstract interface class`) with a fake next to it, and a provider that returns the
fake until the real one exists:

| Interface | Provider | Fake | What it gives |
|---|---|---|---|
| `DialContactsRepository` | `dialContactsProvider` | `FakeDialContacts` | People the dial pad matches, and the redial row |
| `StatusRepository` | `statusRepositoryProvider` | `FakeStatusRepository` | The person's status and its choices |
| `CallStateSource` | `callStateSourceProvider` | `NoCallsSource` | The one `CallViewState` the call screens show, and `CallActions` |
| `CallStarter` | `callStarterProvider` | `NoCallStarter` | Places a call from the dial pad and rows |
| `ConnectionFactory` | `connectionFactoryProvider` | the fake server in tests | `ServerConnection`: the API and the live event socket of one phone system |
| `BrowserSignIn` | `browserSignInProvider` | test fakes | The system browser for an identity provider |
| `SecretStore`, `PreferencesStore` | `secretStoreProvider`, `preferencesProvider` | `MemorySecretStore`, `MemoryPreferencesStore` | Storage |

A real repository reads the server through `ref.watch(activeConnectionProvider)`, which is the
`ServerConnection` of the active phone system (null while it is signed out), and its `api` (the
generated `NeoPbxApi`) or `liveEvents()`. Replace the fake by overriding the provider's body in
the feature; screens do not change.

**Calls.** The call screens never ask anything: they draw one plain, immutable `CallViewState`
(`lib/features/calls/call_state.dart`) and call `CallActions`. The call engine
(`packages/call_engine`) implements `CallStateSource`, makes a new `CallViewState` on every
change (with the durations it counts) and is connected by overriding `callStateSourceProvider`
and `callStarterProvider`. The shell shows the call over the tabs while one is up, and the
"Back to the call" strip while the person looks at a tab.

**Navigation: go_router.** `lib/app/router.dart` has every route. The tabs are a
`StatefulShellRoute.indexedStack`, one branch per tab (`/dial`, `/recent`, `/team`, `/chat`,
`/voicemail`), each with its own stack; `/settings`, `/add` (add a phone system or sign in again
with `?system=<id>`) and `/gallery` (debug builds) lie over the shell. Without a phone system
every route leads to `/add`. Sheets are not routes: `showNeoSheet` opens them.

## How to add a screen

1. Make the widget in `lib/features/<feature>/<name>_screen.dart`. Build it only from
   `design/` widgets and `context.neo` colours; read data through providers.
2. A page of its own: add a `GoRoute` in `router.dart`, under the branch of its tab when it
   belongs to one (`/recent/:id`), so Back and the tab's stack work. On a tablet a detail opens
   in the end column; check `NeoLayout.of(context).isTablet`.
3. Give every control a label a screen reader can say (the design widgets take one), and check
   it at 200 % text, in dark and from right to left: `test/support/harness.dart` pumps the whole
   app with a size, a text scale and a locale.
4. Add a widget test, and a golden test when it is a new look.

## How to add a feature

1. A folder `lib/features/<name>/`.
2. The data: an interface `<Name>Repository`, a fake with the sample company Fernhill IT, the
   real one on `activeConnectionProvider`, and a provider that returns the real one. Tests and
   the gallery override it with the fake.
3. State: a `Notifier` or `AsyncNotifier` in `<name>_providers.dart` when screens share it,
   else widget state.
4. Screens as above, texts as below.

## How to add a text

The app's texts are the product's: one set of language files for the console, the web caller
and the apps (`neopbx-server/console/static/files/lang`, 26 languages). No text is written
in an ARB file by hand.

1. Add the key under `mobile` in `en.json` and `de.json` (German says du), and a translation in
   each of the other 24 files. Keys are sorted, two spaces. A key the console has already may be
   used instead when it means the same.
2. Add the app's name for it to `apps/mobile/l10n/keys.json` (`"callHangUp": "mobile.call.hang_up"`).
   This file is also how the console's `lang-files.test.ts` knows the key is used.
3. In `apps/mobile`: `dart run tool/l10n.dart` (writes `lib/l10n/arb/`), then
   `flutter gen-l10n` (writes `lib/l10n/gen/`).
4. Use it as `context.l10n.callHangUp`, with placeholders as arguments.

`test/l10n/l10n_test.dart` fails when a language lacks a key, when a placeholder differs from the
English one, or when the ARB files are older than the language files. `meta.direction` `rtl`
(Arabic) turns the whole app around; numbers, the dial pad's keys and addresses stay left to right.

## How to add a platform channel

The app's own channels are named `org.neopbx.app/<name>`. The browser sign-in is the example:

1. Dart: an interface in `lib/core/platform/<name>.dart` with a `Platform<Name>` class that
   calls the `MethodChannel`, and a provider in `providers.dart`. Tests give a fake.
2. iOS: a class that implements `FlutterPlugin` in `ios/Runner/AppDelegate.swift` (no new file,
   so `project.pbxproj` stays untouched), registered in `didInitializeImplicitFlutterEngine`.
3. Android: a class in `android/app/src/main/kotlin/org/neopbx/app/`, attached in
   `MainActivity.configureFlutterEngine`.
4. Native code that grows past a screenful belongs in a package under `packages/` with its own
   tests (the telecom and car packages work that way).

## The design system

The design is "Quiet" (`design/quiet/tokens.json` at the top of the repository, shared with the
web caller). `dart run tool/gen_tokens.dart` writes `lib/design/tokens.g.dart` from it, and
`test/design/tokens_test.dart` fails when the two differ.

- Colours come from `context.neo` (`NeoColors`, light and dark). Ink on the background by
  default; lime only on the one button that starts or picks up a call; red only on what ends
  one; amber only for a call in trouble.
- Type: `NeoText`. Funnel Display for the typed number, names on call screens and page titles;
  IBM Plex Sans with tabular figures for everything else. Sizes 12, 14, 16, 24, 32, 44 only.
- Sizes, spacing, radii and motion: `NeoSize`, `NeoSpace`, `NeoRadius`, `NeoMotion`. With the
  system's reduced motion every animation is instant (`context.reduceMotion`).
- Components (`lib/design/widgets/`): `DialKey`, `DialPad`, `TypedNumber` (44, 32, 24 px),
  `CallControl` with its on-state, `CallButton`, `HangUpButton`, `RoundCallAction`,
  `CallPillButton`, `NeoButton`, `NeoRow`, `LineRow`, `OptionRow`, `NeoSwitch`, `FilterChips`,
  `NeoSheet` and `showNeoSheet` (bottom sheet on a phone, popover on a tablet), `NeoTopBar`,
  `NeoTabBar`, `NeoListTabs`, `StatusPicker`, `PhoneSystemPicker`, `QualityBars`, `Avatar`,
  `PresenceMark`, `EmptyState`, `NeoTextField`. Every tappable thing is a `NeoPressable`.
- The gallery (Settings, Component gallery, debug builds) shows all of them and every call
  screen. The golden tests in `test/design/` and `test/calls/` draw the same in light, dark and
  at 200 % text.

The fonts are under the SIL Open Font License 1.1; their notices are in `assets/fonts/` and on
the app's licence page. The icons are Flutter's Material icons (Apache-2.0).

## Accounts and keys

There are no Apple, Google or signing accounts for NeoPBX yet (decision P60). The app builds and
runs without any: debug builds, an unsigned release APK, and the iOS simulator. Keys come from
files that are never in the repository: `android/key.properties` for the release signing, and the
iOS team is set in Xcode by whoever has the account. No `google-services.json`, provisioning
profile or team id goes into the repository.

## Building and testing

```sh
cd apps/mobile
flutter pub get
flutter analyze --fatal-infos
flutter test                          # unit and widget tests; goldens compare on Linux only
flutter test --update-goldens         # on Linux, after a deliberate change of a look
flutter run --dart-define=NEOPBX_ALLOW_HTTP=true   # debug build that may use the test stack's http
```

Golden pictures are made and compared on Linux, because text is drawn slightly differently on
each system; on other systems those tests mark themselves skipped.
