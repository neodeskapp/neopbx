import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx_car/neopbx_car.dart';

import 'fernhill_sample_data.dart';

void main() {
  runApp(const NeoPbxCarExampleApp());
}

class NeoPbxCarExampleApp extends StatefulWidget {
  const NeoPbxCarExampleApp({super.key, this.bridge});

  final CarBridge? bridge;

  @override
  State<NeoPbxCarExampleApp> createState() => _NeoPbxCarExampleAppState();
}

class _NeoPbxCarExampleAppState extends State<NeoPbxCarExampleApp> {
  late final CarBridge _bridge;
  late final bool _ownsBridge;
  late final MemoryCarDataSource _source;

  final List<String> _events = <String>[];
  StreamSubscription<CarCallRequest>? _callSub;
  StreamSubscription<CarVoicemailRequest>? _vmSub;
  StreamSubscription<CarDrivingState>? _drivingSub;

  String _languageCode = 'en';
  bool _signedIn = true;
  bool _locked = false;
  bool _includeSecondSystem = false;
  CarCapabilities? _capabilities;
  CarDrivingState _drivingState = CarDrivingState.disconnected;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ownsBridge = widget.bridge == null;
    _bridge = widget.bridge ?? PlatformCarBridge();
    _source = MemoryCarDataSource(
      buildFernhillSampleSnapshot(
        languageCode: _languageCode,
        signedIn: _signedIn,
        locked: _locked,
        includeSecondSystem: _includeSecondSystem,
      ),
    );
    unawaited(_startBridge());
  }

  Future<void> _startBridge() async {
    _callSub = _bridge.callRequests.listen((request) {
      final target = request.number ?? request.personName ?? request.contactId ?? '';
      final system = request.phoneSystemId ?? 'default';
      _addEvent('Call $target on $system (${request.origin.name})');
    });
    _vmSub = _bridge.voicemailRequests.listen((request) {
      _addEvent(
        'Play voicemail ${request.voicemailId} on ${request.phoneSystemId} '
        '(${request.origin.name})',
      );
    });
    _drivingSub = _bridge.drivingState.listen((state) {
      if (!mounted) {
        return;
      }
      setState(() {
        _drivingState = state;
      });
    });

    try {
      await _bridge.bind(_source);
      final caps = await _bridge.getCapabilities();
      if (!mounted) {
        return;
      }
      setState(() {
        _capabilities = caps;
        _drivingState = _bridge.currentDrivingState;
        _error = null;
      });
    } on PlatformException catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = err.message ?? err.code;
      });
    }
  }

  void _addEvent(String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _events.insert(0, message);
      if (_events.length > 20) {
        _events.removeLast();
      }
    });
  }

  void _pushSnapshot() {
    _source.update(
      buildFernhillSampleSnapshot(
        languageCode: _languageCode,
        signedIn: _signedIn,
        locked: _locked,
        includeSecondSystem: _includeSecondSystem,
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_callSub?.cancel());
    unawaited(_vmSub?.cancel());
    unawaited(_drivingSub?.cancel());
    unawaited(_source.dispose());
    if (_ownsBridge) {
      unawaited(_bridge.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caps = _capabilities;
    return MaterialApp(
      title: 'NeoPBX',
      home: Scaffold(
        appBar: AppBar(title: const Text('NeoPBX car example')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            const Text('Fernhill IT sample data (+49 30 23125 000 to 999)'),
            const SizedBox(height: 12),
            if (_error != null) Text('Error: $_error'),
            if (caps != null)
              Text(
                'Platform: ${caps.platform.name}, '
                'car UI enabled: ${caps.carUiEnabled}, '
                'keypad allowed: ${caps.keypadAllowed}, '
                'max list items: ${caps.maxListItems}',
              ),
            Text(
              'Connection: ${_drivingState.connected ? _drivingState.platform.name : 'disconnected'}',
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _languageCode = _languageCode == 'en' ? 'de' : 'en';
                    });
                    _pushSnapshot();
                  },
                  child: Text('Language: $_languageCode'),
                ),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _signedIn = !_signedIn;
                    });
                    _pushSnapshot();
                  },
                  child: Text(_signedIn ? 'Signed in' : 'Signed out'),
                ),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _locked = !_locked;
                    });
                    _pushSnapshot();
                  },
                  child: Text(_locked ? 'App locked' : 'App unlocked'),
                ),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _includeSecondSystem = !_includeSecondSystem;
                    });
                    _pushSnapshot();
                  },
                  child: Text(
                    _includeSecondSystem ? 'Two phone systems' : 'One phone system',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Requests from car or voice'),
            const SizedBox(height: 8),
            if (_events.isEmpty)
              const Text('No requests yet')
            else
              for (final entry in _events)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(entry),
                ),
          ],
        ),
      ),
    );
  }
}
