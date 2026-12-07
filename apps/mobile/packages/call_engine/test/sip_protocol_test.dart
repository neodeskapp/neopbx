import 'package:call_engine/call_engine.dart';
import 'package:flutter_test/flutter_test.dart';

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
  });
}
