import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/desktop_platform.dart';
import 'call_page.dart';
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
///   "shortcuts": { "show": "Ctrl+Shift+Space", "call_selection": "", "answer": "Ctrl+Shift+A", "hang_up": "" },
///   "call_page": { "url": "https://crm.example.com/search?number={number}", "when": "ringing" }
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
    this.callPage,
    this.problems = const [],
  });

  /// [json]: the text as the worker decoded it ([PolicyFile.json]); when
  /// left out it is decoded here.
  factory DesktopPolicy.parse(String text, {Object? json = PolicyFile.notDecoded}) {
    final problems = <String>[];
    Object? raw;
    if (identical(json, PolicyFile.notJson)) return const DesktopPolicy(problems: ['not_json']);
    if (identical(json, PolicyFile.notDecoded)) {
      try {
        raw = jsonDecode(text);
      } on FormatException {
        return const DesktopPolicy(problems: ['not_json']);
      }
    } else {
      raw = json;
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
        // Locked to none: they do not fall back to the person's own keys.
        shortcuts[a] = null;
        problems.add('shortcut_twice:${names.entries.firstWhere((n) => n.value == a).key}');
      }
    } else if (keys != null) {
      problems.add('shortcuts_not_object');
    }

    CallPageSettings? callPage;
    final page = raw['call_page'];
    if (page is Map<String, Object?>) {
      final url = readCallPage('${page['url'] ?? ''}');
      final when = switch (page['when']) {
        null || 'ringing' => CallPageWhen.ringing,
        'answered' => CallPageWhen.answered,
        _ => null,
      };
      if (url == null || when == null) {
        problems.add('call_page_invalid');
      } else {
        callPage = CallPageSettings(template: url, when: when);
      }
    } else if (page != null) {
      problems.add('call_page_not_object');
    }

    const known = {'server', 'start_at_sign_in', 'open_phone_links', 'shortcuts', 'call_page'};
    for (final k in raw.keys.where((k) => !known.contains(k))) {
      problems.add('unknown_key:${policyProblemField(k)}');
    }
    return DesktopPolicy(
      server: server,
      startAtSignIn: flag('start_at_sign_in'),
      openPhoneLinks: flag('open_phone_links'),
      shortcuts: shortcuts,
      callPage: callPage,
      problems: problems,
    );
  }

  static const none = DesktopPolicy();

  final String? server;
  final bool? startAtSignIn;
  final bool? openPhoneLinks;

  /// The shortcuts the administrator set; null for none.
  final Map<ShortcutAction, Hotkey?> shortcuts;

  /// The page for incoming calls; an empty address means none.
  final CallPageSettings? callPage;

  /// What the app did not understand in the file, or why it did not read
  /// it: codes such as `file_writable` or `unknown_key:colour`, for the
  /// diagnostics.
  final List<String> problems;

  /// Why a policy file that is there is not used at all, as a code
  /// (`file_owner`, `not_json`, ...); null when there is no file or it is
  /// used.
  String? get refusedReason =>
      problems.where((p) => p.startsWith('file_') || p == 'not_json' || p == 'not_object').firstOrNull;

  /// Whether anything is fixed for the person.
  bool get locksSomething =>
      startAtSignIn != null || openPhoneLinks != null || shortcuts.isNotEmpty || callPage != null;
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
  const PolicyFile._(this.text, this.problem) : json = notDecoded;

  const PolicyFile.text(String this.text, {this.json = notDecoded}) : problem = null;
  const PolicyFile.refused(String this.problem) : text = null, json = notDecoded;
  static const none = PolicyFile._(null, null);

  final String? text;
  final String? problem;

  /// [text] decoded as JSON by the worker isolate, so a large or nested
  /// file is not taken apart on the app's thread; [notJson] when it is not
  /// JSON, [notDecoded] when nobody decoded it yet.
  final Object? json;

  static const notDecoded = _JsonMark('not decoded');
  static const notJson = _JsonMark('not JSON');
}

class _JsonMark {
  const _JsonMark(this.name);

  final String name;

  @override
  String toString() => name;
}

/// The largest policy file read; a larger one is not used.
const maxPolicyBytes = 64 * 1024;

/// How long finding, checking and reading the file may take in all before
/// it is not used.
const policyDeadline = Duration(seconds: 5);

/// Runs a helper program and answers its exit code and output.
typedef PolicyRunner = Future<({int exitCode, String stdout, String stderr})> Function(
  String executable,
  List<String> arguments,
);

/// Reads the policy file at [path] if it is an administrator's file that
/// no standard user can change or replace, else says why not.
///
/// Linux and macOS: root owns the file and every folder above it (from
/// [trustedFrom], `/` by default; [trustedUid] for the tests), none is a
/// link, none lets group or others write, Linux shows no access list and
/// macOS's access lists give nobody else write, append, delete,
/// delete_child, chown or writesecurity. Such a chain cannot be changed by
/// a standard user, so the bytes read are the file checked; its inode is
/// compared once more after the read.
///
/// Windows: the file and each folder above it up to, not including,
/// ProgramData belong to Administrators, SYSTEM, TrustedInstaller or a
/// direct member of the local Administrators group; nobody else may write,
/// append to, change, delete, re-permission or take the file, nor delete,
/// rename, re-permission or take a folder (adding files to a folder is
/// fine: it is how ProgramData's folders are); none is a reparse point.
/// The script reads the bytes through the handle it opened first, which
/// nobody may write, delete or rename while it is open.
///
/// The whole lookup runs on an isolate of its own; one taking longer than
/// [deadline] in all is ended and the answer is `file_timeout`. A file over
/// [maxBytes] is not used. A path that cannot be looked at
/// (`file_unreadable`) is told apart from one that is not there (no policy).
Future<PolicyFile> readPolicyFile(
  String path, {
  required TargetPlatform platform,
  int trustedUid = 0,
  String trustedFrom = '/',
  int maxBytes = maxPolicyBytes,
  Duration deadline = policyDeadline,
  @visibleForTesting PolicyRunner? run,
  @visibleForTesting Map<String, String>? environment,
  @visibleForTesting Future<void> Function()? afterCheck,
  @visibleForTesting Duration stall = Duration.zero,
  @visibleForTesting String? systemDirectory,
  @visibleForTesting void Function(Isolate worker)? onWorker,
}) async {
  final job = _PolicyJob(
    path: path,
    windows: platform == TargetPlatform.windows,
    mac: platform == TargetPlatform.macOS,
    posix: platform == TargetPlatform.linux || platform == TargetPlatform.macOS,
    trustedUid: trustedUid,
    trustedFrom: trustedFrom,
    maxBytes: maxBytes,
    environment: environment,
    stall: stall,
    systemDirectory: systemDirectory,
  );
  if (!job.windows && !job.posix) return PolicyFile.none;
  // Helpers the tests hand in cannot go to another isolate: those run here.
  if (run != null || afterCheck != null) {
    try {
      return await job.read(run: run, afterCheck: afterCheck).timeout(deadline);
    } on TimeoutException {
      return const PolicyFile.refused('file_timeout');
    }
  }
  final answer = ReceivePort();
  Isolate? worker;
  try {
    worker = await Isolate.spawn(_policyWorker, (answer.sendPort, job), debugName: 'policy file');
    onWorker?.call(worker);
    final reply = await answer.first.timeout(deadline);
    final (text, problem, isJson, json) = reply! as (String?, String?, bool, Object?);
    if (text != null) return PolicyFile.text(text, json: isJson ? json : PolicyFile.notJson);
    return problem == null ? PolicyFile.none : PolicyFile.refused(problem);
  } on TimeoutException {
    return const PolicyFile.refused('file_timeout');
  } on Object {
    return const PolicyFile.refused('file_unreadable');
  } finally {
    worker?.kill(priority: Isolate.immediate);
    answer.close();
  }
}

Future<void> _policyWorker((SendPort, _PolicyJob) message) async {
  final (reply, job) = message;
  final file = await job.read();
  final text = file.text;
  // Decoded here too: the deadline covers it.
  Object? json;
  var isJson = false;
  if (text != null) {
    try {
      json = jsonDecode(text);
      isJson = true;
    } on FormatException {
      // Said as not_json.
    }
  }
  reply.send((text, file.problem, isJson, json));
}

/// One lookup of the policy file, sent to the worker isolate.
class _PolicyJob {
  const _PolicyJob({
    required this.path,
    required this.windows,
    required this.mac,
    required this.posix,
    required this.trustedUid,
    required this.trustedFrom,
    required this.maxBytes,
    required this.environment,
    required this.stall,
    required this.systemDirectory,
  });

  final String path;
  final bool windows;
  final bool mac;
  final bool posix;
  final int trustedUid;
  final String trustedFrom;
  final int maxBytes;
  final Map<String, String>? environment;
  final Duration stall;

  /// Windows' system folder; null: asked of Windows ([windowsSystemDirectory]).
  final String? systemDirectory;

  Future<PolicyFile> read({PolicyRunner? run, Future<void> Function()? afterCheck}) async {
    try {
      if (stall > Duration.zero) await Future<void>.delayed(stall);
      final runner = run ?? _run;
      return windows ? await _readWindows(runner) : await _readPosix(runner, afterCheck);
    } on Object {
      return const PolicyFile.refused('file_unreadable');
    }
  }

  /// Helpers start by their full path, with the C locale over the app's
  /// environment: their answers are read as numbers and fixed words.
  Future<({int exitCode, String stdout, String stderr})> _run(String executable, List<String> arguments) async {
    final r = await Process.run(
      executable,
      arguments,
      environment: {...?environment, 'LC_ALL': 'C', 'LANG': 'C', 'LANGUAGE': 'C'},
      includeParentEnvironment: environment == null,
    );
    return (exitCode: r.exitCode, stdout: '${r.stdout}', stderr: '${r.stderr}');
  }

  // ---- Linux and macOS ------------------------------------------------------

  /// The path from [trustedFrom] down to [path]: each folder, then the file.
  List<String> _chain() {
    final root = trustedFrom.endsWith('/') && trustedFrom.length > 1
        ? trustedFrom.substring(0, trustedFrom.length - 1)
        : trustedFrom;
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

  /// Owner, the whole mode as a number (type and permissions) and inode of
  /// each path, without following links; null and the reason when one could
  /// not be looked at.
  Future<(List<({int uid, int mode, String inode})>?, String?)> _stat(PolicyRunner run, List<String> paths) async {
    final r = await run('/usr/bin/stat', [
      if (mac) ...['-f', '%u %p %i'] else ...['-c', '%u %f %i'],
      '--',
      ...paths,
    ]);
    if (r.exitCode != 0) {
      final missing = r.stderr.contains('No such file or directory') && !r.stderr.contains('Permission denied');
      return (null, missing ? 'missing' : 'file_unreadable');
    }
    final lines = r.stdout.trim().split('\n');
    if (lines.length != paths.length) return (null, 'file_unreadable');
    final out = <({int uid, int mode, String inode})>[];
    for (final line in lines) {
      final m = RegExp(r'^(\d+) ([0-9a-fA-F]+) (\d+)$').firstMatch(line.trim());
      if (m == null) return (null, 'file_unreadable');
      out.add((uid: int.parse(m[1]!), mode: int.parse(m[2]!, radix: mac ? 8 : 16), inode: m[3]!));
    }
    return (out, null);
  }

  /// What macOS's access list (`ls -lde`) or Linux's `+` says about [path].
  Future<String?> _accessList(PolicyRunner run, String path) async {
    final r = await run('/bin/ls', [if (mac) '-lde' else '-ld', '--', path]);
    if (r.exitCode != 0) return 'file_unreadable';
    final lines = r.stdout.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) return 'file_unreadable';
    if (!mac) {
      // Linux: a `+` after the permissions is an access list.
      final first = lines.first;
      return first.length > 10 && first[10] == '+' ? 'file_access_list' : null;
    }
    return macAccessListProblem(lines.skip(1));
  }

  Future<PolicyFile> _readPosix(PolicyRunner run, Future<void> Function()? afterCheck) async {
    final chain = _chain();
    final (before, why) = await _stat(run, chain);
    if (before == null) return why == 'missing' ? PolicyFile.none : PolicyFile.refused(why!);
    for (var i = 0; i < chain.length; i++) {
      final e = before[i];
      final type = e.mode & 0xf000;
      final last = i == chain.length - 1;
      if (type == 0xa000) return const PolicyFile.refused('file_link');
      if (last ? type != 0x8000 : type != 0x4000) return const PolicyFile.refused('file_not_regular');
      if (e.uid != trustedUid) return const PolicyFile.refused('file_owner');
      if (e.mode & 0x12 != 0) return const PolicyFile.refused('file_writable');
      final list = await _accessList(run, chain[i]);
      if (list != null) return PolicyFile.refused(list);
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
    final (after, _) = await _stat(run, [path]);
    final was = before.last;
    if (after == null || after.single != was) return const PolicyFile.refused('file_changed');
    try {
      return PolicyFile.text(utf8.decode(bytes));
    } on FormatException {
      return const PolicyFile.refused('file_not_utf8');
    }
  }

  // ---- Windows --------------------------------------------------------------

  Future<PolicyFile> _readWindows(PolicyRunner run) async {
    // No file, no helper: most computers have none, and the check starts
    // PowerShell only for one that is there.
    if (FileSystemEntity.typeSync(path, followLinks: false) == FileSystemEntityType.notFound) return PolicyFile.none;
    // Windows' own folder, asked of Windows: the environment (SystemRoot)
    // is the person's to set, and could start a program of theirs instead.
    final system = systemDirectory ?? windowsSystemDirectory();
    if (system == null) return const PolicyFile.refused('file_unchecked');
    final ({int exitCode, String stdout, String stderr}) r;
    try {
      r = await run('$system\\WindowsPowerShell\\v1.0\\powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        _windowsScript.replaceAll('__MAX__', '$maxBytes'),
      ]);
    } on Object {
      // PowerShell is not there.
      return const PolicyFile.refused('file_unchecked');
    }
    final out = r.stdout.trim().split('\n').last.trim();
    // The check could not run here (PowerShell's Constrained Language mode
    // refuses its helper): not the file's fault.
    if (r.exitCode != 0) return const PolicyFile.refused('file_unchecked');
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
    return const PolicyFile.refused('file_unchecked');
  }
}

/// Windows' system folder (`C:\Windows\System32`), as Windows says it
/// (`GetSystemDirectoryW`); null elsewhere or when it does not answer.
String? windowsSystemDirectory() {
  if (!Platform.isWindows) return null;
  try {
    final kernel = DynamicLibrary.open('kernel32.dll');
    final getDirectory = kernel
        .lookupFunction<Uint32 Function(Pointer<Uint16>, Uint32), int Function(Pointer<Uint16>, int)>(
          'GetSystemDirectoryW',
        );
    final alloc = kernel.lookupFunction<Pointer<Uint16> Function(Uint32, IntPtr), Pointer<Uint16> Function(int, int)>(
      'LocalAlloc',
    );
    final free = kernel.lookupFunction<IntPtr Function(Pointer<Uint16>), int Function(Pointer<Uint16>)>('LocalFree');
    const size = 520;
    final buffer = alloc(0x40, size * 2); // LPTR: fixed, zeroed
    if (buffer.address == 0) return null;
    try {
      final length = getDirectory(buffer, size);
      if (length == 0 || length >= size) return null;
      return String.fromCharCodes(buffer.asTypedList(length));
    } finally {
      free(buffer);
    }
  } on Object {
    return null;
  }
}

/// What macOS's access list entries (the lines `ls -lde` prints under a
/// path, `0: user:clara allow write,append`) say: `file_access_list` when
/// an allow entry gives an account other than root or an administrators'
/// group write, append, delete, delete_child, chown or writesecurity; deny
/// entries and no list are fine.
String? macAccessListProblem(Iterable<String> lines) {
  // root, and macOS's administrators: wheel (root's group) and admin (the
  // accounts that may administer the Mac), as root owning the file is.
  const trusted = {'user:root', 'group:wheel', 'group:admin'};
  // On a folder, add_file and add_subdirectory (what `write` and `append`
  // are called there) only add entries: fine, as on Windows.
  const changes = {'write', 'append', 'delete', 'delete_child', 'chown', 'writesecurity'};
  for (final line in lines) {
    // A name can have spaces (`group:Domain Users`).
    final m = RegExp(r'^\s*\d+:\s+(.+?)\s+(inherited\s+)?(allow|deny)\s+(\S+)\s*$').firstMatch(line);
    if (m == null) return 'file_access_list';
    if (m[3] != 'allow' || trusted.contains(m[1])) continue;
    if (m[4]!.split(',').any(changes.contains)) return 'file_access_list';
  }
  return null;
}

/// The Windows check and read; it answers `NONE`, `REFUSED <code>` or
/// `OK <base64>`.
const _windowsScript = r'''
$ErrorActionPreference = 'Stop'
Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class NeoPbxPolicy {
  [DllImport("netapi32.dll", CharSet = CharSet.Unicode)]
  static extern int NetLocalGroupGetMembers(string server, string group, int level, out IntPtr buffer, int max, out int read, out int total, IntPtr resume);
  [DllImport("netapi32.dll")]
  static extern int NetApiBufferFree(IntPtr buffer);
  [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
  static extern bool ConvertSidToStringSidW(IntPtr sid, out IntPtr text);
  [DllImport("kernel32.dll")]
  static extern IntPtr LocalFree(IntPtr memory);
  // The direct members of a local group, by SID: no names, no network.
  public static string[] Members(string group) {
    IntPtr buffer; int read, total;
    if (NetLocalGroupGetMembers(null, group, 0, out buffer, -1, out read, out total, IntPtr.Zero) != 0) return new string[0];
    var list = new List<string>();
    try {
      for (int i = 0; i < read; i++) {
        IntPtr sid = Marshal.ReadIntPtr(buffer, i * IntPtr.Size);
        IntPtr text;
        if (ConvertSidToStringSidW(sid, out text)) { list.Add(Marshal.PtrToStringUni(text)); LocalFree(text); }
      }
    } finally { NetApiBufferFree(buffer); }
    return list.ToArray();
  }
}
"@
$max = __MAX__
$root = [Environment]::GetFolderPath('CommonApplicationData').TrimEnd('\')
$path = Join-Path $root 'NeoPBX\policy.json'
try { [void][System.IO.File]::GetAttributes($path) }
catch [System.IO.FileNotFoundException] { 'NONE'; exit 0 }
catch [System.IO.DirectoryNotFoundException] { 'NONE'; exit 0 }
catch { 'REFUSED file_unreadable'; exit 0 }
$fs = [System.IO.File]::Open($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
try {
  $sid = [System.Security.Principal.SecurityIdentifier]
  $admins = New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-544')
  $group = $admins.Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
  $trusted = @('S-1-5-32-544', 'S-1-5-18', 'S-1-5-80-956008885-3418522649-1831038044-1853292631-2271478464') + [NeoPbxPolicy]::Members($group)
  $R = [System.Security.AccessControl.FileSystemRights]
  $fileChanges = $R::WriteData -bor $R::AppendData -bor $R::WriteAttributes -bor $R::WriteExtendedAttributes -bor $R::Delete -bor $R::ChangePermissions -bor $R::TakeOwnership
  $folderChanges = $R::DeleteSubdirectoriesAndFiles -bor $R::Delete -bor $R::ChangePermissions -bor $R::TakeOwnership
  $items = @()
  $p = $path
  while ($p -and -not ($p -ieq $root)) { $items += $p; $p = [System.IO.Path]::GetDirectoryName($p) }
  if (-not $p) { 'REFUSED file_unreadable'; exit 0 }
  $isFile = $true
  foreach ($i in $items) {
    if ([System.IO.File]::GetAttributes($i) -band [System.IO.FileAttributes]::ReparsePoint) { 'REFUSED file_link'; exit 0 }
    $acl = Get-Acl -LiteralPath $i
    if ($trusted -notcontains $acl.GetOwner($sid).Value) { 'REFUSED file_owner'; exit 0 }
    foreach ($rule in $acl.GetAccessRules($true, $true, $sid)) {
      if ($rule.AccessControlType -ne 'Allow') { continue }
      if ($rule.PropagationFlags -band [System.Security.AccessControl.PropagationFlags]::InheritOnly) { continue }
      if ($trusted -contains $rule.IdentityReference.Value) { continue }
      $rights = [int64][int]$rule.FileSystemRights
      if ($isFile) {
        if (($rule.FileSystemRights -band $fileChanges) -ne 0 -or ($rights -band 0x50000000) -ne 0) { 'REFUSED file_writable'; exit 0 }
      } else {
        if (($rule.FileSystemRights -band $folderChanges) -ne 0 -or ($rights -band 0x10000000) -ne 0) { 'REFUSED file_writable'; exit 0 }
      }
    }
    $isFile = $false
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
  if (text != null) return DesktopPolicy.parse(text, json: file.json);
  final problem = file.problem;
  return problem == null ? DesktopPolicy.none : DesktopPolicy(problems: [problem]);
});

/// Where the server preset at the first start came from.
enum PresetSource { policy, commandLine }

/// The phone system to set up on the first start: the policy's, else
/// `--server=` of the start.
final presetServerProvider = FutureProvider<({String server, PresetSource source})?>((ref) async {
  if (!isDesktopPlatform) return null;
  final policy = await ref.watch(desktopPolicyProvider.future);
  final fromPolicy = policy.server;
  if (fromPolicy != null) return (server: fromPolicy, source: PresetSource.policy);
  final fromStart = await ref.watch(desktopLinksProvider).startServer();
  return fromStart == null ? null : (server: fromStart, source: PresetSource.commandLine);
});

/// The server's host (and port other than 443) as the person reads it:
/// an IPv6 address in brackets when a port follows, the whole kept left to
/// right in a right-to-left language.
String? serverHostText(String? server) {
  if (server == null) return null;
  final uri = Uri.tryParse(server.contains('://') ? server : 'https://$server');
  var host = uri?.host ?? '';
  if (host.isEmpty) return null;
  final port = uri!.hasPort && uri.port != 443 ? uri.port : null;
  if (host.contains(':') && port != null) host = '[$host]';
  return '\u2066${port == null ? host : '$host:$port'}\u2069';
}
