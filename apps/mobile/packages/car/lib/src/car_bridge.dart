import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'car_data_source.dart';
import 'car_strings.dart';
import 'distraction.dart';
import 'messages.g.dart';
import 'models.dart';
import 'wire_codec.dart';

/// Optional resolver provided by the main app to supply translated strings for
/// all 26 product languages from its own language pipeline.
typedef CarStringsResolver = CarStrings Function(String languageCode);

/// Bridge between the phone app and the CarPlay / Android Auto / voice host.
abstract interface class CarBridge {
  /// Fires whenever the driver asks to place a call from the car screen, Siri
  /// or Google Assistant.
  Stream<CarCallRequest> get callRequests;

  /// Fires whenever the driver opens a voicemail message in the car to play it.
  Stream<CarVoicemailRequest> get voicemailRequests;

  /// Fires whenever the car connection, driving restriction or host item cap
  /// changes.
  Stream<CarDrivingState> get drivingState;

  /// Most recent host driving state.
  CarDrivingState get currentDrivingState;

  /// Attaches [source], pushes the initial snapshot and listens to changes.
  ///
  /// When [stringsResolver] is supplied, the bridge asks it for localized
  /// strings whenever the snapshot's language changes; otherwise it uses
  /// [CarStringsTable.resolve].
  Future<void> bind(
    CarDataSource source, {
    CarStringsResolver? stringsResolver,
  });

  /// Forces an immediate reload and push from the bound [CarDataSource].
  ///
  /// When the vehicle is actively moving and [allowWhileDriving] is false, the
  /// update is deferred until the vehicle stops or disconnects so lists stay
  /// static while driving.
  Future<void> syncNow({bool allowWhileDriving = false});

  /// Pushes updated localized strings directly from the app's language
  /// pipeline.
  Future<void> updateStrings(CarStrings strings);

  /// Donates contacts to Siri (`INVocabulary`) and Android Shortcuts
  /// (`actions.intent.CREATE_CALL`) for voice calling.
  Future<void> donateContacts(List<CarFavourite> contacts);

  /// Returns the active platform's capabilities and whether CarPlay / Android
  /// Auto UI is enabled in this build.
  Future<CarCapabilities> getCapabilities();

  /// Stops listening to the data source and platform callbacks.
  Future<void> dispose();
}

/// Platform-backed [CarBridge] communicating over Pigeon channels.
class PlatformCarBridge implements CarBridge {
  PlatformCarBridge({
    CarHostApi? hostApi,
    BinaryMessenger? binaryMessenger,
    this._registerFlutterApi = true,
  }) : _hostApi = hostApi ?? CarHostApi(binaryMessenger: binaryMessenger),
       _binaryMessenger = binaryMessenger;

  final CarHostApi _hostApi;
  final BinaryMessenger? _binaryMessenger;
  final bool _registerFlutterApi;

  final StreamController<CarCallRequest> _callController =
      StreamController<CarCallRequest>.broadcast();
  final StreamController<CarVoicemailRequest> _voicemailController =
      StreamController<CarVoicemailRequest>.broadcast();
  final StreamController<CarDrivingState> _drivingController =
      StreamController<CarDrivingState>.broadcast();

  CarDataSource? _source;
  CarStringsResolver? _stringsResolver;
  CarStrings? _explicitStrings;
  String? _explicitStringsLanguage;
  String? _lastLanguageCode;
  StreamSubscription<void>? _sourceSubscription;
  CarDrivingState _currentDrivingState = CarDrivingState.disconnected;
  bool _hasPushedInitialSnapshot = false;
  bool _lastPushedSignedIn = true;
  bool _lastPushedLocked = false;
  bool _pendingDeferredSync = false;
  int _syncGeneration = 0;
  bool _flutterApiRegistered = false;
  bool _disposed = false;

  @override
  Stream<CarCallRequest> get callRequests => _callController.stream;

  @override
  Stream<CarVoicemailRequest> get voicemailRequests =>
      _voicemailController.stream;

  @override
  Stream<CarDrivingState> get drivingState => _drivingController.stream;

  @override
  CarDrivingState get currentDrivingState => _currentDrivingState;

  @override
  Future<void> bind(
    CarDataSource source, {
    CarStringsResolver? stringsResolver,
  }) async {
    _ensureNotDisposed();
    await _sourceSubscription?.cancel();
    _source = source;
    _stringsResolver = stringsResolver;
    _hasPushedInitialSnapshot = false;
    _pendingDeferredSync = false;
    _syncGeneration = 0;

    if (_registerFlutterApi && !_flutterApiRegistered) {
      CarFlutterApi.setUp(
        _FlutterApiReceiver(this),
        binaryMessenger: _binaryMessenger,
      );
      _flutterApiRegistered = true;
    }

    final initialDriving = await _hostApi.getDrivingState();
    _currentDrivingState = fromWireDrivingState(initialDriving);

    await syncNow(allowWhileDriving: true);

    _sourceSubscription = source.onChanged.listen((_) {
      unawaited(syncNow());
    });

    final pendingCalls = await _hostApi.takePendingCallRequests();
    for (final wire in pendingCalls) {
      _emitCallRequest(fromWireCallRequest(wire));
    }

    final pendingVoicemails = await _hostApi.takePendingVoicemailRequests();
    for (final wire in pendingVoicemails) {
      _emitVoicemailRequest(fromWireVoicemailRequest(wire));
    }
  }

  @override
  Future<void> syncNow({bool allowWhileDriving = false}) async {
    _ensureNotDisposed();
    final source = _source;
    if (source == null) {
      return;
    }

    final generation = ++_syncGeneration;
    final rawSnapshot = await source.loadSnapshot();
    if (_disposed || generation != _syncGeneration) {
      return;
    }

    final securityStateChanged =
        rawSnapshot.signedIn != _lastPushedSignedIn ||
        rawSnapshot.locked != _lastPushedLocked;

    if (_hasPushedInitialSnapshot &&
        _currentDrivingState.connected &&
        _currentDrivingState.driving &&
        !allowWhileDriving &&
        !securityStateChanged &&
        rawSnapshot.signedIn &&
        !rawSnapshot.locked) {
      _pendingDeferredSync = true;
      return;
    }

    final maxItems = CarDistractionLimits.clampListLimit(
      _currentDrivingState.maxListItems,
    );
    final sanitized = sanitizeCarSnapshot(rawSnapshot, maxListItems: maxItems);
    if (_lastLanguageCode != null &&
        _lastLanguageCode != sanitized.languageCode &&
        _explicitStringsLanguage != sanitized.languageCode) {
      _explicitStrings = null;
      _explicitStringsLanguage = null;
    }
    _lastLanguageCode = sanitized.languageCode;
    final strings = sanitizeCarStrings(
      _resolveStrings(sanitized.languageCode),
    );

    await _hostApi.updateSnapshot(toWireSnapshot(sanitized, strings));
    if (_disposed || generation != _syncGeneration) {
      return;
    }
    _hasPushedInitialSnapshot = true;
    _lastPushedSignedIn = sanitized.signedIn;
    _lastPushedLocked = sanitized.locked;
    _pendingDeferredSync = false;

    if (sanitized.signedIn && !sanitized.locked) {
      final toDonate = sanitizeDonatedContacts(rawSnapshot.favourites);
      await _hostApi.donateContacts(
        toDonate.map(toWireFavourite).toList(growable: false),
      );
    } else {
      await _hostApi.donateContacts(const <WireFavourite>[]);
    }
  }

  @override
  Future<void> updateStrings(CarStrings strings) async {
    _ensureNotDisposed();
    final sanitized = sanitizeCarStrings(strings);
    _explicitStrings = sanitized;
    _explicitStringsLanguage = _lastLanguageCode;
    await _hostApi.updateStrings(toWireStrings(sanitized));
  }

  @override
  Future<void> donateContacts(List<CarFavourite> contacts) async {
    _ensureNotDisposed();
    final sanitized = sanitizeDonatedContacts(contacts)
        .map(toWireFavourite)
        .toList(growable: false);
    await _hostApi.donateContacts(sanitized);
  }

  @override
  Future<CarCapabilities> getCapabilities() async {
    _ensureNotDisposed();
    final wire = await _hostApi.getCapabilities();
    return fromWireCapabilities(wire);
  }

  @visibleForTesting
  void handleWireCallRequest(WireCallRequest request) {
    _emitCallRequest(fromWireCallRequest(request));
  }

  @visibleForTesting
  void handleWireVoicemailRequest(WireVoicemailRequest request) {
    _emitVoicemailRequest(fromWireVoicemailRequest(request));
  }

  @visibleForTesting
  void handleWireDrivingState(WireDrivingState state) {
    if (_disposed) {
      return;
    }
    final next = fromWireDrivingState(state);
    final previous = _currentDrivingState;
    _currentDrivingState = next;
    _drivingController.add(next);

    final becameParkedOrDisconnected =
        (!next.driving || !next.connected) &&
        (previous.driving && previous.connected);
    final limitChanged = next.maxListItems != previous.maxListItems;

    if ((_pendingDeferredSync && becameParkedOrDisconnected) ||
        (limitChanged && !next.driving)) {
      unawaited(syncNow(allowWhileDriving: true));
    }
  }

  CarStrings _resolveStrings(String languageCode) {
    final resolver = _stringsResolver;
    if (resolver != null) {
      return resolver(languageCode);
    }
    final explicit = _explicitStrings;
    if (explicit != null) {
      return explicit;
    }
    return CarStringsTable.resolve(languageCode);
  }

  void _emitCallRequest(CarCallRequest request) {
    if (_disposed || !request.hasTarget) {
      return;
    }
    _callController.add(request);
  }

  void _emitVoicemailRequest(CarVoicemailRequest request) {
    if (_disposed || request.voicemailId.trim().isEmpty) {
      return;
    }
    _voicemailController.add(request);
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('CarBridge has been disposed.');
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _sourceSubscription?.cancel();
    _sourceSubscription = null;
    if (_flutterApiRegistered) {
      CarFlutterApi.setUp(null, binaryMessenger: _binaryMessenger);
      _flutterApiRegistered = false;
    }
    await _callController.close();
    await _voicemailController.close();
    await _drivingController.close();
  }
}

class _FlutterApiReceiver implements CarFlutterApi {
  _FlutterApiReceiver(this._bridge);

  final PlatformCarBridge _bridge;

  @override
  void onCallRequested(WireCallRequest request) {
    _bridge.handleWireCallRequest(request);
  }

  @override
  void onVoicemailRequested(WireVoicemailRequest request) {
    _bridge.handleWireVoicemailRequest(request);
  }

  @override
  void onDrivingStateChanged(WireDrivingState state) {
    _bridge.handleWireDrivingState(state);
  }
}
