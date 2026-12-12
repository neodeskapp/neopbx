import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/desktop_platform.dart';
import 'desktop_providers.dart';
import 'shortcuts/hotkey.dart';

/// What an administrator sets for every person on a computer, in a file an
/// installer, Intune, a group policy or a configuration tool writes:
///
/// ```json
/// {
///   "server": "https://pbx.example.com",
///   "start_at_sign_in": true,
///   "open_phone_links": true,
///   "shortcuts": { "show": "Ctrl+Shift+Space", "call_selection": "", "answer": "Ctrl+Shift+A", "hang_up": "" }
/// }
/// ```
///
/// Every key is optional. `server` sets up that phone system on the first
/// start (as `--server=` does); the others are fixed: the person sees them
/// and cannot change them. An empty shortcut means none. What the app does
/// not understand it leaves out and names in [problems] by a code.
@immutable
class DesktopPolicy {
  const DesktopPolicy({
    this.server,
    this.startAtSignIn,
    this.openPhoneLinks,
    this.shortcuts = const {},
    this.problems = const [],
  });

  factory DesktopPolicy.parse(String text) {
    final problems = <String>[];
    Object? raw;
    try {
      raw = jsonDecode(text);
    } on FormatException {
      return const DesktopPolicy(problems: ['not_json']);
    }
    if (raw is! Map<String, Object?>) return const DesktopPolicy(problems: ['not_object']);

    bool? flag(String key) {
      final v = raw! as Map<String, Object?>;
      if (!v.containsKey(key)) return null;
      if (v[key] is bool) return v[key]! as bool;
      problems.add('not_true_or_false:$key');
      return null;
    }

    String? server;
    final s = raw['server'];
    if (s is String && s.trim().isNotEmpty) {
      final text = s.trim();
      final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
      if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
        server = text;
      } else {
        problems.add('server_not_https');
      }
    } else if (s != null) {
      problems.add('server_not_https');
    }

    final shortcuts = <ShortcutAction, Hotkey?>{};
    final keys = raw['shortcuts'];
    if (keys is Map<String, Object?>) {
      const names = {
        'show': ShortcutAction.show,
        'call_selection': ShortcutAction.callSelection,
        'answer': ShortcutAction.answer,
        'hang_up': ShortcutAction.hangUp,
      };
      for (final e in keys.entries) {
        final action = names[e.key];
        final value = e.value;
        if (action == null) {
          problems.add('unknown_key:shortcuts.${policyProblemField(e.key)}');
        } else if (value is String && value.trim().isEmpty) {
          shortcuts[action] = null;
        } else if (value is String && Hotkey.parse(value) != null) {
          shortcuts[action] = Hotkey.parse(value);
        } else {
          problems.add('shortcut_invalid:${e.key}');
        }
      }
      // One shortcut, one action: keys given to two actions go to neither.
      final seen = <Hotkey, ShortcutAction>{};
      final twice = <ShortcutAction>{};
      for (final e in shortcuts.entries) {
        final key = e.value;
        if (key == null) continue;
        final other = seen[key];
        if (other != null) twice.addAll([other, e.key]);
        seen[key] = e.key;
      }
      for (final a in twice) {
        shortcuts.remove(a);
        problems.add('shortcut_twice:${names.entries.firstWhere((n) => n.value == a).key}');
      }
    } else if (keys != null) {
      problems.add('shortcuts_not_object');
    }

    const known = {'server', 'start_at_sign_in', 'open_phone_links', 'shortcuts'};
    for (final k in raw.keys.where((k) => !known.contains(k))) {
      problems.add('unknown_key:${policyProblemField(k)}');
    }
    return DesktopPolicy(
      server: server,
      startAtSignIn: flag('start_at_sign_in'),
      openPhoneLinks: flag('open_phone_links'),
      shortcuts: shortcuts,
      problems: problems,
    );
  }

  static const none = DesktopPolicy();

  final String? server;
  final bool? startAtSignIn;
  final bool? openPhoneLinks;

  /// The shortcuts the administrator set; null for none.
  final Map<ShortcutAction, Hotkey?> shortcuts;

  /// What the app did not understand in the file, or why it did not read
  /// it: codes such as `file_writable` or `unknown_key:colour`, for the
  /// diagnostics.
  final List<String> problems;

  /// Whether anything is fixed for the person.
  bool get locksSomething => startAtSignIn != null || openPhoneLinks != null || shortcuts.isNotEmpty;
}

/// A field name from the file as a problem code may show it: letters,
/// digits and `_` only, at most 32 of them.
String policyProblemField(String name) => RegExp(r'^[A-Za-z0-9_]{1,32}$').hasMatch(name) ? name : '?';

/// Where the policy file is: machine-wide, writable by administrators only.
String? policyFilePath(TargetPlatform platform, Map<String, String> environment) => switch (platform) {
  TargetPlatform.windows => '${environment['ProgramData'] ?? r'C:\ProgramData'}\\NeoPBX\\policy.json',
  TargetPlatform.macOS => '/Library/Application Support/NeoPBX/policy.json',
  TargetPlatform.linux => '/etc/neopbx/policy.json',
  _ => null,
};

/// The policy file as read: its text, nothing (no file), or the code of
/// why it is not used.
@immutable
class PolicyFile {
  const PolicyFile._(this.text, this.problem);

  const PolicyFile.text(String this.text) : problem = null;
  const PolicyFile.refused(String this.problem) : text = null;
  static const none = PolicyFile._(null, null);

  final String? text;
  final String? problem;
}

/// The largest policy file read; a larger one is not used.
const maxPolicyBytes = 64 * 1024;

/// How long reading and checking the file may take before it is not used.
const policyDeadline = Duration(seconds: 5);

/// Reads the policy file at [path] if an administrator put it there and
/// nobody else can change it, else says why not.
///
/// Linux and macOS: no link anywhere in the path, and the file and every
/// folder above it (from [trustedFrom], `/` by default) belong to
/// [trustedUid] (root) with neither group nor others allowed to write and
/// no access list; the bytes read are those of the file checked (its inode
/// is the same after the read, and nobody else could replace it).
///
/// Windows: the script opens the file without letting anyone write, delete
/// or rename it while it is open, then checks it and every folder up to
/// ProgramData: no junction or other reparse point, the owner is
/// Administrators, SYSTEM or TrustedInstaller, and no one else may write,
/// delete, rename or change the access of them (ProgramData itself only
/// for deleting and changing access, since everyone may make folders in
/// it). It reads the bytes through the handle it opened first.
///
/// A file over [maxBytes] or a check that takes longer than [deadline] is
/// not used either.
Future<PolicyFile> readPolicyFile(
  String path, {
  required TargetPlatform platform,
  ProgramRunner? run,
  int trustedUid = 0,
  String trustedFrom = '/',
  int maxBytes = maxPolicyBytes,
  Duration deadline = policyDeadline,
  @visibleForTesting Future<void> Function()? afterCheck,
}) async {
  final runner = run ?? _runBounded;
  try {
    return await switch (platform) {
      TargetPlatform.windows => _readWindows(path, runner, maxBytes),
      TargetPlatform.linux || TargetPlatform.macOS => _readPosix(
        path,
        mac: platform == TargetPlatform.macOS,
        run: runner,
        trustedUid: trustedUid,
        trustedFrom: trustedFrom,
        maxBytes: maxBytes,
        afterCheck: afterCheck,
      ),
      _ => Future.value(PolicyFile.none),
    }.timeout(deadline);
  } on TimeoutException {
    return const PolicyFile.refused('file_timeout');
  } on Object {
    return const PolicyFile.refused('file_unreadable');
  }
}

Future<({int exitCode, String stdout})> _runBounded(String executable, List<String> arguments) async {
  final process = await Process.start(executable, arguments);
  final out = process.stdout.transform(utf8.decoder).join();
  unawaited(process.stderr.drain<void>());
  try {
    final code = await process.exitCode.timeout(policyDeadline);
    return (exitCode: code, stdout: await out);
  } on TimeoutException {
    process.kill();
    rethrow;
  }
}

/// The path from [from] down to [path]: each folder, then the file.
List<String> _pathChain(String path, String from) {
  final root = from.endsWith('/') && from.length > 1 ? from.substring(0, from.length - 1) : from;
  if (path != root && !path.startsWith(root == '/' ? '/' : '$root/')) throw const FileSystemException('outside');
  final rest = path.substring(root == '/' ? 1 : root.length + 1).split('/');
  final chain = [root];
  var at = root == '/' ? '' : root;
  for (final part in rest) {
    if (part.isEmpty || part == '.' || part == '..') throw const FileSystemException('path');
    at = '$at/$part';
    chain.add(at);
  }
  return chain;
}

/// One line of `stat` per path: owner, permissions in octal, inode, type.
typedef _Entry = ({int uid, int mode, String inode, String type});

Future<List<_Entry>?> _statAll(List<String> paths, ProgramRunner run, {required bool mac}) async {
  // Neither form follows a link: a link is seen as one.
  final r = await run('stat', [
    if (mac) ...['-f', '%u %Lp %i %HT'] else ...['-c', '%u %a %i %F'],
    ...paths,
  ]);
  if (r.exitCode != 0) return null;
  final lines = r.stdout.trim().split('\n');
  if (lines.length != paths.length) return null;
  return [
    for (final line in lines)
      if (RegExp(r'^(\d+) ([0-7]+) (\d+) (.+)$').firstMatch(line.trim()) case final m?)
        (uid: int.parse(m[1]!), mode: int.parse(m[2]!, radix: 8), inode: m[3]!, type: m[4]!.toLowerCase())
      else
        (uid: -1, mode: 0x1ff, inode: '', type: ''),
  ];
}

Future<PolicyFile> _readPosix(
  String path, {
  required bool mac,
  required ProgramRunner run,
  required int trustedUid,
  required String trustedFrom,
  required int maxBytes,
  Future<void> Function()? afterCheck,
}) async {
  if (FileSystemEntity.typeSync(path, followLinks: false) == FileSystemEntityType.notFound) return PolicyFile.none;
  final chain = _pathChain(path, trustedFrom);
  final before = await _statAll(chain, run, mac: mac);
  if (before == null) return const PolicyFile.refused('file_unreadable');
  for (var i = 0; i < chain.length; i++) {
    final e = before[i];
    final last = i == chain.length - 1;
    if (e.type.contains('link')) return const PolicyFile.refused('file_link');
    if (last ? !e.type.contains('regular') : e.type != 'directory') return const PolicyFile.refused('file_not_regular');
    if (e.uid != trustedUid) return const PolicyFile.refused('file_owner');
    if (e.mode & 0x12 != 0) return const PolicyFile.refused('file_writable');
  }
  // An access list shows as a `+` after the permissions.
  final ls = await run('ls', ['-ld', ...chain]);
  if (ls.exitCode != 0) return const PolicyFile.refused('file_unreadable');
  for (final line in ls.stdout.trim().split('\n')) {
    if (line.length > 10 && line[10] == '+') return const PolicyFile.refused('file_access_list');
  }
  if (File(path).lengthSync() > maxBytes) return const PolicyFile.refused('file_too_large');
  await afterCheck?.call();
  final file = await File(path).open();
  final List<int> bytes;
  try {
    bytes = await file.read(maxBytes + 1);
  } finally {
    await file.close();
  }
  if (bytes.length > maxBytes) return const PolicyFile.refused('file_too_large');
  final after = await _statAll([path], run, mac: mac);
  final was = before.last;
  if (after == null || after.single != was) return const PolicyFile.refused('file_changed');
  try {
    return PolicyFile.text(utf8.decode(bytes));
  } on FormatException {
    return const PolicyFile.refused('file_not_utf8');
  }
}

/// The Windows check and read; it answers `NONE`, `REFUSED <code>` or
/// `OK <base64>`.
const _windowsScript = r'''
$ErrorActionPreference = 'Stop'
$max = __MAX__
$root = [Environment]::GetFolderPath('CommonApplicationData').TrimEnd('\')
$path = Join-Path $root 'NeoPBX\policy.json'
if (-not [System.IO.File]::Exists($path)) { 'NONE'; exit 0 }
$fs = [System.IO.File]::Open($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
try {
  $admins = @('S-1-5-32-544', 'S-1-5-18', 'S-1-5-80-956008885-3418522649-1831038044-1853292631-2271478464')
  $sidType = [System.Security.Principal.SecurityIdentifier]
  $R = [System.Security.AccessControl.FileSystemRights]
  $change = $R::WriteData -bor $R::AppendData -bor $R::WriteExtendedAttributes -bor $R::WriteAttributes -bor $R::Delete -bor $R::DeleteSubdirectoriesAndFiles -bor $R::ChangePermissions -bor $R::TakeOwnership
  $replace = $R::Delete -bor $R::DeleteSubdirectoriesAndFiles -bor $R::ChangePermissions -bor $R::TakeOwnership
  $items = @()
  $p = $path
  while ($true) {
    $items += $p
    if ($p -ieq $root) { break }
    $p = [System.IO.Path]::GetDirectoryName($p)
    if (-not $p) { 'REFUSED file_outside'; exit 0 }
  }
  foreach ($i in $items) {
    $top = ($i -ieq $root)
    $attributes = [System.IO.File]::GetAttributes($i)
    if ($attributes -band [System.IO.FileAttributes]::ReparsePoint) { 'REFUSED file_link'; exit 0 }
    $acl = Get-Acl -LiteralPath $i
    if (-not $top -and $admins -notcontains $acl.GetOwner($sidType).Value) { 'REFUSED file_owner'; exit 0 }
    foreach ($rule in $acl.GetAccessRules($true, $true, $sidType)) {
      if ($rule.AccessControlType -ne 'Allow') { continue }
      if ($rule.PropagationFlags -band [System.Security.AccessControl.PropagationFlags]::InheritOnly) { continue }
      if ($admins -contains $rule.IdentityReference.Value) { continue }
      $bad = if ($top) { $replace } else { $change }
      if (($rule.FileSystemRights -band $bad) -ne 0) { 'REFUSED file_writable'; exit 0 }
      # Generic write or all, as inherited entries can carry them.
      if (([int64][int]$rule.FileSystemRights -band 0x50000000) -ne 0) { 'REFUSED file_writable'; exit 0 }
    }
  }
  if ($fs.Length -gt $max) { 'REFUSED file_too_large'; exit 0 }
  $buf = New-Object byte[] ([int]$fs.Length)
  $n = 0
  while ($n -lt $buf.Length) { $k = $fs.Read($buf, $n, $buf.Length - $n); if ($k -le 0) { break }; $n += $k }
  'OK ' + [Convert]::ToBase64String($buf, 0, $n)
} finally {
  $fs.Dispose()
}
''';

Future<PolicyFile> _readWindows(String path, ProgramRunner run, int maxBytes) async {
  final r = await run('powershell', [
    '-NoProfile',
    '-NonInteractive',
    '-Command',
    _windowsScript.replaceAll('__MAX__', '$maxBytes'),
  ]);
  final out = r.stdout.trim();
  if (r.exitCode != 0) return const PolicyFile.refused('file_unreadable');
  if (out == 'NONE') return PolicyFile.none;
  if (out.startsWith('REFUSED ')) {
    final code = out.substring(8).trim();
    return PolicyFile.refused(RegExp(r'^file_[a-z_]{1,32}$').hasMatch(code) ? code : 'file_unreadable');
  }
  if (out.startsWith('OK ')) {
    final bytes = base64.decode(out.substring(3).trim());
    if (bytes.length > maxBytes) return const PolicyFile.refused('file_too_large');
    try {
      return PolicyFile.text(utf8.decode(bytes));
    } on FormatException {
      return const PolicyFile.refused('file_not_utf8');
    }
  }
  return const PolicyFile.refused('file_unreadable');
}

/// Where the policy file is on this computer, and from where the folders
/// above it must be an administrator's.
final policyLocationProvider = Provider<({String? path, String trustedFrom, int trustedUid})>(
  (ref) => (path: policyFilePath(defaultTargetPlatform, Platform.environment), trustedFrom: '/', trustedUid: 0),
);

/// Reads the policy file ([readPolicyFile]).
final policyReaderProvider = Provider<Future<PolicyFile> Function()>((ref) {
  final at = ref.watch(policyLocationProvider);
  return () async {
    final path = at.path;
    if (path == null) return PolicyFile.none;
    return readPolicyFile(
      path,
      platform: defaultTargetPlatform,
      trustedFrom: at.trustedFrom,
      trustedUid: at.trustedUid,
    );
  };
});

final desktopPolicyProvider = FutureProvider<DesktopPolicy>((ref) async {
  if (!isDesktopPlatform) return DesktopPolicy.none;
  final file = await ref.watch(policyReaderProvider)();
  final text = file.text;
  if (text != null) return DesktopPolicy.parse(text);
  final problem = file.problem;
  return problem == null ? DesktopPolicy.none : DesktopPolicy(problems: [problem]);
});

/// The phone system to set up on the first start: the policy's, else
/// `--server=` of the start.
final presetServerProvider = FutureProvider<String?>((ref) async {
  if (!isDesktopPlatform) return null;
  final policy = await ref.watch(desktopPolicyProvider.future);
  return policy.server ?? await ref.watch(desktopLinksProvider).startServer();
});

/// The host of [presetServerProvider], as the person reads it.
String? presetServerHost(String? server) {
  if (server == null) return null;
  final uri = Uri.tryParse(server.contains('://') ? server : 'https://$server');
  final host = uri?.host ?? '';
  if (host.isEmpty) return null;
  return uri!.hasPort && uri.port != 443 ? '$host:${uri.port}' : host;
}
