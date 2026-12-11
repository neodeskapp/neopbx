import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/platform/desktop_platform.dart';

/// Whether the computer's do not disturb or focus mode is on. It only
/// silences the app's own ringing: a ringing call is still shown. Every
/// probe fails open (no answer is "off"), as the Electron app's did.
///
/// - Windows: notifications or their sounds turned off
///   (`HKCU\...\Notifications\Settings`).
/// - macOS: an active Focus in `~/Library/DoNotDisturb/DB/Assertions.json`
///   (readable only with Full Disk Access; else off).
/// - Linux: GNOME's banners off, or KDE Plasma's do not disturb until a time
///   still to come.
class SystemDoNotDisturb {
  SystemDoNotDisturb({
    TargetPlatform? platform,
    ProgramRunner? run,
    Future<String> Function(String path)? readFile,
    Map<String, String>? environment,
    DateTime Function()? clock,
  }) : _platform = platform ?? defaultTargetPlatform,
       _run = run ?? runProgram,
       _read = readFile ?? ((p) => File(p).readAsString()),
       _env = environment ?? Platform.environment,
       _clock = clock ?? DateTime.now;

  final TargetPlatform _platform;
  final ProgramRunner _run;
  final Future<String> Function(String path) _read;
  final Map<String, String> _env;
  final DateTime Function() _clock;

  /// A REG_DWORD of `reg query`'s answer, or null.
  static int? regDword(String output, String name) {
    final m = RegExp('$name\\s+REG_DWORD\\s+0x([0-9a-f]+)', caseSensitive: false).firstMatch(output);
    return m == null ? null : int.parse(m.group(1)!, radix: 16);
  }

  /// Whether macOS's Focus assertions name an active Focus.
  static bool macFocusActive(String raw) {
    try {
      final parsed = jsonDecode(raw);
      final data = parsed is Map ? parsed['data'] : null;
      return data is List &&
          data.any(
            (d) => d is Map && d['storeAssertionRecords'] is List && (d['storeAssertionRecords'] as List).isNotEmpty,
          );
    } on FormatException {
      return false;
    }
  }

  Future<bool> active() async {
    try {
      return switch (_platform) {
        TargetPlatform.windows => await _windows(),
        TargetPlatform.macOS => await _mac(),
        TargetPlatform.linux => await _linux(),
        _ => false,
      };
    } on Object {
      return false;
    }
  }

  Future<bool> _windows() async {
    final r = await _run('reg', ['query', r'HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings']);
    if (r.exitCode != 0) return false;
    return regDword(r.stdout, 'NOC_GLOBAL_SETTING_TOASTS_ENABLED') == 0 ||
        regDword(r.stdout, 'NOC_GLOBAL_SETTING_ALLOW_NOTIFICATION_SOUND') == 0;
  }

  Future<bool> _mac() async {
    final home = _env['HOME'];
    if (home == null) return false;
    try {
      return macFocusActive(await _read('$home/Library/DoNotDisturb/DB/Assertions.json'));
    } on Object {
      return false;
    }
  }

  Future<bool> _linux() async {
    try {
      final g = await _run('gsettings', ['get', 'org.gnome.desktop.notifications', 'show-banners']);
      if (g.exitCode == 0 && g.stdout.trim() == 'false') return true;
    } on Object {
      // Not GNOME.
    }
    for (final cmd in ['kreadconfig6', 'kreadconfig5']) {
      try {
        final k = await _run(cmd, ['--file', 'plasmanotifyrc', '--group', 'DoNotDisturb', '--key', 'Until']);
        final until = DateTime.tryParse(k.stdout.trim());
        return until != null && until.isAfter(_clock());
      } on Object {
        // Not this KDE.
      }
    }
    return false;
  }
}
