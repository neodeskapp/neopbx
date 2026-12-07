import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/platform/dial_clipboard.dart';
import '../settings/settings_providers.dart';
import 'dial_controller.dart';
import 'number_format.dart';

/// An in-memory offer shown quietly on the dial pad when the clipboard holds
/// (or on iOS probably holds) a phone number. Never logged or stored.
@immutable
class SmartPasteOffer {
  const SmartPasteOffer({this.number, this.token});

  /// Cleaned dialable number when already read (Android), or null when only
  /// detected via OS pattern detection (iOS) so the clipboard is read on tap.
  final String? number;

  /// Opaque clipboard generation token (`changeCount` / `timestamp`) kept only
  /// in memory to avoid repeating or re-reading the same clipboard item.
  final String? token;

  bool get hasKnownNumber => number != null && number!.isNotEmpty;
}

final smartPasteProvider = NotifierProvider<SmartPasteController, SmartPasteOffer?>(SmartPasteController.new);

class SmartPasteController extends Notifier<SmartPasteOffer?> {
  late final List<int> _salt = _makeSalt();
  final Set<String> _handledTokens = <String>{};
  final Set<String> _handledHashes = <String>{};
  String? _lastProbedToken;

  static List<int> _makeSalt() {
    final rng = Random.secure();
    return List<int>.generate(16, (_) => rng.nextInt(256), growable: false);
  }

  String _fingerprint(String number) {
    final canonical = canonicalNumber(number);
    return sha256.convert(<int>[..._salt, ...utf8.encode(canonical)]).toString();
  }

  bool get _enabled => ref.read(callSettingsProvider).value?.smartPaste ?? true;

  @override
  SmartPasteOffer? build() {
    final enabled = ref.watch(callSettingsProvider.select((s) => s.value?.smartPaste ?? true));
    ref.listen(dialProvider.select((s) => s.isEmpty), (_, isEmpty) {
      if (!isEmpty && state != null) state = null;
    });
    if (!enabled) return null;
    return null;
  }

  /// Checks the system clipboard when the dial pad is visible and empty.
  Future<void> checkClipboard() async {
    if (!_enabled) {
      state = null;
      return;
    }
    if (!ref.read(dialProvider).isEmpty) {
      state = null;
      return;
    }
    final probe = await ref.read(dialClipboardProvider).probe(lastSeenToken: _lastProbedToken);
    if (!ref.mounted) return;
    if (!_enabled || !ref.read(dialProvider).isEmpty) {
      state = null;
      return;
    }

    final token = probe.token;
    switch (probe.status) {
      case ClipboardProbeStatus.unchanged:
        if (token != null && _handledTokens.contains(token)) state = null;
      case ClipboardProbeStatus.none:
        if (token != null) _lastProbedToken = token;
        state = null;
      case ClipboardProbeStatus.probablePhoneNumber:
        if (token != null) {
          _lastProbedToken = token;
          if (_handledTokens.contains(token)) {
            state = null;
            return;
          }
        }
        state = SmartPasteOffer(token: token);
      case ClipboardProbeStatus.text:
        if (token != null) {
          _lastProbedToken = token;
          if (_handledTokens.contains(token)) {
            state = null;
            return;
          }
        }
        final extracted = extractSmartPastePhoneNumber(probe.text ?? '');
        if (extracted == null) {
          if (token != null) _handledTokens.add(token);
          state = null;
          return;
        }
        if (_handledHashes.contains(_fingerprint(extracted))) {
          if (token != null) _handledTokens.add(token);
          state = null;
          return;
        }
        state = SmartPasteOffer(number: extracted, token: token);
    }
  }

  /// Dismisses the current offer and remembers it in memory so the same clip
  /// or number is not offered again.
  void dismiss() {
    final current = state;
    if (current == null) return;
    if (current.token != null) _handledTokens.add(current.token!);
    if (current.hasKnownNumber) _handledHashes.add(_fingerprint(current.number!));
    state = null;
  }

  /// Resolves the offered number for calling (reading the clipboard on iOS
  /// only now, after the user tapped) and marks it handled so it is not
  /// offered again.
  Future<String?> takeForCall() async {
    final current = state;
    if (current == null) return null;
    state = null;
    if (current.token != null) _handledTokens.add(current.token!);
    if (current.hasKnownNumber) {
      _handledHashes.add(_fingerprint(current.number!));
      return current.number!;
    }
    final raw = await ref.read(dialClipboardProvider).readText();
    if (!ref.mounted) return null;
    final extracted = extractPastedPhoneNumber(raw ?? '');
    if (extracted == null) {
      ref.read(dialProvider.notifier).tryPasteNumber(raw ?? '');
      return null;
    }
    _handledHashes.add(_fingerprint(extracted));
    return extracted;
  }

  /// Resolves the offered number and puts it into the dial pad field (reading
  /// the clipboard on iOS only now, after the user tapped).
  Future<bool> takeForPaste() async {
    final current = state;
    if (current == null) return false;
    state = null;
    if (current.token != null) _handledTokens.add(current.token!);
    if (current.hasKnownNumber) {
      _handledHashes.add(_fingerprint(current.number!));
      return ref.read(dialProvider.notifier).tryPasteNumber(current.number!);
    }
    final raw = await ref.read(dialClipboardProvider).readText();
    if (!ref.mounted) return false;
    final ok = ref.read(dialProvider.notifier).tryPasteNumber(raw ?? '');
    if (ok) {
      final typed = ref.read(dialProvider).typed;
      if (typed.isNotEmpty) _handledHashes.add(_fingerprint(typed));
    }
    return ok;
  }
}
