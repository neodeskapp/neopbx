import 'package:call_engine/call_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('SipUri and SipNameAddr', () {
    test('parses and formats SIP URIs with user, port and parameters', () {
      final uri = SipUri.tryParse('sip:200@pbx.example.com:5061;transport=ws;ob');
      expect(uri, isNotNull);
      expect(uri!.scheme, 'sip');
      expect(uri.user, '200');
      expect(uri.host, 'pbx.example.com');
      expect(uri.port, 5061);
      expect(uri.parameters['transport'], 'ws');
      expect(uri.parameters.containsKey('ob'), isTrue);
      expect(uri.toUriString(), 'sip:200@pbx.example.com:5061;transport=ws;ob');
    });

    test('parses Name-Addr with quoted display name and tag', () {
      final addr = SipNameAddr.tryParse(
        '"Clara Fernhill" <sip:200@pbx.example.com>;tag=abc123',
      );
      expect(addr, isNotNull);
      expect(addr!.displayName, 'Clara Fernhill');
      expect(addr.uri.user, '200');
      expect(addr.tag, 'abc123');

      final retagged = addr.withTag('xyz999');
      expect(
        retagged.format(),
        '"Clara Fernhill" <sip:200@pbx.example.com>;tag=xyz999',
      );
    });

    test('detects answered-elsewhere Reason header per RFC 3326', () {
      expect(
        isAnsweredElsewhereReason(
          'SIP;cause=200;text="Call completed elsewhere"',
        ),
        isTrue,
      );
      expect(isAnsweredElsewhereReason('sip ; cause=200'), isTrue);
      expect(isAnsweredElsewhereReason('SIP;cause=487;text="Canceled"'), isFalse);
      expect(isAnsweredElsewhereReason('Q.850;cause=200'), isFalse);
      expect(isAnsweredElsewhereReason(null), isFalse);
    });

    test('formats RFC 3891 Replaces value in to-tag/from-tag order', () {
      const target = SipReplacesTarget(
        callId: 'call-42@pbx.example.com',
        remoteTag: 'rtag',
        localTag: 'ltag',
      );
      expect(
        target.toHeaderValue(),
        'call-42@pbx.example.com;to-tag=rtag;from-tag=ltag',
      );
    });
  });

  group('SipMessage parsing and serialization', () {
    test('round-trips requests with strict CRLF and no folded headers', () {
      final req = SipRequest(
        method: 'INVITE',
        requestUri: 'sip:201@pbx.example.com',
        headers: <SipHeader>[
          SipHeader('Via', 'SIP/2.0/WSS client.invalid;branch=z9hG4bK12345'),
          SipHeader('From', '"Clara Fernhill" <sip:dev1@pbx.example.com>;tag=t1'),
          SipHeader('To', '<sip:201@pbx.example.com>'),
          SipHeader('Call-ID', 'cid-1'),
          SipHeader('CSeq', '1 INVITE'),
          SipHeader('Content-Type', 'application/sdp'),
        ],
        body: 'v=0\r\n',
      );
      final raw = req.serialize();
      expect(raw, contains('\r\nContent-Length: 5\r\n\r\nv=0\r\n'));
      expect(RegExp(r'(?<!\r)\n').hasMatch(raw), isFalse);

      final parsed = SipMessage.tryParse(raw);
      expect(parsed, isA<SipRequest>());
      final p = parsed! as SipRequest;
      expect(p.method, 'INVITE');
      expect(p.topViaBranch, 'z9hG4bK12345');
      expect(p.callId, 'cid-1');
      expect(p.cseq?.sequence, 1);
      expect(p.cseq?.method, 'INVITE');
      expect(p.body, 'v=0\r\n');
    });

    test('expands RFC 3261 compact header names', () {
      const raw = 'SIP/2.0 200 OK\r\n'
          'v: SIP/2.0/WSS client.invalid;branch=z9hG4bKcompact\r\n'
          'f: <sip:dev1@pbx.example.com>;tag=f1\r\n'
          't: <sip:201@pbx.example.com>;tag=t1\r\n'
          'i: cid-compact\r\n'
          'CSeq: 2 INVITE\r\n'
          'm: <sip:asterisk@pbx.example.com>\r\n'
          'c: application/sdp\r\n'
          'l: 0\r\n\r\n';
      final parsed = SipMessage.tryParse(raw);
      expect(parsed, isA<SipResponse>());
      final resp = parsed! as SipResponse;
      expect(resp.statusCode, 200);
      expect(resp.topViaBranch, 'z9hG4bKcompact');
      expect(resp.from?.tag, 'f1');
      expect(resp.to?.tag, 't1');
      expect(resp.callId, 'cid-compact');
      expect(resp.contact?.uri.user, 'asterisk');
      expect(resp.header('Content-Type'), 'application/sdp');
    });

    test('parses message/sipfrag status codes from REFER NOTIFY bodies', () {
      expect(parseSipFragStatus('SIP/2.0 100 Trying\r\n'), 100);
      expect(parseSipFragStatus('SIP/2.0 200 OK\r\n'), 200);
      expect(parseSipFragStatus('SIP/2.0 603 Declined'), 603);
      expect(parseSipFragStatus('not sipfrag'), isNull);
    });
  });

  group('DigestAuth', () {
    test('computes RFC 2617 MD5 qop=auth response deterministically', () {
      final challenge = DigestChallenge.tryParse(
        'Digest realm="pbx.example.com", nonce="dcd98b7102dd2f0e8b11d0f600bfb0c093", '
        'qop="auth", opaque="5ccc069c403ebaf9f0171e9517f40e41", algorithm=MD5',
      );
      expect(challenge, isNotNull);

      final header = DigestAuth().buildAuthorization(
        challenge: challenge!,
        username: 'dev-1',
        password: 'secret',
        method: 'REGISTER',
        uri: 'sip:pbx.example.com',
        cnonceOverride: '0a4f113b',
        ncOverride: '00000001',
      );

      expect(header, startsWith('Digest '));
      expect(header, contains('username="dev-1"'));
      expect(header, contains('realm="pbx.example.com"'));
      expect(header, contains('algorithm=MD5'));
      expect(header, contains('qop=auth'));
      expect(header, contains('nc=00000001'));
      expect(header, contains('cnonce="0a4f113b"'));
      expect(header, contains('opaque="5ccc069c403ebaf9f0171e9517f40e41"'));

      final second = DigestAuth().buildAuthorization(
        challenge: challenge,
        username: 'dev-1',
        password: 'wrong-password',
        method: 'REGISTER',
        uri: 'sip:pbx.example.com',
        cnonceOverride: '0a4f113b',
        ncOverride: '00000001',
      );
      expect(second, isNot(equals(header)));
    });

    test('supports SHA-256 and legacy challenges without qop', () {
      final shaChallenge = DigestChallenge.tryParse(
        'Digest realm="pbx.example.com", nonce="abc123", qop="auth", algorithm=SHA-256',
      );
      expect(shaChallenge, isNotNull);
      final shaHeader = DigestAuth().buildAuthorization(
        challenge: shaChallenge!,
        username: 'dev-1',
        password: 'secret',
        method: 'REGISTER',
        uri: 'sip:pbx.example.com',
        cnonceOverride: 'deadbeef',
        ncOverride: '00000001',
      );
      final respMatch = RegExp(r'response="([0-9a-f]+)"').firstMatch(shaHeader);
      expect(respMatch?.group(1)?.length, 64);

      final legacy = DigestChallenge.tryParse(
        'Digest realm="pbx.example.com", nonce="abc123"',
      );
      expect(legacy, isNotNull);
      final legacyHeader = DigestAuth().buildAuthorization(
        challenge: legacy!,
        username: 'dev-1',
        password: 'secret',
        method: 'INVITE',
        uri: 'sip:201@pbx.example.com',
      );
      expect(legacyHeader, isNot(contains('qop=')));
      final legacyResp =
          RegExp(r'response="([0-9a-f]+)"').firstMatch(legacyHeader);
      expect(legacyResp?.group(1)?.length, 32);
    });

    test('rejects unsupported algorithms, qop downgrade, unclosed quotes and escapes quotes',
        () {
      expect(
        DigestChallenge.tryParse('Digest realm="unclosed, nonce="123"'),
        isNull,
      );

      final authIntOnly = DigestChallenge.tryParse(
        'Digest realm="pbx.example.com", nonce="abc", qop="auth-int", algorithm=MD5',
      );
      expect(authIntOnly, isNotNull);
      expect(authIntOnly!.isSupported, isFalse);
      expect(
        DigestAuth().tryBuildAuthorization(
          challenge: authIntOnly,
          username: 'dev-1',
          password: 'secret',
          method: 'REGISTER',
          uri: 'sip:pbx.example.com',
        ),
        isNull,
      );

      final unsupportedAlgo = DigestChallenge.tryParse(
        'Digest realm="pbx.example.com", nonce="abc", qop="auth", algorithm=SHA-512-256',
      );
      expect(unsupportedAlgo, isNotNull);
      expect(unsupportedAlgo!.isSupported, isFalse);
      expect(
        () => DigestAuth().buildAuthorization(
          challenge: unsupportedAlgo,
          username: 'dev-1',
          password: 'secret',
          method: 'REGISTER',
          uri: 'sip:pbx.example.com',
        ),
        throwsArgumentError,
      );

      final quotedChallenge = DigestChallenge.tryParse(
        r'Digest flag, realm="pbx \"main\"", nonce="n1", qop="auth", opaque="op\"1"',
      );
      expect(quotedChallenge, isNotNull);
      final digest = DigestAuth();
      final h1 = digest.buildAuthorization(
        challenge: quotedChallenge!,
        username: 'dev-1',
        password: 'secret',
        method: 'REGISTER',
        uri: 'sip:pbx.example.com',
      );
      expect(h1, contains(r'realm="pbx \"main\""'));
      expect(h1, contains(r'opaque="op\"1"'));
      expect(h1, contains('nc=00000001'));

      // Same nonce increments nc; rotated nonce resets nc to 00000001.
      final h2 = digest.buildAuthorization(
        challenge: quotedChallenge,
        username: 'dev-1',
        password: 'secret',
        method: 'REGISTER',
        uri: 'sip:pbx.example.com',
      );
      expect(h2, contains('nc=00000002'));

      final nextNonce = DigestChallenge.tryParse(
        'Digest realm="pbx.example.com", nonce="n2", qop="auth"',
      )!;
      final h3 = digest.buildAuthorization(
        challenge: nextNonce,
        username: 'dev-1',
        password: 'secret',
        method: 'REGISTER',
        uri: 'sip:pbx.example.com',
      );
      expect(h3, contains('nc=00000001'));
    });
  });

  group('Hostile SIP input and header injection defenses', () {
    test('SipUri.tryParse returns null on invalid percent-encoding, bad ports and control chars',
        () {
      expect(SipUri.tryParse('sip:200@pbx.example.com?Replaces=%ZZ'), isNull);
      expect(SipUri.tryParse('sip:200@pbx.example.com?x=%2'), isNull);
      expect(SipUri.tryParse('sip:200@pbx.example.com:0'), isNull);
      expect(SipUri.tryParse('sip:200@pbx.example.com:70000'), isNull);
      expect(SipUri.tryParse('sip:200 evil@pbx.example.com'), isNull);
      expect(SipUri.tryParse('sip:200@pbx.example.com ;foo=bar'), isNull);
      expect(SipUri.tryParse('sip:200@pbx.example.com;bad key=1'), isNull);

      expect(
        IoSipSocket.extractHttpStatus(
          "Connection to 'https://pbx.example.com:443/ws/sip?device=401#' "
          'was not upgraded to websocket, HTTP status code: 503',
        ),
        503,
      );
      expect(
        IoSipSocket.extractHttpStatus(
          "Connection to 'https://pbx.example.com/ws/sip?device=401' reset",
        ),
        isNull,
      );
    });

    test('SipMessage rejects invalid frames and strips CRLF/NUL on serialize', () {
      expect(SipMessage.tryParse('SIP/2.0 99 Weird\r\n\r\n'), isNull);
      expect(SipMessage.tryParse('SIP/2.0 700 Weird\r\n\r\n'), isNull);
      expect(SipMessage.tryParse('INVITE sip:a@b\x00 SIP/2.0\r\n\r\n'), isNull);
      expect(SipMessage.tryParse('INVITE sip:a@b SIP/2.0\r\nBad Header: 1\r\n\r\n'), isNull);
      expect(SipCSeq.tryParse('-1 INVITE'), isNull);

      final addr = SipNameAddr(
        displayName: 'Alice\r\nEvil: 1\x00',
        uri: SipUri(scheme: 'sip', user: '200', host: 'pbx.example.com'),
        parameters: const <String, String?>{'tag': 't1\r\nInjected: yes'},
      );
      final formattedAddr = addr.format();
      expect(formattedAddr.contains('\r'), isFalse);
      expect(formattedAddr.contains('\n'), isFalse);
      expect(formattedAddr.contains('\x00'), isFalse);

      final req = SipRequest(
        method: 'INVITE\r\nEvil: 1',
        requestUri: 'sip:201@pbx.example.com\r\nX-Smuggled: true',
        headers: const <SipHeader>[
          SipHeader('X-Test\r\nEvil', 'val\r\nInjected: 2\x00'),
        ],
      );
      final wire = req.serialize();
      final headerSection = wire.split('\r\n\r\n').first;
      final lines = headerSection.split('\r\n');
      expect(lines.first, 'INVITEEvil:1 sip:201@pbx.example.comX-Smuggled:true SIP/2.0');
      expect(lines.any((l) => l.startsWith('Injected:')), isFalse);
      expect(wire.contains('\x00'), isFalse);
    });

    test('SipClient selects SHA-256 among multiple challenges and ignores malformed or hostile CANCEL frames',
        () async {
      final server = FakeSipServer();
      final media = FakeMediaEngine();
      final creds = FakeCredentialProvider(
        clock: () => DateTime.utc(2026, 12, 7, 10),
      );
      final engine = CallEngine(
        CallEngineConfig(
          socketBase: Uri.parse('wss://pbx.example.com'),
          credentialProvider: creds,
          mediaEngine: media,
          socketConnector: (uri, {headers = const <String, String>{}}) async {
            late FakeSipSocket sock;
            sock = FakeSipSocket(
              uri: uri,
              headers: headers,
              onClientSend: (s, payload) {
                if (payload.trim().isEmpty) {
                  return;
                }
                final msg = SipMessage.tryParse(payload);
                if (msg is SipRequest && msg.method == 'REGISTER') {
                  final auth = msg.header('Authorization');
                  if (auth == null) {
                    s.deliverFromServer(
                      SipResponse(
                        statusCode: 401,
                        reasonPhrase: 'Unauthorized',
                        headers: <SipHeader>[
                          ...msg.allHeaders('Via').map((v) => SipHeader('Via', v)),
                          SipHeader('From', msg.header('From')!),
                          SipHeader('To', '${msg.header('To')};tag=s1'),
                          SipHeader('Call-ID', msg.callId!),
                          SipHeader('CSeq', msg.header('CSeq')!),
                          const SipHeader(
                            'WWW-Authenticate',
                            'Digest realm="pbx.example.com", nonce="n1", qop="auth", algorithm=SHA-512-256',
                          ),
                          const SipHeader(
                            'WWW-Authenticate',
                            'Digest realm="pbx.example.com", nonce="n1", qop="auth", algorithm=MD5',
                          ),
                          const SipHeader(
                            'WWW-Authenticate',
                            'Digest realm="pbx.example.com", nonce="n1", qop="auth", algorithm=SHA-256',
                          ),
                        ],
                      ).serialize(),
                    );
                    return;
                  }
                  expect(auth, contains('algorithm=SHA-256'));
                  s.deliverFromServer(
                    SipResponse(
                      statusCode: 200,
                      reasonPhrase: 'OK',
                      headers: <SipHeader>[
                        ...msg.allHeaders('Via').map((v) => SipHeader('Via', v)),
                        SipHeader('From', msg.header('From')!),
                        SipHeader('To', '${msg.header('To')};tag=s1'),
                        SipHeader('Call-ID', msg.callId!),
                        SipHeader('CSeq', msg.header('CSeq')!),
                        const SipHeader('Expires', '300'),
                      ],
                    ).serialize(),
                  );
                } else if (msg is SipRequest && msg.method == 'INVITE') {
                  // Hostile frame with malformed %ZZ in From + hostile CANCEL for outgoing call.
                  s.deliverFromServer(
                    'OPTIONS sip:dev-web-1@client.invalid SIP/2.0\r\n'
                    'Via: SIP/2.0/WSS pbx.example.com;branch=z9hG4bKbad\r\n'
                    'From: <sip:att@pbx.example.com?bad=%ZZ>;tag=b1\r\n'
                    'To: <sip:dev-web-1@pbx.example.com>\r\n'
                    'Call-ID: bad-opt\r\n'
                    'CSeq: 1 OPTIONS\r\n'
                    'Content-Length: 0\r\n\r\n',
                  );
                  s.deliverFromServer(
                    SipRequest(
                      method: 'CANCEL',
                      requestUri: msg.requestUri,
                      headers: <SipHeader>[
                        SipHeader('Via', msg.header('Via')!),
                        SipHeader('From', msg.header('From')!),
                        SipHeader('To', msg.header('To')!),
                        SipHeader('Call-ID', msg.callId!),
                        SipHeader('CSeq', '${msg.cseq!.sequence} CANCEL'),
                      ],
                    ).serialize(),
                  );
                }
              },
            );
            server.sockets.add(sock);
            return sock;
          },
        ),
      );

      await engine.start();
      await engine.states
          .firstWhere((s) => s.registration == RegistrationState.registered);
      expect(engine.state.registration, RegistrationState.registered);

      final outId = await engine.dial('201');
      await Future<void>.delayed(Duration.zero);
      // Outgoing call must still be live (hostile incoming CANCEL got 481).
      expect(engine.state.callById(outId)?.state, CallState.dialing);
      final lastSent = server.sockets.single.sentFrames.last;
      expect(lastSent, startsWith('SIP/2.0 481 '));

      await engine.dispose();
    });
  });
}
