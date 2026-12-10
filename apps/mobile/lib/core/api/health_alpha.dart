import 'generated/neopbx_api.g.dart';

/// The name the scratch route GET /api/health/alpha answers.
Future<String> healthAlphaName(NeoPbxApi api) async => (await api.getHealthAlpha()).name;
