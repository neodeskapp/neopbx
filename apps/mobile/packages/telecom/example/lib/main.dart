import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:telecom/telecom.dart';

void main() {
  runApp(const TelecomExampleApp());
}

/// Developer test bench for triggering every native call system path by hand.
class TelecomExampleApp extends StatelessWidget {
  const TelecomExampleApp({super.key, this.telecom});

  final Telecom? telecom;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NeoPBX Telecom',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E5E2A)),
        useMaterial3: true,
      ),
      home: TelecomWorkbenchPage(telecom: telecom),
    );
  }
}

class TelecomWorkbenchPage extends StatefulWidget {
  const TelecomWorkbenchPage({super.key, this.telecom});

  final Telecom? telecom;

  @override
  State<TelecomWorkbenchPage> createState() => _TelecomWorkbenchPageState();
}

class _TelecomWorkbenchPageState extends State<TelecomWorkbenchPage> {
  late final Telecom _telecom;
  late final bool _ownsTelecom;
  StreamSubscription<TelecomEvent>? _subscription;

  final List<String> _activeCallIds = <String>[];
  final Map<String, bool> _heldState = <String, bool>{};
  final Map<String, bool> _mutedState = <String, bool>{};
  final List<String> _eventLog = <String>[];

  List<AudioRoute> _routes = const <AudioRoute>[];
  AudioRoute? _currentRoute;
  TelecomPermissionsStatus? _permissions;
  PushTokens? _pushTokens;

  int _maxCallGroups = 2;
  bool _includesCallsInRecents = true;
  bool _supportsVideo = true;
  bool _proximityEnabled = false;
  bool _proximityNear = false;
  bool _audioSessionActive = false;
  TelecomEndReason _selectedEndReason = TelecomEndReason.remoteEnded;
  int _callCounter = 0;
  String? _lastPushHandle;

  @override
  void initState() {
    super.initState();
    _ownsTelecom = widget.telecom == null;
    _telecom = widget.telecom ?? PlatformTelecom();
    _subscription = _telecom.events.listen(_handleEvent);
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    if (_ownsTelecom) {
      unawaited(_telecom.dispose());
    }
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await _runAction('Configure provider', _applyConfig);
    await _runAction('Read permissions', _refreshPermissions);
    await _runAction('Read audio routes', _refreshAudioRoutes);
  }

  void _appendLog(String line) {
    if (!mounted) {
      return;
    }
    setState(() {
      _eventLog.insert(0, line);
      if (_eventLog.length > 80) {
        _eventLog.removeRange(80, _eventLog.length);
      }
    });
  }

  Future<void> _runAction(String label, Future<void> Function() action) async {
    try {
      await action();
      _appendLog('OK: $label');
    } catch (error) {
      _appendLog('Error ($label): $error');
    }
  }

  void _handleEvent(TelecomEvent event) {
    if (!mounted) {
      return;
    }
    setState(() {
      switch (event) {
        case CallAnsweredEvent(:final callId):
          _heldState[callId] = false;
          _appendLog('Event: answered $callId');
        case CallEndedEvent(:final callId, :final reason):
          _activeCallIds.remove(callId);
          _heldState.remove(callId);
          _mutedState.remove(callId);
          _appendLog('Event: ended $callId (${reason.name})');
        case CallHeldEvent(:final callId, :final held):
          _heldState[callId] = held;
          _appendLog('Event: ${held ? 'held' : 'resumed'} $callId');
        case CallMutedEvent(:final callId, :final muted):
          _mutedState[callId] = muted;
          _appendLog('Event: ${muted ? 'muted' : 'unmuted'} $callId');
        case CallDtmfEvent(:final callId, :final digits):
          _appendLog('Event: DTMF $digits on $callId');
        case CallsGroupedEvent(:final callId, :final groupWithCallId):
          _appendLog('Event: grouped $callId with $groupWithCallId');
        case CallsSwappedEvent(:final activeCallId, :final heldCallId):
          _heldState[activeCallId] = false;
          _heldState[heldCallId] = true;
          _appendLog('Event: swapped active $activeCallId, held $heldCallId');
        case OutgoingCallStartedEvent(:final callId, :final handle):
          if (!_activeCallIds.contains(callId)) {
            _activeCallIds.add(callId);
          }
          _appendLog('Event: system outgoing $callId to $handle');
        case AudioSessionStateEvent(:final active):
          _audioSessionActive = active;
          _appendLog('Event: audio session ${active ? 'active' : 'inactive'}');
        case AudioRoutesChangedEvent(:final routes, :final current):
          _routes = routes;
          _currentRoute = current;
          _appendLog('Event: audio route ${current?.name ?? 'none'}');
        case ProximityChangedEvent(:final isNear):
          _proximityNear = isNear;
          _appendLog('Event: proximity ${isNear ? 'near' : 'far'}');
        case PushTokensChangedEvent(:final tokens):
          _pushTokens = tokens;
          _appendLog(
            'Event: push tokens (compiled=${tokens.pushCompiledIn})',
          );
        case PushWakeReceivedEvent(:final payload, :final provisionalCallId):
          if (provisionalCallId != null &&
              payload.kind == PushWakeKind.incomingCall &&
              !payload.alreadyEnded &&
              !_activeCallIds.contains(provisionalCallId)) {
            _activeCallIds.add(provisionalCallId);
          }
          _appendLog(
            'Event: push ${payload.kind.name} handle=${payload.handle} call=$provisionalCallId',
          );
          if (provisionalCallId != null &&
              payload.kind == PushWakeKind.incomingCall &&
              !payload.alreadyEnded) {
            unawaited(_fillNameAfterDelay(provisionalCallId));
          }
      }
    });
  }

  Future<void> _fillNameAfterDelay(String callId) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted || !_activeCallIds.contains(callId)) {
      return;
    }
    await _runAction(
      'Update caller name for $callId',
      () => _telecom.updateCall(
        CallUpdate(
          callId: callId,
          displayName: 'Anna Weber, Fernhill IT',
          handle: '+493023125104',
          handleType: TelecomHandleType.phoneNumber,
        ),
      ),
    );
  }

  String _nextCallId() {
    _callCounter++;
    final suffix = _callCounter.toString().padLeft(12, '0');
    return '00000000-0000-4000-8000-$suffix';
  }

  Future<void> _applyConfig() {
    return _telecom.configure(
      TelecomConfig(
        appName: 'NeoPBX',
        maxCallGroups: _maxCallGroups,
        maxCallsPerCallGroup: _maxCallGroups,
        supportsVideo: _supportsVideo,
        includesCallsInRecents: _includesCallsInRecents,
      ),
    );
  }

  Future<void> _refreshPermissions() async {
    final status = await _telecom.getPermissionsStatus();
    if (mounted) {
      setState(() => _permissions = status);
    }
  }

  Future<void> _refreshAudioRoutes() async {
    final routes = await _telecom.getAudioRoutes();
    final current = await _telecom.getCurrentAudioRoute();
    if (mounted) {
      setState(() {
        _routes = routes;
        _currentRoute = current;
      });
    }
  }

  Future<void> _triggerIncomingCall({bool delayedName = false}) async {
    final callId = _nextCallId();
    final number = _activeCallIds.isEmpty ? '+493023125101' : '+493023125102';
    final name = delayedName
        ? null
        : (_activeCallIds.isEmpty
              ? 'Jonas Richter, Fernhill IT'
              : 'Klara Hoffmann, Fernhill IT');
    await _telecom.reportIncomingCall(
      IncomingCallRequest(
        callId: callId,
        handle: number,
        handleType: TelecomHandleType.phoneNumber,
        displayName: name,
        serverId: 'pbx.example.org',
      ),
    );
    if (mounted) {
      setState(() {
        _activeCallIds.add(callId);
        _heldState[callId] = false;
        _mutedState[callId] = false;
      });
    }
    if (delayedName) {
      unawaited(_fillNameAfterDelay(callId));
    }
  }

  Future<void> _triggerOutgoingCall() async {
    final callId = _nextCallId();
    await _telecom.startOutgoingCall(
      OutgoingCallRequest(
        callId: callId,
        handle: '+493023125103',
        handleType: TelecomHandleType.phoneNumber,
        displayName: 'Fernhill IT reception',
        serverId: 'pbx.example.org',
      ),
    );
    await _telecom.reportOutgoingCallConnecting(callId);
    await _telecom.reportCallConnected(callId);
    if (mounted) {
      setState(() {
        _activeCallIds.add(callId);
        _heldState[callId] = false;
        _mutedState[callId] = false;
      });
    }
  }

  Future<void> _simulateIncomingPush({bool alreadyEnded = false}) async {
    final handle = 'wake-${_callCounter + 1}';
    _lastPushHandle = handle;
    await _telecom.simulatePush(
      PushWakePayload(
        handle: handle,
        serverId: 'pbx.example.org',
        kind: PushWakeKind.incomingCall,
        alreadyEnded: alreadyEnded,
      ),
    );
  }

  Future<void> _simulateEndedElsewherePush() async {
    final handle = _lastPushHandle ?? 'wake-1';
    await _telecom.simulatePush(
      PushWakePayload(
        handle: handle,
        serverId: 'pbx.example.org',
        kind: PushWakeKind.callEndedElsewhere,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryCallId = _activeCallIds.isNotEmpty ? _activeCallIds.first : null;
    final secondaryCallId = _activeCallIds.length > 1 ? _activeCallIds[1] : null;

    return Scaffold(
      appBar: AppBar(title: const Text('NeoPBX Telecom')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _Section(
            title: 'Calls',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton(
                  onPressed: () =>
                      _runAction('Incoming call', _triggerIncomingCall),
                  child: const Text('Incoming call'),
                ),
                OutlinedButton(
                  onPressed: () => _runAction(
                    'Incoming call (delayed name)',
                    () => _triggerIncomingCall(delayedName: true),
                  ),
                  child: const Text('Incoming (delayed name)'),
                ),
                FilledButton.tonal(
                  onPressed: () =>
                      _runAction('Outgoing call', _triggerOutgoingCall),
                  child: const Text('Outgoing call'),
                ),
                OutlinedButton(
                  onPressed: primaryCallId == null
                      ? null
                      : () {
                          final held = !(_heldState[primaryCallId] ?? false);
                          _runAction(
                            held ? 'Hold call' : 'Resume call',
                            () => _telecom.setHeld(primaryCallId, held: held),
                          );
                        },
                  child: Text(
                    primaryCallId != null && (_heldState[primaryCallId] ?? false)
                        ? 'Resume'
                        : 'Hold',
                  ),
                ),
                OutlinedButton(
                  onPressed: primaryCallId == null
                      ? null
                      : () {
                          final muted = !(_mutedState[primaryCallId] ?? false);
                          _runAction(
                            muted ? 'Mute call' : 'Unmute call',
                            () =>
                                _telecom.setMuted(primaryCallId, muted: muted),
                          );
                        },
                  child: Text(
                    primaryCallId != null &&
                            (_mutedState[primaryCallId] ?? false)
                        ? 'Unmute'
                        : 'Mute',
                  ),
                ),
                OutlinedButton(
                  onPressed: primaryCallId != null && secondaryCallId != null
                      ? () => _runAction(
                            'Swap two calls',
                            () => _telecom.swapCalls(
                              activeCallId: primaryCallId,
                              heldCallId: secondaryCallId,
                            ),
                          )
                      : null,
                  child: const Text('Swap two calls'),
                ),
                OutlinedButton(
                  onPressed: primaryCallId != null && secondaryCallId != null
                      ? () => _runAction(
                            'Group two calls',
                            () => _telecom.groupCalls(
                              callId: primaryCallId,
                              groupWithCallId: secondaryCallId,
                            ),
                          )
                      : null,
                  child: const Text('Group two calls'),
                ),
                DropdownButton<TelecomEndReason>(
                  value: _selectedEndReason,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedEndReason = value);
                    }
                  },
                  items: TelecomEndReason.values
                      .map(
                        (reason) => DropdownMenuItem<TelecomEndReason>(
                          value: reason,
                          child: Text(reason.name),
                        ),
                      )
                      .toList(),
                ),
                FilledButton(
                  onPressed: primaryCallId == null
                      ? null
                      : () => _runAction('End call', () async {
                            await _telecom.endCall(
                              primaryCallId,
                              reason: _selectedEndReason,
                            );
                            if (mounted) {
                              setState(() {
                                _activeCallIds.remove(primaryCallId);
                                _heldState.remove(primaryCallId);
                                _mutedState.remove(primaryCallId);
                              });
                            }
                          }),
                  child: const Text('End call'),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Simulated push',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.tonal(
                  onPressed: () =>
                      _runAction('Simulate incoming push', _simulateIncomingPush),
                  child: const Text('Push incoming wake'),
                ),
                OutlinedButton(
                  onPressed: () => _runAction(
                    'Simulate ended elsewhere push',
                    _simulateEndedElsewherePush,
                  ),
                  child: const Text('Push ended elsewhere'),
                ),
                OutlinedButton(
                  onPressed: () => _runAction(
                    'Simulate already ended push',
                    () => _simulateIncomingPush(alreadyEnded: true),
                  ),
                  child: const Text('Push already ended'),
                ),
                OutlinedButton(
                  onPressed: () => _runAction('Register push', () async {
                    final tokens = await _telecom.registerForPush();
                    if (mounted) {
                      setState(() => _pushTokens = tokens);
                    }
                  }),
                  child: const Text('Register push'),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Audio routes and proximity',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Audio session: ${_audioSessionActive ? 'active' : 'inactive'}, '
                  'current route: ${_currentRoute?.name ?? 'none'}',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final route in _routes)
                      ChoiceChip(
                        label: Text('${route.name} (${route.type.name})'),
                        selected: route.isCurrent,
                        onSelected: (_) => _runAction(
                          'Set route ${route.name}',
                          () => _telecom.setAudioRoute(route.id),
                        ),
                      ),
                    OutlinedButton(
                      onPressed: () =>
                          _runAction('Refresh routes', _refreshAudioRoutes),
                      child: const Text('Refresh routes'),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Proximity sensor (${_proximityNear ? 'near' : 'far'})',
                  ),
                  value: _proximityEnabled,
                  onChanged: (value) {
                    setState(() => _proximityEnabled = value);
                    unawaited(
                      _runAction(
                        'Set proximity $value',
                        () => _telecom.setProximityEnabled(value),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          _Section(
            title: 'Provider settings and permissions',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show calls in recent calls list'),
                  value: _includesCallsInRecents,
                  onChanged: (value) {
                    setState(() => _includesCallsInRecents = value);
                    unawaited(_runAction('Apply config', _applyConfig));
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Allow two calls at once'),
                  value: _maxCallGroups == 2,
                  onChanged: (value) {
                    setState(() => _maxCallGroups = value ? 2 : 1);
                    unawaited(_runAction('Apply config', _applyConfig));
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Video calling'),
                  value: _supportsVideo,
                  onChanged: (value) {
                    setState(() => _supportsVideo = value);
                    unawaited(_runAction('Apply config', _applyConfig));
                  },
                ),
                if (_permissions != null)
                  Text(
                    'Notifications: ${_permissions!.notificationsGranted}, '
                    'full-screen intent: ${_permissions!.fullScreenIntentGranted}, '
                    'Bluetooth: ${_permissions!.bluetoothConnectGranted}, '
                    'battery restricted: ${_permissions!.batteryOptimizationRestricted}, '
                    'push compiled in: ${_permissions!.pushCompiledIn}',
                  ),
                if (_pushTokens != null)
                  Text(
                    'Push compiled in: ${_pushTokens!.pushCompiledIn}, '
                    'VoIP token: ${_pushTokens!.voipToken ?? 'none'}, '
                    'FCM token: ${_pushTokens!.fcmToken ?? 'none'}',
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: () => _runAction(
                        'Request permissions',
                        () async {
                          final status = await _telecom.requestPermissions();
                          if (mounted) {
                            setState(() => _permissions = status);
                          }
                        },
                      ),
                      child: const Text('Request permissions'),
                    ),
                    OutlinedButton(
                      onPressed: () => _runAction(
                        'Open battery settings',
                        _telecom.openBatteryOptimizationSettings,
                      ),
                      child: const Text('Battery settings'),
                    ),
                    OutlinedButton(
                      onPressed: () => _runAction(
                        'Open full-screen intent settings',
                        _telecom.openFullScreenIntentSettings,
                      ),
                      child: const Text('Full-screen settings'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Section(
            title: 'Event log',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _eventLog.isEmpty
                  ? const <Widget>[Text('No events yet.')]
                  : _eventLog
                        .map((entry) => Text(entry))
                        .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Divider(),
          child,
        ],
      ),
    );
  }
}
