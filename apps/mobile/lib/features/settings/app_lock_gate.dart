import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/app_security.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'settings_providers.dart';

/// Wraps the whole app: covers app content while inactive/backgrounded whenever
/// app-switcher protection is active (any signed-in phone system, an open
/// sign-in step, or biometric app lock), and locks behind the system biometric
/// prompt on cold launch or after the configured timeout when app lock is on.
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
  (bool, bool)? _lastShieldState;
  DateTime? _backgroundedWall;
  Duration? _backgroundedMono;
  int? _backgroundedBootMs;
  int _bgGeneration = 0;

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
  Future<bool> didPopRoute() async => !_initialChecked || _locked || _covered;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final settings = ref.read(appLockSettingsProvider).value;
    final lockEnabled = settings?.enabled ?? false;
    final protectSwitcher = ref.read(appSwitcherProtectedProvider);
    final inSettingsAuth = ref.read(appLockSettingsProvider.notifier).inAppAuthInProgress;

    if (!lockEnabled) {
      if (!protectSwitcher) {
        if (_covered || _locked) {
          setState(() {
            _covered = false;
            _locked = false;
            _clearBackgroundTimestamps();
          });
        }
        return;
      }
      switch (state) {
        case AppLifecycleState.inactive:
        case AppLifecycleState.hidden:
        case AppLifecycleState.paused:
          if (inSettingsAuth && state == AppLifecycleState.inactive) return;
          if (!_covered) setState(() => _covered = true);
        case AppLifecycleState.detached:
          break;
        case AppLifecycleState.resumed:
          if (_covered || _locked) {
            setState(() {
              _covered = false;
              _locked = false;
              _clearBackgroundTimestamps();
            });
          }
      }
      return;
    }

    final wallNow = ref.read(settingsClockProvider)();
    final monoNow = ref.read(monotonicClockProvider)();

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (_prompting || inSettingsAuth) {
          if (state != AppLifecycleState.inactive && !_covered) {
            setState(() => _covered = true);
          }
          return;
        }
        FocusManager.instance.primaryFocus?.unfocus();
        final firstBg = _backgroundedWall == null;
        _backgroundedWall ??= wallNow;
        _backgroundedMono ??= monoNow;
        if (firstBg) {
          final token = ++_bgGeneration;
          unawaited(
            ref.read(appSwitcherShieldProvider).elapsedRealtimeMs().then((ms) {
              if (mounted && _bgGeneration == token && _backgroundedWall != null) {
                _backgroundedBootMs ??= ms;
              }
            }),
          );
        }
        if (!_covered) setState(() => _covered = true);
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.resumed:
        final token = ++_bgGeneration;
        final bgWall = _backgroundedWall;
        final bgMono = _backgroundedMono;
        final bgBoot = _backgroundedBootMs;
        _clearBackgroundTimestamps();

        final timeout = Duration(seconds: settings!.timeoutSeconds);
        final wallElapsed = bgWall == null ? null : wallNow.difference(bgWall);
        final monoElapsed = bgMono == null ? null : monoNow - bgMono;
        // Rewinding the system clock makes wallElapsed negative -> lock at once.
        final immediateLock =
            _locked ||
            (wallElapsed != null && (wallElapsed.isNegative || wallElapsed >= timeout)) ||
            (monoElapsed != null && (monoElapsed.isNegative || monoElapsed >= timeout));

        if (immediateLock || bgBoot == null) {
          if (immediateLock) FocusManager.instance.primaryFocus?.unfocus();
          setState(() {
            _covered = false;
            _locked = immediateLock;
          });
          if (immediateLock) {
            unawaited(_authenticate());
          }
          return;
        }

        // Verify monotonic boot uptime (which ticks across deep sleep) before
        // uncovering the screen when wall time appears within the timeout.
        unawaited(_verifyBootElapsedAndUncover(token: token, bgBootMs: bgBoot, timeout: timeout));
    }
  }

  void _clearBackgroundTimestamps() {
    _backgroundedWall = null;
    _backgroundedMono = null;
    _backgroundedBootMs = null;
  }

  Future<void> _verifyBootElapsedAndUncover({
    required int token,
    required int bgBootMs,
    required Duration timeout,
  }) async {
    final bootNow = await ref.read(appSwitcherShieldProvider).elapsedRealtimeMs();
    if (!mounted || _bgGeneration != token) return;
    final bootLock = bootNow == null || bootNow < bgBootMs || Duration(milliseconds: bootNow - bgBootMs) >= timeout;
    final shouldLock = _locked || bootLock;
    if (shouldLock) FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _covered = false;
      _locked = shouldLock;
    });
    if (shouldLock) {
      unawaited(_authenticate());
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
    final lockEnabled = settings?.enabled ?? false;
    final protectSwitcher = ref.watch(appSwitcherProtectedProvider);
    final shieldState = (protectSwitcher, lockEnabled);
    if (_lastShieldState != shieldState) {
      _lastShieldState = shieldState;
      unawaited(ref.read(appSwitcherShieldProvider).setProtected(protectSwitcher, blockScreenshots: lockEnabled));
    }
    if (!_initialChecked) {
      if (settings != null) {
        _initialChecked = true;
        if (settings.enabled) {
          _locked = true;
          FocusManager.instance.primaryFocus?.unfocus();
          WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_authenticate()));
        }
      } else if (asyncSettings.hasError) {
        // Fail closed if preferences cannot be read.
        _initialChecked = true;
        _locked = true;
        FocusManager.instance.primaryFocus?.unfocus();
        WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_authenticate()));
      }
    } else if (settings != null && !settings.enabled) {
      if (_locked) {
        _locked = false;
        _clearBackgroundTimestamps();
      }
      if (!protectSwitcher && _covered) {
        _covered = false;
      }
    }

    final showCover = !_initialChecked || _covered;
    final blocked = showCover || _locked;

    return Stack(
      children: [
        ExcludeSemantics(
          excluding: blocked,
          child: ExcludeFocus(
            excluding: blocked,
            child: IgnorePointer(ignoring: blocked, child: widget.child),
          ),
        ),
        if (showCover) const Positioned.fill(child: _AppSwitcherCover()),
        if (_locked && !showCover) Positioned.fill(child: _LockedOverlay(onUnlock: _authenticate)),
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
