// Writes the typed API client, lib/core/api/generated/neopbx_api.g.dart,
// from the server's openapi.json before every `flutter run`, `flutter test`,
// `flutter build` and `flutter drive`. The client is not in git, so two
// pull requests that change the API never conflict in it.
//
// Flutter runs this hook again when openapi.json, the client file or the
// generator's Dart code changed since its last run. `flutter analyze` and
// editors run no hook: `dart run tool/gen_api.dart` writes the client for
// them (docs/mobile.md).
import 'dart:io';

import 'package:hooks/hooks.dart';

import '../tool/src/api_gen.dart';
import '../tool/src/paths.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    final source = File.fromUri(input.packageRoot.resolve(openApiPath));
    final target = File.fromUri(input.packageRoot.resolve(apiDartPath));
    final text = generateApi(source.readAsStringSync());
    if (!target.existsSync() || target.readAsStringSync() != text) {
      // Android runs the hook once per architecture, at times at the same
      // time: each writes a file of its own and renames it into place.
      target.parent.createSync(recursive: true);
      final part = File('${target.path}.$pid.part')..writeAsStringSync(text);
      part.renameSync(target.path);
    }
    output.dependencies
      ..add(source.uri)
      ..add(target.uri);
  });
}
