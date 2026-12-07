import 'package:meta/meta.dart';

final RegExp _forbiddenUriChars = RegExp(r'[\x00-\x20\x7f<>"]');

/// Parsed SIP or SIPS URI (`sip:[user@]host[:port][;params][?headers]`).
@immutable
class SipUri {
  SipUri({
    required this.scheme,
    required this.host,
    this.user,
    this.port,
    Map<String, String?> parameters = const <String, String?>{},
    Map<String, String> headers = const <String, String>{},
  })  : parameters = Map<String, String?>.unmodifiable(parameters),
        headers = Map<String, String>.unmodifiable(headers);

  final String scheme;
  final String? user;
  final String host;
  final int? port;
  final Map<String, String?> parameters;
  final Map<String, String> headers;

  /// Parses a SIP URI string, or returns null when malformed.
  static SipUri? tryParse(String raw) {
    var input = raw.trim();
    if (input.startsWith('<') && input.endsWith('>')) {
      input = input.substring(1, input.length - 1).trim();
    }
    final colon = input.indexOf(':');
    if (colon <= 0) {
      return null;
    }
    final scheme = input.substring(0, colon).toLowerCase();
    if (scheme != 'sip' && scheme != 'sips') {
      return null;
    }
    var rest = input.substring(colon + 1);

    final headers = <String, String>{};
    final qIndex = rest.indexOf('?');
    if (qIndex >= 0) {
      final queryPart = rest.substring(qIndex + 1);
      rest = rest.substring(0, qIndex);
      for (final entry in queryPart.split('&')) {
        if (entry.isEmpty) {
          continue;
        }
        final eq = entry.indexOf('=');
        if (eq > 0) {
          final hKey = entry.substring(0, eq);
          if (_forbiddenUriChars.hasMatch(hKey)) {
            return null;
          }
          try {
            headers[hKey] = Uri.decodeQueryComponent(entry.substring(eq + 1));
          } on Object {
            return null;
          }
        }
      }
    }

    final parameters = <String, String?>{};
    final semiIndex = rest.indexOf(';');
    if (semiIndex >= 0) {
      final paramPart = rest.substring(semiIndex + 1);
      rest = rest.substring(0, semiIndex);
      for (final p in paramPart.split(';')) {
        final trimmed = p.trim();
        if (trimmed.isEmpty) {
          continue;
        }
        final eq = trimmed.indexOf('=');
        if (eq > 0) {
          final pKey = trimmed.substring(0, eq).toLowerCase();
          final pVal = trimmed.substring(eq + 1);
          if (_forbiddenUriChars.hasMatch(pKey) ||
              _forbiddenUriChars.hasMatch(pVal)) {
            return null;
          }
          parameters[pKey] = pVal;
        } else {
          final pKey = trimmed.toLowerCase();
          if (_forbiddenUriChars.hasMatch(pKey)) {
            return null;
          }
          parameters[pKey] = null;
        }
      }
    }

    String? user;
    final atIndex = rest.indexOf('@');
    if (atIndex >= 0) {
      user = rest.substring(0, atIndex);
      final pwColon = user.indexOf(':');
      if (pwColon >= 0) {
        user = user.substring(0, pwColon);
      }
      if (_forbiddenUriChars.hasMatch(user)) {
        return null;
      }
      rest = rest.substring(atIndex + 1);
    }

    String host;
    int? port;
    if (rest.startsWith('[')) {
      final closeBracket = rest.indexOf(']');
      if (closeBracket < 0) {
        return null;
      }
      host = rest.substring(0, closeBracket + 1);
      final after = rest.substring(closeBracket + 1);
      if (after.startsWith(':')) {
        port = int.tryParse(after.substring(1));
        if (port == null || port < 1 || port > 65535) {
          return null;
        }
      } else if (after.isNotEmpty) {
        return null;
      }
    } else {
      final portColon = rest.lastIndexOf(':');
      if (portColon >= 0) {
        host = rest.substring(0, portColon);
        port = int.tryParse(rest.substring(portColon + 1));
        if (port == null || port < 1 || port > 65535) {
          return null;
        }
      } else {
        host = rest;
      }
    }

    if (host.isEmpty || _forbiddenUriChars.hasMatch(host)) {
      return null;
    }

    return SipUri(
      scheme: scheme,
      user: user,
      host: host,
      port: port,
      parameters: parameters,
      headers: headers,
    );
  }

  /// Renders the canonical URI string.
  String toUriString() {
    final buf = StringBuffer()..write('$scheme:');
    if (user != null && user!.isNotEmpty) {
      buf
        ..write(user)
        ..write('@');
    }
    buf.write(host);
    if (port != null) {
      buf
        ..write(':')
        ..write(port);
    }
    for (final entry in parameters.entries) {
      buf
        ..write(';')
        ..write(entry.key);
      if (entry.value != null) {
        buf
          ..write('=')
          ..write(entry.value);
      }
    }
    if (headers.isNotEmpty) {
      var first = true;
      for (final entry in headers.entries) {
        buf
          ..write(first ? '?' : '&')
          ..write(entry.key)
          ..write('=')
          ..write(Uri.encodeComponent(entry.value));
        first = false;
      }
    }
    return buf.toString();
  }

  /// Address of record without parameters or headers (`sip:user@host`).
  String toAor() {
    final buf = StringBuffer()..write('$scheme:');
    if (user != null && user!.isNotEmpty) {
      buf
        ..write(user)
        ..write('@');
    }
    buf.write(host);
    if (port != null) {
      buf
        ..write(':')
        ..write(port);
    }
    return buf.toString();
  }

  @override
  String toString() => toUriString();
}

/// Parsed SIP Name-Addr header value (`"Name" <sip:user@host>;tag=abc`).
@immutable
class SipNameAddr {
  SipNameAddr({
    required this.uri,
    this.displayName = '',
    Map<String, String?> parameters = const <String, String?>{},
  }) : parameters = Map<String, String?>.unmodifiable(parameters);

  final String displayName;
  final SipUri uri;
  final Map<String, String?> parameters;

  String? get tag => parameters['tag'];

  /// Parses a `From`, `To`, `Contact` or `P-Asserted-Identity` header value.
  static SipNameAddr? tryParse(String raw) {
    var rest = raw.trim();
    if (rest.isEmpty) {
      return null;
    }

    var displayName = '';
    if (rest.startsWith('"')) {
      final buf = StringBuffer();
      var i = 1;
      var closed = false;
      while (i < rest.length) {
        final ch = rest[i];
        if (ch == '\\' && i + 1 < rest.length) {
          buf.write(rest[i + 1]);
          i += 2;
          continue;
        }
        if (ch == '"') {
          closed = true;
          i++;
          break;
        }
        buf.write(ch);
        i++;
      }
      if (!closed) {
        return null;
      }
      displayName = buf.toString();
      rest = rest.substring(i).trimLeft();
    }

    String uriPart;
    String paramPart;
    final openAngle = rest.indexOf('<');
    if (openAngle >= 0) {
      if (displayName.isEmpty && openAngle > 0) {
        displayName = rest.substring(0, openAngle).trim();
      }
      final closeAngle = rest.indexOf('>', openAngle);
      if (closeAngle < 0) {
        return null;
      }
      uriPart = rest.substring(openAngle + 1, closeAngle).trim();
      paramPart = rest.substring(closeAngle + 1).trim();
    } else {
      final semi = rest.indexOf(';');
      if (semi >= 0) {
        uriPart = rest.substring(0, semi).trim();
        paramPart = rest.substring(semi).trim();
      } else {
        uriPart = rest;
        paramPart = '';
      }
    }

    final uri = SipUri.tryParse(uriPart);
    if (uri == null) {
      return null;
    }

    final params = <String, String?>{};
    if (paramPart.isNotEmpty) {
      for (final part in paramPart.split(';')) {
        final trimmed = part.trim();
        if (trimmed.isEmpty) {
          continue;
        }
        final eq = trimmed.indexOf('=');
        if (eq > 0) {
          params[trimmed.substring(0, eq).toLowerCase()] =
              _unquote(trimmed.substring(eq + 1).trim());
        } else {
          params[trimmed.toLowerCase()] = null;
        }
      }
    }

    return SipNameAddr(
      displayName: displayName,
      uri: uri,
      parameters: params,
    );
  }

  /// Formats a SIP Name-Addr header value.
  String format() {
    final buf = StringBuffer();
    final cleanDisplay =
        displayName.replaceAll(RegExp(r'[\r\n\x00]+'), ' ').trim();
    if (cleanDisplay.isNotEmpty) {
      final escaped =
          cleanDisplay.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
      buf.write('"$escaped" ');
    }
    buf.write('<${uri.toUriString()}>');
    for (final entry in parameters.entries) {
      final cleanKey = entry.key.replaceAll(RegExp(r'[\r\n\x00\s;]+'), '');
      if (cleanKey.isEmpty) {
        continue;
      }
      buf.write(';$cleanKey');
      if (entry.value != null) {
        final cleanVal =
            entry.value!.replaceAll(RegExp(r'[\r\n\x00]+'), '').trim();
        buf.write('=$cleanVal');
      }
    }
    return buf.toString();
  }

  SipNameAddr withTag(String tagValue) {
    return SipNameAddr(
      displayName: displayName,
      uri: uri,
      parameters: <String, String?>{
        ...parameters,
        'tag': tagValue,
      },
    );
  }

  @override
  String toString() => format();
}

/// Checks whether a SIP `Reason` header indicates another device answered (`SIP;cause=200`).
bool isAnsweredElsewhereReason(String? reasonHeader) {
  if (reasonHeader == null || reasonHeader.isEmpty) {
    return false;
  }
  return RegExp(
    r'(?:^|,)\s*sip\s*;[^,]*\bcause\s*=\s*200\b',
    caseSensitive: false,
  ).hasMatch(reasonHeader);
}

String _unquote(String value) {
  if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
    return value.substring(1, value.length - 1);
  }
  return value;
}
