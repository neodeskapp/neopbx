# NeoPBX phone app

The iOS and Android app of NeoPBX, in Flutter. How it is built, the folder map and how to add a
screen, a feature, a text or a platform channel: [docs/mobile.md](../../docs/mobile.md).

```sh
flutter pub get
dart run tool/gen_api.dart    # the API client; flutter test writes it itself, run and build need it
flutter analyze --fatal-infos
flutter test
```
