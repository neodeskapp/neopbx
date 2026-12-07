import 'dart:convert';

import 'package:meta/meta.dart';

import 'sip_uri.dart';

final RegExp _sipTokenPattern = RegExp(r"^[A-Za-z0-9!%*_+`'~.-]+$");
final RegExp _requestUriInvalidChars = RegExp(r'[\x00-\x20\x7f]');

/// Compact-to-canonical SIP header names (RFC 3261 section 7.3.3).
const Map<String, String> _compactHeaders = <String, String>{
  'i': 'call-id',
  'm': 'contact',
  'e': 'content-encoding',
  'l': 'content-length',
  'c': 'content-type',
  'f': 'from',
  's': 'subject',
  'k': 'supported',
  't': 'to',
  'v': 'via',
  'o': 'event',
  'r': 'refer-to',
  'b': 'referred-by',
};

/// Single SIP header name/value pair.
@immutable
class SipHeader {
  const SipHeader(this.name, this.value);

  final String name;
  final String value;

  String get lowerName {
    final lower = name.toLowerCase();
    return _compactHeaders[lower] ?? lower;
  }
}

/// Parsed CSeq header (`<number> <METHOD>`).
@immutable
class SipCSeq {
  const SipCSeq(this.sequence, this.method);

  final int sequence;
  final String method;

  static SipCSeq? tryParse(String? raw) {
    if (raw == null) {
      return null;
    }
    final parts = raw.trim().split(RegExp(r'\s+'));
    if (parts.length != 2) {
      return null;
    }
    final seq = int.tryParse(parts[0]);
    if (seq == null || seq < 0 || !_sipTokenPattern.hasMatch(parts[1])) {
      return null;
    }
    return SipCSeq(seq, parts[1].toUpperCase());
  }

  @override
  String toString() => '$sequence $method';
}

/// Base class for parsed or constructed SIP requests and responses.
sealed class SipMessage {
  SipMessage({
    required List<SipHeader> headers,
    this.body = '',
  }) : headers = List<SipHeader>.unmodifiable(headers);

  final List<SipHeader> headers;
  final String body;

  /// Returns the first value matching [name] (case-insensitive, supports compact names).
  String? header(String name) {
    final target = _canonicalName(name);
    for (final h in headers) {
      if (h.lowerName == target) {
        return h.value;
      }
    }
    return null;
  }

  /// Returns all header values matching [name].
  List<String> allHeaders(String name) {
    final target = _canonicalName(name);
    return <String>[
      for (final h in headers)
        if (h.lowerName == target) h.value,
    ];
  }

  String? get callId => header('Call-ID');
  SipCSeq? get cseq => SipCSeq.tryParse(header('CSeq'));
  SipNameAddr? get from {
    final v = header('From');
    return v == null ? null : SipNameAddr.tryParse(v);
  }

  SipNameAddr? get to {
    final v = header('To');
    return v == null ? null : SipNameAddr.tryParse(v);
  }

  SipNameAddr? get contact {
    final v = header('Contact');
    return v == null ? null : SipNameAddr.tryParse(v);
  }

  SipNameAddr? get pAssertedIdentity {
    final v = header('P-Asserted-Identity');
    return v == null ? null : SipNameAddr.tryParse(v);
  }

  String? get contentType => header('Content-Type');

  /// Extracts the `branch` parameter from the topmost Via header.
  String? get topViaBranch {
    final via = header('Via');
    if (via == null) {
      return null;
    }
    final match = RegExp(r';\s*branch=([^;\s,]+)', caseSensitive: false)
        .firstMatch(via);
    return match?.group(1);
  }

  /// Maximum size in characters accepted by [tryParse] for an incoming SIP frame.
  static const int maxIncomingLength = 256 * 1024;

  /// Maximum number of header lines accepted in one incoming SIP message.
  static const int maxHeaderLines = 256;

  /// Parses a raw SIP message frame (returns null for keep-alive or invalid input).
  static SipMessage? tryParse(String raw) {
    if (raw.length > maxIncomingLength ||
        raw.contains('\x00') ||
        raw.trim().isEmpty) {
      return null;
    }
    var sepIndex = raw.indexOf('\r\n\r\n');
    var sepLen = 4;
    if (sepIndex < 0) {
      sepIndex = raw.indexOf('\n\n');
      sepLen = 2;
    }
    final head = sepIndex >= 0 ? raw.substring(0, sepIndex) : raw;
    final body = sepIndex >= 0 ? raw.substring(sepIndex + sepLen) : '';
    final rawLines = head.split(RegExp(r'\r?\n'));
    if (rawLines.isEmpty) {
      return null;
    }

    // Unfold any folded lines on incoming messages (outgoing never folds).
    final lines = <String>[];
    for (final line in rawLines) {
      if (line.isEmpty) {
        continue;
      }
      if ((line.startsWith(' ') || line.startsWith('\t')) && lines.isNotEmpty) {
        lines[lines.length - 1] = '${lines.last} ${line.trim()}';
      } else {
        lines.add(line);
      }
    }
    if (lines.isEmpty || lines.length > maxHeaderLines + 1) {
      return null;
    }

    final startLine = lines.first;
    final headers = <SipHeader>[];
    for (var i = 1; i < lines.length; i++) {
      final colon = lines[i].indexOf(':');
      if (colon <= 0) {
        continue;
      }
      final name = lines[i].substring(0, colon).trim();
      if (!_sipTokenPattern.hasMatch(name)) {
        return null;
      }
      final value = lines[i].substring(colon + 1).trim();
      headers.add(SipHeader(name, value));
    }

    if (startLine.startsWith('SIP/2.0 ')) {
      final rest = startLine.substring('SIP/2.0 '.length);
      final sp = rest.indexOf(' ');
      final codeStr = sp >= 0 ? rest.substring(0, sp) : rest;
      final reason = sp >= 0 ? rest.substring(sp + 1).trim() : '';
      final code = int.tryParse(codeStr);
      if (code == null || code < 100 || code > 699) {
        return null;
      }
      return SipResponse(
        statusCode: code,
        reasonPhrase: reason,
        headers: headers,
        body: body,
      );
    }

    final parts = startLine.split(' ');
    if (parts.length != 3 ||
        parts[2].toUpperCase() != 'SIP/2.0' ||
        !_sipTokenPattern.hasMatch(parts[0]) ||
        parts[1].isEmpty ||
        _requestUriInvalidChars.hasMatch(parts[1])) {
      return null;
    }
    return SipRequest(
      method: parts[0].toUpperCase(),
      requestUri: parts[1],
      headers: headers,
      body: body,
    );
  }

  /// Serializes this message with strict CRLF line endings and no folded headers.
  String serialize();

  static String _canonicalName(String name) {
    final lower = name.toLowerCase();
    return _compactHeaders[lower] ?? lower;
  }
}

/// A SIP request (`METHOD Request-URI SIP/2.0`).
final class SipRequest extends SipMessage {
  SipRequest({
    required this.method,
    required this.requestUri,
    required super.headers,
    super.body = '',
  });

  final String method;
  final String requestUri;

  @override
  String serialize() {
    final cleanMethod = _sanitizeToken(method);
    final cleanUri = _sanitizeToken(requestUri);
    final buf = StringBuffer()..write('$cleanMethod $cleanUri SIP/2.0\r\n');
    var hasContentLength = false;
    for (final h in headers) {
      final cleanName = _sanitizeToken(h.name);
      if (cleanName.isEmpty) {
        continue;
      }
      final cleanValue = _sanitizeHeaderValue(h.value);
      if (h.lowerName == 'content-length') {
        hasContentLength = true;
      }
      buf.write('$cleanName: $cleanValue\r\n');
    }
    if (!hasContentLength) {
      buf.write('Content-Length: ${utf8.encode(body).length}\r\n');
    }
    buf
      ..write('\r\n')
      ..write(body);
    return buf.toString();
  }
}

/// A SIP response (`SIP/2.0 <statusCode> <reasonPhrase>`).
final class SipResponse extends SipMessage {
  SipResponse({
    required this.statusCode,
    required this.reasonPhrase,
    required super.headers,
    super.body = '',
  });

  final int statusCode;
  final String reasonPhrase;

  bool get isProvisional => statusCode >= 100 && statusCode < 200;
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
  bool get isFailure => statusCode >= 300;

  @override
  String serialize() {
    final cleanReason = _sanitizeHeaderValue(reasonPhrase);
    final buf = StringBuffer()
      ..write('SIP/2.0 $statusCode $cleanReason\r\n');
    var hasContentLength = false;
    for (final h in headers) {
      final cleanName = _sanitizeToken(h.name);
      if (cleanName.isEmpty) {
        continue;
      }
      final cleanValue = _sanitizeHeaderValue(h.value);
      if (h.lowerName == 'content-length') {
        hasContentLength = true;
      }
      buf.write('$cleanName: $cleanValue\r\n');
    }
    if (!hasContentLength) {
      buf.write('Content-Length: ${utf8.encode(body).length}\r\n');
    }
    buf
      ..write('\r\n')
      ..write(body);
    return buf.toString();
  }
}

String _sanitizeToken(String value) =>
    value.replaceAll(RegExp(r'[\x00-\x20\x7f]+'), '');

String _sanitizeHeaderValue(String value) =>
    value.replaceAll('\r', ' ').replaceAll('\n', ' ').replaceAll('\x00', '');

/// Parses the SIP status code from a `message/sipfrag` NOTIFY body.
int? parseSipFragStatus(String body) {
  final firstLine = body.trim().split(RegExp(r'\r?\n')).first.trim();
  final match = RegExp(r'^SIP/\d+\.\d+\s+(\d{3})\b').firstMatch(firstLine);
  if (match == null) {
    return null;
  }
  return int.tryParse(match.group(1)!);
}
