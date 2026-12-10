import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/api_caller.dart';
import 'package:neopbx/core/api/generated/neopbx_api.g.dart';
import 'package:neopbx/core/api/health_alpha.dart';

class _Caller implements ApiCaller {
  final paths = <String>[];

  @override
  Future<Object?> json(String method, String path, {Map<String, String>? query, Object? body, bool raw = false}) async {
    paths.add('$method $path');
    return {'name': 'alpha'};
  }

  @override
  Future<ApiResponse> raw(String method, String path, {Map<String, String>? query, ApiBody? body}) =>
      throw UnimplementedError();
}

void main() {
  test('the app reads the name of /api/health/alpha', () async {
    final caller = _Caller();
    expect(await healthAlphaName(NeoPbxApi(caller)), 'alpha');
    expect(caller.paths, ['GET /api/health/alpha']);
  });
}
