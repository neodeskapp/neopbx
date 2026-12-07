# CarPlay and Android Auto

The car plugin at `apps/mobile/packages/car` (`neopbx_car`) adds NeoPBX's car screens and hands-free voice calling to the phone app. Active and ringing calls already appear on the car display through `apps/mobile/packages/telecom` (CallKit on iOS, Telecom on Android). This package adds what a driver can start before a call is running: Favourites, Recent calls, Voicemail and voice calling.

## What a driver can do

### CarPlay (iOS)

When the CarPlay build setting is turned on, NeoPBX opens a CarPlay communication scene (`CPTemplateApplicationScene`) with a tab bar (`CPTabBarTemplate`) and three list tabs (`CPListTemplate`):

- **Favourites:** colleagues and starred contacts. Tapping a person with one number starts a call right away. Tapping a person with several numbers opens a contact screen (`CPContactTemplate`) with a primary Call button (`CPContactCallButton`) and a button that opens their numbers as a list (`CPListTemplate`).
- **Recent calls:** missed, incoming and outgoing calls with the formatted number, time and phone system (when more than one phone system is configured). Tapping a row calls that number on that phone system.
- **Voicemail:** recorded messages with caller, time, length and a New label for unheard messages. Tapping a row asks the phone app to play that message over the car audio route.
- **Voice (Siri):** saying "Call Lea with NeoPBX" triggers `INStartCallIntent` (`NeoPbxStartCallIntentHandler`), which resolves known contacts and hands the call request to Dart through the same stream as the car screen. Favourite names are cached in `CarDataStore` for intent matching on every build, and donated to iOS via `INVocabulary` and `INInteraction` once `NeoPbxSiriEnabled`, `NSSiriUsageDescription`, `NSUserActivityTypes` (`INStartCallIntent`) and the `com.apple.developer.siri` entitlement are enabled (calling `INVocabulary` without the Siri entitlement aborts the process on iOS).

CarPlay has no dial pad in NeoPBX because Apple does not provide or allow a keypad template for third-party apps.

### Android Auto

NeoPBX registers `NeoPbxCarAppService` in the Android for Cars App Library (`androidx.car.app:app:1.7.0`) under the official calling category `androidx.car.app.category.CALLING`:

- **Favourites, Recent calls and Voicemail:** on Car App API level 6 and newer hosts, a `TabTemplate` shows the same three tabs, each backed by a `ListTemplate`. On older hosts (API level 5 or lower), the root screen falls back to a single `ListTemplate`.
- **Contact screen:** tapping a favourite with one number starts the call right away. Tapping a favourite with two numbers pushes a `PaneTemplate` with two call actions; three or four numbers push a `ListTemplate` of their numbers.
- **Voice (Google Assistant):** saying "Call Lea with NeoPBX" is wired through `shortcuts.xml` (`actions.intent.CREATE_CALL`), dynamic contact shortcuts (`ShortcutManagerCompat`), `neopbx://call` deep links and `ACTION_CALL` / `android.telecom.action.CALL_BACK` intents. All of them feed into the same Dart call-request stream.

Google currently restricts apps in `androidx.car.app.category.CALLING` to Internal testing and Closed testing tracks on Google Play unless approved through Google's early access program for production rollout.

## Platform rules and distraction limits

Both platforms enforce driver distraction rules. The plugin applies these bounds in Dart (`CarDistractionLimits` and `sanitizeCarSnapshot`) and again on each native host.

| Rule | Apple CarPlay | Google Android Auto |
|---|---|---|
| Category | Communication (`com.apple.developer.carplay-communication`) | Calling (`androidx.car.app.category.CALLING`) |
| Allowed templates used | `CPTabBarTemplate`, `CPListTemplate`, `CPContactTemplate` | `TabTemplate`, `ListTemplate`, `PaneTemplate`, `MessageTemplate` |
| Keypad or free-text entry | Forbidden; CarPlay has no third-party keypad template | Forbidden while driving; no dial pad or text input |
| Tab count | 3 tabs, bounded by `CPTabBarTemplate.maximumTabCount` | 3 tabs; `TabTemplate` allows 2 to 4 tabs (Car App API level 6+) |
| List item limit | Clamped to `min(12, CPListTemplate.maximumItemCount)` | Clamped to `min(12, ConstraintManager.getContentLimit(CONTENT_LIMIT_TYPE_LIST))` (often 6 on small displays) |
| Navigation depth | At most 5 templates in `CPInterfaceController` (NeoPBX uses at most 3) | At most 5 steps in a task flow, and step 5 cannot be a list or grid (NeoPBX uses at most 2) |
| Contact actions | Up to 4 `CPButton` actions on `CPContact` | Up to 2 actions on `PaneTemplate`; 3 to 4 numbers switch to a `ListTemplate` |
| Live updates while moving | `PlatformCarBridge` defers `onChanged` refreshes while `driving` is true and flushes once parked or disconnected | Same freeze-while-driving guard in Dart; native `invalidate()` runs only on pushed snapshots |
| Wording | Plain words, sentence case, comma separators (`Missed, 030 23125 234`), no dot separators, no exclamation marks | Same |

Official platform pages checked for these rules:

- Apple CarPlay App Programming Guide: `https://developer.apple.com/carplay/documentation/CarPlay-App-Programming-Guide.pdf`
- Apple CarPlay framework reference (`CPTabBarTemplate`, `CPListTemplate`, `CPContactTemplate`): `https://developer.apple.com/documentation/carplay`
- Apple CarPlay entitlement request: `https://developer.apple.com/contact/carplay/`
- Apple SiriKit `INStartCallIntent` and `INVocabulary`: `https://developer.apple.com/documentation/sirikit/instartcallintent`
- Google Build communication apps for Android Auto: `https://developer.android.com/training/cars/communication`
- Google Android for Cars App Library (templates, `ConstraintManager`, step limits): `https://developer.android.com/training/cars/apps`
- Google Android for Cars app quality (`Communication - Calling`): `https://developer.android.com/docs/quality-guidelines/car-app-quality`
- Google Desktop Head Unit testing: `https://developer.android.com/training/cars/testing`
- Google Jetpack Core-Telecom for VoIP calling apps: `https://developer.android.com/develop/connectivity/telecom/voip-app/telecom`
- Google App Actions with Android Shortcuts (`actions.intent.CREATE_CALL`): `https://developer.android.com/develop/devices/assistant/get-started`

## Requirements for the telecom package

Active and ringing calls in the car are rendered by CallKit (iOS) and Android Auto's native in-call screen (Android), both driven by `apps/mobile/packages/telecom`. That package must satisfy these requirements so calls started from `neopbx_car` can be seen, answered, held, muted and ended from the steering wheel and head unit:

### iOS (CallKit)

- Report every incoming and outgoing VoIP call through `CXProvider` and `CXCallController` with a valid `CXHandle` and localized caller name.
- Configure `AVAudioSession` with category `.playAndRecord`, mode `.voiceChat`, and option `.allowBluetooth` (HFP) so CarPlay routes audio through the car microphone and speakers.
- Report `hasVideo = false` for car audio calls and connect/end states promptly so CarPlay dismisses the in-call UI when the call finishes.

### Android (Telecom)

- Keep telecom integration active for every call on the phone, not only when Android Auto is connected. Android Auto mirrors the phone's telecom state as a remote surface.
- Handle remote-surface callbacks from the car display and steering-wheel buttons: answer, reject, disconnect, hold, unhold, mute and audio endpoint changes.
- Run a foreground service with `android:foregroundServiceType="phoneCall"` and post a `NotificationCompat.CallStyle` notification within 5 seconds of adding a call.
- **Self-managed `ConnectionService` minimum:** register a `PhoneAccount` with `PhoneAccount.CAPABILITY_SELF_MANAGED`, set `Connection.PROPERTY_SELF_MANAGED` on each `Connection`, include `CAPABILITY_HOLD`, `CAPABILITY_SUPPORT_HOLD` and `CAPABILITY_MUTE`, and implement `onAnswer`, `onReject`, `onDisconnect`, `onHold` and `onUnhold`.
- **Jetpack Core-Telecom note:** Google's current Android Auto calling documentation specifies `androidx.core:core-telecom` (`CallsManager.addCall` with remote-surface callbacks) as the supported path for Android Auto's native in-call UI on recent Android versions. Verify self-managed `ConnectionService` calls in the Desktop Head Unit, and prefer `androidx.core:core-telecom` if Android Auto does not surface raw `ConnectionService` calls on target Android releases.

## The Dart API

Import `package:neopbx_car/neopbx_car.dart`. All platform messages cross Pigeon-generated channels defined in `apps/mobile/packages/car/pigeon/messages.dart`.

### Data types

- `CarDataSource`: plain interface with `Future<CarSnapshot> loadSnapshot()` and `Stream<void> get onChanged`. `MemoryCarDataSource` is included for tests and the example app.
- `CarSnapshot`: holds `favourites` (`List<CarFavourite>`), `recentCalls` (`List<CarRecentCall>`), `voicemails` (`List<CarVoicemail>`), `languageCode` and `signedIn`.
- Records carry plain fields matching `caller-design/README.md`: outside numbers with single spaces between groups (`+49 30 23125 417` or `030 23125 417`), plain extensions (`202`), times (`09:42`), durations (`00:48`), and both `phoneSystemId` and `phoneSystemName`.
- `CarCallRequest`: emitted on `bridge.callRequests` with `number`, `personName`, `contactId`, `phoneSystemId` and `origin` (`carPlay`, `androidAuto`, `siri`, `googleAssistant`).
- `CarVoicemailRequest`: emitted on `bridge.voicemailRequests` with `voicemailId`, `phoneSystemId` and `origin`.

### Bridge and test fake

- `PlatformCarBridge`: call `bind(dataSource, stringsResolver: ...)` at app startup. It pushes the initial sanitized snapshot, donates favourites for voice calling, drains any cold-start requests queued before Flutter attached, and subscribes to `dataSource.onChanged`.
- `FakeCarBridge`: in-memory implementation for the phone app's unit and widget tests. Exposes `syncedSnapshots`, `latestSnapshot`, `latestStrings`, `donatedContacts`, `hasPendingDeferredSync`, `simulateCallRequest`, `simulateVoicemailRequest`, `simulateDrivingState` and `setCapabilities`.

### Languages

NeoPBX ships 26 languages (`ar`, `cs`, `da`, `de`, `en`, `es`, `fi`, `fr`, `hi`, `hu`, `id`, `it`, `ja`, `ko`, `nb`, `nl`, `pl`, `pt`, `ro`, `sv`, `th`, `tr`, `uk`, `vi`, `zh`, `zh-TW`).

- `CarStringsTable` lists all 26 codes, holds English and German inline (German uses "du"), and leaves explicit slots for the other 24 languages (falling back to English until translated).
- Once the app's language pipeline loads strings from `neopbx-server/console/static/files/lang/*.json`, pass a `stringsResolver` to `bridge.bind(...)` that builds `CarStrings.fromMap(map)` using the `car.*` keys in `CarStringKeys`, or call `bridge.updateStrings(...)` on locale changes.

### Host app manifest hook (Android)

The plugin manifest registers `NeoPbxCarAppService` and `neopbx_automotive_app_desc.xml` automatically via manifest merging. The host phone app (`apps/mobile/android/app/src/main/AndroidManifest.xml`) adds two entries on its launcher `MainActivity` so Google Assistant and `neopbx://call` intents launch the app:

```xml
<meta-data
    android:name="android.app.shortcuts"
    android:resource="@xml/neopbx_car_shortcuts" />

<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="neopbx" android:host="call" />
</intent-filter>
```

## The iOS CarPlay build setting

Because Apple restricts the CarPlay communication entitlement to approved developer accounts and no NeoStack Systems Apple account exists yet, CarPlay is guarded behind one Xcode build setting: `NEOPBX_ENABLE_CARPLAY`.

- **Default (`NEOPBX_ENABLE_CARPLAY = 0`):** used by normal builds and unsigned CI builds. `INFOPLIST_FILE` points to `Runner/Info.plist` (which declares no `CPTemplateApplicationSceneSessionRoleApplication` scene, no `NeoPbxCarPlayEnabled` flag and no `NeoPbxSiriEnabled` flag), `CODE_SIGN_ENTITLEMENTS` is empty (no entitlement file attached), `CarPlayConfiguration.fromBundle(.main).isCarPlayEnabled` is `false`, and `SystemSiriDonationSink` skips `INVocabulary` / `INInteraction.donate` so the app never aborts without `com.apple.developer.siri`. Even if a scene callback were invoked, `CarPlaySceneCoordinator` refuses to attach a root template.
- **Enabled (`NEOPBX_ENABLE_CARPLAY = 1`):** `INFOPLIST_FILE` switches to `Runner/Info-CarPlay.plist` (which declares `CPTemplateApplicationSceneSessionRoleApplication` -> `NeoPbxCarPlaySceneDelegate`, `NeoPbxCarPlayEnabled`, `NeoPbxSiriEnabled`, `INIntentsSupported`, `NSUserActivityTypes` and `NSSiriUsageDescription`), Swift compiles with `NEOPBX_CARPLAY_ENABLED`, and `CODE_SIGN_ENTITLEMENTS` points to `Runner/Runner-CarPlay.entitlements` (containing only the boolean `com.apple.developer.carplay-communication` and `com.apple.developer.siri` keys; no team IDs or provisioning profiles are committed).

In `apps/mobile/packages/car/example/ios/Flutter/CarPlay.xcconfig`, the setting defaults to `0` and includes an optional git-ignored `CarPlay.local.xcconfig`. To turn CarPlay on for a local simulator run or signed build:

```sh
# Option 1: command-line override for xcodebuild
xcodebuild ... NEOPBX_ENABLE_CARPLAY=1

# Option 2: create example/ios/Flutter/CarPlay.local.xcconfig (ignored by git)
echo "NEOPBX_ENABLE_CARPLAY = 1" > apps/mobile/packages/car/example/ios/Flutter/CarPlay.local.xcconfig
```

## Steps when an Apple Developer account exists

1. Enrol NeoStack Systems in the Apple Developer Program and register App ID `org.neopbx.app`.
2. Request the **CarPlay Communication** entitlement (`com.apple.developer.carplay-communication`) at `https://developer.apple.com/contact/carplay/`. Accept the CarPlay Entitlement Addendum and explain that NeoPBX is a VoIP phone app using CallKit, `CPTabBarTemplate`, `CPListTemplate`, `CPContactTemplate` and Siri `INStartCallIntent`.
3. Once Apple approves the request, enable the CarPlay Communication additional capability and the Siri capability (`com.apple.developer.siri`) on App ID `org.neopbx.app` in Certificates, Identifiers and Profiles, then regenerate the development and distribution provisioning profiles.
4. Ensure the enabled `Info.plist` declares `NSSiriUsageDescription`, `INIntentsSupported` (`INStartCallIntent`), `NSUserActivityTypes` (`INStartCallIntent`) and `NeoPbxSiriEnabled` (`true`), and forward `AppDelegate.application(_:handlerFor:)`, `application(_:continue:restorationHandler:)` and `SceneDelegate.scene(_:continue:)` to `NeopbxCarPlugin.handler(for:)` and `NeopbxCarPlugin.handleUserActivity(_:)` (all wired in the example app). If background Siri call handling without launching the app first is wanted later, add an Intents Extension target backed by `NeoPbxStartCallIntentHandler`.
5. Set `NEOPBX_ENABLE_CARPLAY = 1` in the release build configuration (never commit team IDs, keys or provisioning profiles into the repository).
6. Verify in the iOS Simulator: run the app, open **I/O > External Displays > CarPlay**, confirm the three tabs, open a multi-number contact, start a call and play a voicemail.

## Steps for Google Play review of Android Auto

1. Register NeoStack Systems on Google Play Console with application ID `org.neopbx.app`.
2. In Google Play Console, go to **Release > Setup > Advanced settings > Form factors** and opt in to **Android Auto**.
3. Run through Google's `Communication - Calling` quality checklist (`https://developer.android.com/docs/quality-guidelines/car-app-quality`) on the Desktop Head Unit:
   - Verify no free-text input or dial pad appears.
   - Verify every task completes in at most 2 steps (well under the 5-step limit).
   - Verify lists honour `ConstraintManager` item limits and empty states show plain text.
   - Verify incoming and outgoing calls via `apps/mobile/packages/telecom` appear on the native Android Auto in-call screen and answer, hold, mute and hang up cleanly.
4. Upload the signed release bundle to the **Internal testing** or **Closed testing** track first (required by Google's current calling-category track rules) and provide reviewer sign-in instructions for a demo NeoPBX server.
5. Request early-access approval for production distribution of `androidx.car.app.category.CALLING` through Google's Android for Cars partner form before promoting to the Production track.

## Example app and tests

The example app in `apps/mobile/packages/car/example` uses bundle and application ID `org.neopbx.app` with Fernhill IT sample data (numbers strictly in `+49 30 23125 000` to `999` and plain internal extensions).

### Local commands

```sh
# Regenerate Pigeon channel files after editing pigeon/messages.dart
cd apps/mobile/packages/car
dart run pigeon --input pigeon/messages.dart

# Dart analysis and unit tests (API, 26-language table, distraction caps, FakeCarBridge)
flutter analyze lib test pigeon
flutter test

# Android Auto Kotlin unit tests (Car App Library app-testing + Robolectric)
cd example/android
./gradlew :neopbx_car:testDebugUnitTest

# Unsigned Android debug APK
cd ..
flutter build apk --debug
```

### Desktop Head Unit (Android Auto)

1. Install the **Android Auto Desktop Head Unit Emulator** from Android Studio's SDK Manager (`$ANDROID_HOME/extras/google/auto/desktop-head-unit`).
2. Install the example app on a test device or emulator with Android Auto, enable Android Auto Developer Mode (tap the version 10 times) and select **Start head unit server**.
3. Forward port 5277 and launch the DHU:

```sh
adb forward tcp:5277 tcp:5277
"$ANDROID_HOME/extras/google/auto/desktop-head-unit"
```

### iOS Simulator CarPlay window (macOS)

```sh
cd apps/mobile/packages/car/example
flutter build ios --simulator --debug --no-codesign
# Or with CarPlay enabled:
cd ios
xcodebuild -workspace Runner.xcworkspace -scheme Runner -configuration Debug \
  -sdk iphonesimulator CODE_SIGNING_ALLOWED=NO NEOPBX_ENABLE_CARPLAY=1 build
```

Open Simulator, launch the app, and open **I/O > External Displays > CarPlay**.

### CI

`.github/workflows/ci.yml` defines two jobs above `passed` and lists both in `passed.needs`:

- `mobile-car-android` (`ubuntu-latest`): runs when `apps/mobile/packages/car` changed; executes `flutter analyze`, `flutter test`, `./gradlew :neopbx_car:testDebugUnitTest`, and an unsigned `flutter build apk --debug`.
- `mobile-car-ios` (`macos-latest`): runs when `apps/mobile/packages/car` changed; verifies the default `Info.plist` has no CarPlay scene, runs Swift unit tests (`RunnerTests` on iOS Simulator covering template construction, item limits, Siri intent handling and `NEOPBX_ENABLE_CARPLAY=0`), and builds the unsigned iOS Simulator app in both default (`NEOPBX_ENABLE_CARPLAY=0`) and CarPlay-enabled (`NEOPBX_ENABLE_CARPLAY=1`) modes.
