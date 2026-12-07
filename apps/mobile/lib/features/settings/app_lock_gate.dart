import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/app_security.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'settings_providers.dart';

/// Wraps the whole app: covers app content while inactive/backgrounded when
/// app lock is turned on, and locks behind the system biometric prompt on cold
/// launch or after the configured timeout.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  bool _initialChecked = false;
  bool _locked = false;
  bool _covered = false;
  bool _prompting = false;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final settings = ref.read(appLockSettingsProvider).value;
    if (settings == null || !settings.enabled) {
      if (_covered || _locked) {
        setState(() {
          _covered = false;
          _locked = false;
          _backgroundedAt = null;
        });
      }
      return;
    }

    final now = ref.read(settingsClockProvider)();
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (_prompting) return;
        _backgroundedAt ??= now;
        if (!_covered) setState(() => _covered = true);
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.resumed:
        final bg = _backgroundedAt;
        _backgroundedAt = null;
        final elapsed = bg == null ? Duration.zero : now.difference(bg);
        final shouldLock = _locked || (bg != null && elapsed >= Duration(seconds: settings.timeoutSeconds));
        setState(() {
          _covered = false;
          _locked = shouldLock;
        });
        if (shouldLock) {
          unawaited(_authenticate());
        }
    }
  }

  Future<void> _authenticate() async {
    if (_prompting || !mounted) return;
    final reason = context.l10n.settingsAppLockedReason;
    _prompting = true;
    try {
      final ok = await ref.read(biometricAuthenticatorProvider).authenticate(localizedReason: reason);
      if (!mounted) return;
      if (ok) {
        setState(() {
          _locked = false;
          _covered = false;
        });
      }
    } finally {
      _prompting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncSettings = ref.watch(appLockSettingsProvider);
    final settings = asyncSettings.value;
    if (settings != null && !_initialChecked) {
      _initialChecked = true;
      if (settings.enabled) {
        _locked = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_authenticate()));
      }
    } else if (settings != null && !settings.enabled && (_locked || _covered)) {
      _locked = false;
      _covered = false;
      _backgroundedAt = null;
    }

    return Stack(
      children: [
        ExcludeSemantics(excluding: _locked || _covered, child: widget.child),
        if (_covered) const Positioned.fill(child: _AppSwitcherCover()),
        if (_locked && !_covered) Positioned.fill(child: _LockedOverlay(onUnlock: _authenticate)),
      ],
    );
  }
}

/// Solid Quiet cover drawn when the app enters the app switcher so private
/// call, chat and account details never appear in OS previews.
class _AppSwitcherCover extends StatelessWidget {
  const _AppSwitcherCover();

  @override
  Widget build(BuildContext context) => ColoredBox(
    key: const Key('app-switcher-cover'),
    color: context.neo.bg,
    child: const Center(child: NeoLogo(semanticLabel: 'NeoPBX', height: 34)),
  );
}

class _LockedOverlay extends StatelessWidget {
  const _LockedOverlay({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    return Material(
      key: const Key('app-lock-screen'),
      color: c.bg,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: NeoSpace.s5, vertical: NeoSpace.s6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StateMark(icon: NeoIcons.lock),
                const SizedBox(height: NeoSpace.s4),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.settingsAppLockedTitle,
                    textAlign: TextAlign.center,
                    style: NeoText.pageTitle.copyWith(color: c.ink),
                  ),
                ),
                const SizedBox(height: NeoSpace.s3),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    l10n.settingsAppLockedReason,
                    textAlign: TextAlign.center,
                    style: NeoText.body.copyWith(color: c.ink2),
                  ),
                ),
                const SizedBox(height: NeoSpace.s5),
                NeoButton(label: l10n.settingsAppUnlock, kind: NeoButtonKind.primary, onPressed: onUnlock),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
