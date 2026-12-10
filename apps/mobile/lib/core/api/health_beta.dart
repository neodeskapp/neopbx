import 'generated/neopbx_api.g.dart';

/// The name the scratch route GET /api/health/beta answers.
Future<String> healthBetaName(NeoPbxApi api) async => (await api.getHealthBeta()).name;
