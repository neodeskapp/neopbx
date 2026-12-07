import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/cookie_jar.dart';
import 'package:neopbx/core/api/http_api_caller.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/connection.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/features/settings/account_security_repository.dart';

class _LocalSecurityServer {
  _LocalSecurityServer._(this._server);

  final HttpServer _server;
  int devicesStatus = 200;
  final List<String> endedSessions = [];
  int logoutEverywhereCalls = 0;

  static Future<_LocalSecurityServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final harness = _LocalSecurityServer._(server);
    unawaited(harness._serve());
    return harness;
  }

  ServerAddress get address => ServerAddress.parse('http://127.0.0.1:${_server.port}', allowPlainHttp: true).$1!;

  ServerConnection connection() {
    final cookies = CookieJar({'neopbx.sid': 'x' * 64});
    final http = HttpClient();
    return ServerConnection(
      address: address,
      cookies: cookies,
      caller: HttpApiCaller(address: address, cookies: cookies, client: http),
      openLive: () => WebSocket.connect('ws://127.0.0.1:${_server.port}/ws/console-events'),
    );
  }

  Future<void> _serve() async {
    await for (final req in _server) {
      final path = req.uri.path;
      if (req.method == 'GET' && path == '/api/auth/state') {
        req.response.headers.add(HttpHeaders.setCookieHeader, 'neopbx_csrf=csrf.mac; Path=/; HttpOnly');
        _reply(req, 200, {
          'success': true,
          'data': {'csrf_token': 'csrf', 'signed_in': true},
        });
        continue;
      }
      if (req.method == 'GET' && path == '/api/health') {
        _reply(req, 200, {
          'success': true,
          'data': {'status': 'ok', 'product': 'NeoPBX', 'version': '0.1.5', 'store_reachable': true, 'asterisk': 'up'},
        });
        continue;
      }
      if (req.method == 'GET' && path == '/api/me/sessions') {
        _reply(req, 200, {
          'success': true,
          'data': {
            'items': [
              {
                'id': 's1',
                'created_at': '2026-12-01T08:00:00.000Z',
                'last_seen_at': '2026-12-07T08:00:00.000Z',
                'expires_at': '2026-12-31T08:00:00.000Z',
                'remember': true,
                'ip': '198.51.100.1',
                'user_agent': 'NeoPBX Mobile',
                'current': true,
              },
              {
                'id': 's2',
                'created_at': '2026-12-02T08:00:00.000Z',
                'last_seen_at': '2026-12-06T08:00:00.000Z',
                'expires_at': '2026-12-31T08:00:00.000Z',
                'remember': false,
                'ip': '198.51.100.2',
                'user_agent': 'Desktop browser',
                'current': false,
              },
            ],
            'total': 2,
            'limit': 100,
            'offset': 0,
          },
        });
        continue;
      }
      if (req.method == 'DELETE' && path.startsWith('/api/me/sessions/')) {
        endedSessions.add(path.split('/').last);
        _reply(req, 200, {'success': true, 'data': null});
        continue;
      }
      if (req.method == 'POST' && path == '/api/auth/logout-everywhere') {
        logoutEverywhereCalls++;
        _reply(req, 200, {
          'success': true,
          'data': {'ended': 2},
        });
        continue;
      }
      if (req.method == 'GET' && path == '/api/me/status') {
        _reply(req, 200, {
          'success': true,
          'data': {
            'extension_id': '200',
            'number': '200',
            'name': 'Clara Fernhill',
            'department_id': '1',
            'status': 'available',
            'message': '',
            'until': null,
            'revert_to': '',
            'on_call': false,
            'names': {'custom_1': '', 'custom_2': ''},
            'changed_at': null,
          },
        });
        continue;
      }
      if (req.method == 'GET' && path == '/api/devices') {
        if (devicesStatus != 200) {
          _reply(req, devicesStatus, {'success': false, 'code': 'permission_denied', 'error': 'No access.'});
          continue;
        }
        _reply(req, 200, {
          'success': true,
          'data': {
            'items': [
              {
                'id': 'd1',
                'extension_id': '200',
                'department_id': '1',
                'name': 'Desk phone',
                'kind': 'desk_phone',
                'transport': 'tls',
                'sip_username': '200-desk',
                'emergency_caller_id': '',
                'enabled': true,
                'created_at': '2026-12-01T00:00:00.000Z',
                'updated_at': '2026-12-01T00:00:00.000Z',
              },
            ],
            'total': 1,
            'limit': 100,
            'offset': 0,
          },
        });
        continue;
      }
      if (req.method == 'GET' && path == '/api/devices/registrations') {
        _reply(req, 200, {
          'success': true,
          'data': {
            'asterisk': 'up',
            'items': [
              {'device_id': 'd1', 'state': 'registered'},
            ],
          },
        });
        continue;
      }
      _reply(req, 404, {'success': false, 'code': 'not_found', 'error': 'Not found.'});
    }
  }

  void _reply(HttpRequest req, int status, Map<String, Object?> body) {
    req.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    unawaited(req.response.close());
  }

  Future<void> close() => _server.close(force: true);
}

void main() {
  setUp(() {
    HttpOverrides.global = null;
  });

  test('loads sessions, devices with registration status, ends sessions and reads server versions', () async {
    final server = await _LocalSecurityServer.start();
    addTearDown(server.close);
    final conn = server.connection();
    final repo = ServerAccountSecurityRepository(
      getActiveConnection: () async => conn,
      getConnectionForSystem: (id) async => id == 'fernhill' ? conn : null,
    );

    final snapshot = await repo.loadSessionsAndDevices();
    expect(snapshot.sessions.map((s) => s.id), ['s1', 's2']);
    expect(snapshot.devicesPermissionDenied, isFalse);
    expect(snapshot.devices, hasLength(1));
    expect(snapshot.devices.single.registered, isTrue);

    await repo.endSession('s2');
    expect(server.endedSessions, ['s2']);

    await repo.signOutEverywhere();
    expect(server.logoutEverywhereCalls, 1);

    final versions = await repo.loadServerVersions([
      PhoneSystem(
        id: 'fernhill',
        address: server.address,
        name: 'Fernhill IT',
        version: '0.0.92',
        username: 'clara',
        signedIn: true,
      ),
      PhoneSystem(
        id: 'offline',
        address: server.address,
        name: 'Offline',
        version: '0.0.90',
        username: 'clara',
        signedIn: false,
      ),
    ]);
    expect(versions['fernhill'], '0.1.5');
    expect(versions['offline'], '0.0.90');
  });

  test('marks devicesPermissionDenied when GET /api/devices returns 403', () async {
    final server = await _LocalSecurityServer.start();
    addTearDown(server.close);
    server.devicesStatus = 403;
    final conn = server.connection();
    final repo = ServerAccountSecurityRepository(
      getActiveConnection: () async => conn,
      getConnectionForSystem: (_) async => conn,
    );

    final snapshot = await repo.loadSessionsAndDevices();
    expect(snapshot.sessions, hasLength(2));
    expect(snapshot.devices, isEmpty);
    expect(snapshot.devicesPermissionDenied, isTrue);
  });
}
