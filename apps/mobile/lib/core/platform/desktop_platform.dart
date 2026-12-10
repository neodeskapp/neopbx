import 'dart:io';

import 'package:flutter/foundation.dart';

/// Whether the app runs on Windows, macOS or Linux. Follows
/// [defaultTargetPlatform], so a widget test that sets
/// `debugDefaultTargetPlatformOverride` sees the desktop too.
bool get isDesktopPlatform => switch (defaultTargetPlatform) {
  TargetPlatform.linux || TargetPlatform.macOS || TargetPlatform.windows => true,
  _ => false,
};

/// The calling device kind the app signs in as (`appsession.Install.Kind` on
/// the server): `desktop` on a computer, `mobile` on a phone.
String get installKind => isDesktopPlatform ? 'desktop' : 'mobile';

/// The computer's name for the install's label, as the system shows it:
/// without a `.local` or a domain after it.
String desktopHostName([String Function()? read]) {
  String raw;
  try {
    raw = (read ?? () => Platform.localHostname)();
  } on Object {
    return '';
  }
  final dot = raw.indexOf('.');
  return (dot > 0 ? raw.substring(0, dot) : raw).trim();
}

/// The app's own folder for files that are no settings and no secrets (lock
/// files): `%LOCALAPPDATA%\NeoPBX` on Windows,
/// `~/Library/Application Support/org.neopbx.app` on macOS and
/// `$XDG_STATE_HOME/neopbx` (or `~/.local/state/neopbx`) on Linux. Null when
/// the system names no home.
String? desktopAppDirectory({Map<String, String>? environment, TargetPlatform? platform}) {
  final env = environment ?? Platform.environment;
  String? nonEmpty(String? v) => (v == null || v.isEmpty) ? null : v;
  switch (platform ?? defaultTargetPlatform) {
    case TargetPlatform.windows:
      final base = nonEmpty(env['LOCALAPPDATA']) ?? nonEmpty(env['APPDATA']);
      return base == null ? null : '$base\\NeoPBX';
    case TargetPlatform.macOS:
      final home = nonEmpty(env['HOME']);
      return home == null ? null : '$home/Library/Application Support/org.neopbx.app';
    case TargetPlatform.linux:
      final state = nonEmpty(env['XDG_STATE_HOME']);
      if (state != null) return '$state/neopbx';
      final home = nonEmpty(env['HOME']);
      return home == null ? null : '$home/.local/state/neopbx';
    default:
      return null;
  }
}
