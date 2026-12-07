import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/cookie_jar.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/events/live_events.dart';
import 'package:neopbx/core/net/websocket.dart';

/// A server for /ws/console-events whose answer each test sets.
class _Sockets {
  late HttpServer server;
  late ServerAddress address;
  final opened = <WebSocket>[];
  final cookies = <String?>[];
  final origins = <String?>[];
  int refuseWith = 0;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    address = ServerAddress.parse('http://127.0.0.1:${server.port}', allowPlainHttp: true).$1!;
    server.listen((r) async {
      cookies.add(r.headers.value(HttpHeaders.cookieHeader));
      origins.add(r.headers.value('Origin'));
      if (refuseWith != 0) {
        r.response.statusCode = refuseWith;
        await r.response.close();
        return;
      }
      opened.add(await WebSocketTransformer.upgrade(r));
    });
  }

  LiveSocketOpener opener(CookieJar jar) =>
      () => openServerSocket(address, '/ws/console-events', cookies: jar);
}

void main() {
  late _Sockets sockets;
  setUp(() async {
    HttpOverrides.global = null;
    sockets = _Sockets();
    await sockets.start();
  });
  tearDown(() => sockets.server.close(force: true));

  test('opens with the session cookie and the server origin, and splits batches', () async {
    final live = LiveEventSocket(sockets.opener(CookieJar({'neopbx.sid': 'abc'})));
    final got = <String>[];
    live.messages.listen((m) => got.add(m.type));
    live.start();
    await _until(() => sockets.opened.length == 1 && live.state.status == LiveStatus.open);
    expect(sockets.cookies.single, 'neopbx.sid=abc');
    expect(sockets.origins.single, sockets.address.origin);
    sockets.opened.single
      ..add(
        jsonEncode({
          'type': 'call.ringing',
          'at': '2026-12-05T09:14:03.120Z',
          'call': {'id': '1'},
        }),
      )
      ..add(
        jsonEncode({
          'type': 'batch',
          'events': [
            {
              'type': 'extension.presence',
              'extension': {'id': '6'},
            },
            {
              'type': 'call.ended',
              'call': {'id': '1'},
            },
          ],
        }),
      )
      ..add(jsonEncode({'type': 'resync'}))
      ..add('not json');
    await _until(() => got.length >= 4);
    expect(got, ['call.ringing', 'extension.presence', 'call.ended', LiveMessage.resync]);
    expect(live.state.status, LiveStatus.open);
    await live.dispose();
  });

  test('a lost socket is opened again after the pause', () async {
    final attempts = <int>[];
    final live = LiveEventSocket(
      sockets.opener(CookieJar()),
      backoff: (n) {
        attempts.add(n);
        return const Duration(milliseconds: 20);
      },
    );
    live.start();
    await _until(() => sockets.opened.length == 1 && live.state.status == LiveStatus.open);
    await sockets.opened.first.close(1011);
    await _until(() => sockets.opened.length == 2 && live.state.status == LiveStatus.open);
    expect(attempts, [1]);
    expect(live.state.status, LiveStatus.open);
    await live.dispose();
  });

  test('reconnect finishes transition to open even when client handshake resolves after server accept', () async {
    final baseOpener = sockets.opener(CookieJar());
    var opens = 0;
    final live = LiveEventSocket(() async {
      final ws = await baseOpener();
      if (++opens == 2) {
        // Delay client-side resolution so sockets.opened.length == 2 is visible
        // while LiveEventSocket is still in LiveStatus.connecting.
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
      return ws;
    }, backoff: (_) => const Duration(milliseconds: 10));
    live.start();
    await _until(() => sockets.opened.length == 1 && live.state.status == LiveStatus.open);
    await sockets.opened.first.close(1011);
    await _until(() => sockets.opened.length == 2 && live.state.status == LiveStatus.open);
    expect(live.state.status, LiveStatus.open);
    await live.dispose();
  });

  test('a close with 1008 means the session ended: no more tries', () async {
    final live = LiveEventSocket(sockets.opener(CookieJar()), backoff: (_) => const Duration(milliseconds: 10));
    live.start();
    await _until(() => sockets.opened.length == 1 && live.state.status == LiveStatus.open);
    await sockets.opened.first.close(1008, 'session ended');
    await _until(() => live.state.status == LiveStatus.signedOut);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(sockets.opened, hasLength(1));
    await live.dispose();
  });

  test('401 at the handshake is signed out, 503 is tried again', () async {
    sockets.refuseWith = 401;
    final out = LiveEventSocket(sockets.opener(CookieJar()), backoff: (_) => const Duration(milliseconds: 10));
    out.start();
    await _until(() => out.state.status == LiveStatus.signedOut);
    await out.dispose();

    sockets.refuseWith = 503;
    final later = LiveEventSocket(sockets.opener(CookieJar()), backoff: (_) => const Duration(milliseconds: 10));
    later.start();
    await _until(() => later.state.status == LiveStatus.waiting);
    sockets.refuseWith = 0;
    await _until(() => sockets.opened.length == 1 && later.state.status == LiveStatus.open);
    await later.dispose();
  });

  test('emits a synthetic resync after reconnecting, not on the first open', () async {
    final got = <String>[];
    final live = LiveEventSocket(sockets.opener(CookieJar()), backoff: (_) => const Duration(milliseconds: 20));
    final sub = live.messages.listen((m) => got.add(m.type));
    addTearDown(sub.cancel);
    live.start();
    await _until(() => sockets.opened.length == 1 && live.state.status == LiveStatus.open);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(got, isEmpty);

    await sockets.opened.first.close(1011);
    await _until(() => sockets.opened.length == 2 && live.state.status == LiveStatus.open);
    await _until(() => got.length == 1);
    expect(got, [LiveMessage.resync]);
    await live.dispose();
  });

  test('close code 4000 backs off longer and grows on rapid replacement', () async {
    expect(liveReplacedBackoff(1).inMilliseconds, inInclusiveRange(24000, 36000));
    expect(liveReplacedBackoff(2).inMilliseconds, inInclusiveRange(48000, 72000));
    expect(liveReplacedBackoff(10).inMilliseconds, inInclusiveRange(240000, 360000));

    // Default replaced backoff produces a >= 24 s retry wait instead of ~1 s.
    final liveDefault = LiveEventSocket(sockets.opener(CookieJar()));
    addTearDown(liveDefault.dispose);
    liveDefault.start();
    await _until(() => sockets.opened.length == 1 && liveDefault.state.status == LiveStatus.open);
    await sockets.opened.first.close(LiveEventSocket.closeReplaced, 'replaced');
    await _until(() => liveDefault.state.status == LiveStatus.waiting);
    expect(liveDefault.state.retryIn, isNotNull);
    expect(liveDefault.state.retryIn!.inSeconds, greaterThanOrEqualTo(24));
    await liveDefault.dispose();

    // Rapid repeated 4000 closures escalate the replaced attempt counter; after a
    // stable open window (> 60 s) it resets to 1.
    var clock = DateTime.utc(2026, 12, 7, 10);
    final replacedAttempts = <int>[];
    final normalAttempts = <int>[];
    final live = LiveEventSocket(
      sockets.opener(CookieJar()),
      backoff: (n) {
        normalAttempts.add(n);
        return const Duration(milliseconds: 10);
      },
      replacedBackoff: (n) {
        replacedAttempts.add(n);
        return const Duration(milliseconds: 20);
      },
      now: () => clock,
    );
    addTearDown(live.dispose);
    live.start();
    await _until(() => sockets.opened.length == 2 && live.state.status == LiveStatus.open);
    clock = clock.add(const Duration(seconds: 5));
    await sockets.opened[1].close(LiveEventSocket.closeReplaced);
    await _until(() => sockets.opened.length == 3 && live.state.status == LiveStatus.open);
    clock = clock.add(const Duration(seconds: 5));
    await sockets.opened[2].close(LiveEventSocket.closeReplaced);
    await _until(() => sockets.opened.length == 4 && live.state.status == LiveStatus.open);
    // Open for > 60 s resets the replaced attempt counter.
    clock = clock.add(const Duration(seconds: 90));
    await sockets.opened[3].close(LiveEventSocket.closeReplaced);
    await _until(() => sockets.opened.length == 5 && live.state.status == LiveStatus.open);
    expect(normalAttempts, isEmpty);
    expect(replacedAttempts, [1, 2, 1]);
  });

  test('the pause grows to 30 seconds with some spread', () {
    expect(liveBackoff(1).inMilliseconds, inInclusiveRange(800, 1200));
    expect(liveBackoff(3).inMilliseconds, inInclusiveRange(3200, 4800));
    expect(liveBackoff(20).inMilliseconds, inInclusiveRange(24000, 36000));
  });

  test('a non-101 answer that never closes its body still fails promptly with SocketRefused', () async {
    final hanging = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => hanging.close(force: true));
    hanging.listen((r) async {
      r.response.statusCode = 200;
      r.response.bufferOutput = false;
      r.response.write('streaming forever...');
      await r.response.flush();
      // Intentionally never close r.response.
    });
    final addr = ServerAddress.parse('http://127.0.0.1:${hanging.port}', allowPlainHttp: true).$1!;
    await expectLater(
      openServerSocket(
        addr,
        '/ws/console-events',
        cookies: CookieJar(),
        timeout: const Duration(milliseconds: 300),
      ).timeout(const Duration(seconds: 2)),
      throwsA(isA<SocketRefused>().having((e) => e.status, 'status', 200)),
    );
  });
}

Future<void> _until(bool Function() done, {Duration timeout = const Duration(seconds: 5)}) async {
  final end = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('condition not met');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
