import 'dart:async';

import 'car_bridge.dart';
import 'car_data_source.dart';
import 'car_strings.dart';
import 'distraction.dart';
import 'models.dart';

/// In-memory fake [CarBridge] for unit and widget tests in the phone app.
class FakeCarBridge implements CarBridge {
  FakeCarBridge({
    CarCapabilities? capabilities,
    CarDrivingState initialDrivingState = CarDrivingState.disconnected,
  }) : _capabilities =
           capabilities ??
           const CarCapabilities(
             platform: CarPlatform.androidAuto,
             carUiEnabled: true,
             keypadAllowed: false,
             voiceCallingSupported: true,
             maxListItems: CarDistractionLimits.defaultMaxListItems,
             maxTabs: CarDistractionLimits.tabCount,
           ),
       _drivingState = initialDrivingState;

  CarCapabilities _capabilities;
  CarDrivingState _drivingState;

  final List<CarSnapshot> _syncedSnapshots = <CarSnapshot>[];
  final List<CarStrings> _syncedStrings = <CarStrings>[];
  List<CarFavourite> _donatedContacts = const <CarFavourite>[];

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
  bool _hasPushedInitialSnapshot = false;
  bool _lastPushedSignedIn = true;
  bool _lastPushedLocked = false;
  bool _pendingDeferredSync = false;
  int _syncGeneration = 0;
  bool _disposed = false;

  /// Every sanitized snapshot pushed since creation, oldest first.
  List<CarSnapshot> get syncedSnapshots =>
      List<CarSnapshot>.unmodifiable(_syncedSnapshots);

  /// Most recently pushed sanitized snapshot, if any.
  CarSnapshot? get latestSnapshot =>
      _syncedSnapshots.isEmpty ? null : _syncedSnapshots.last;

  /// Every [CarStrings] value pushed via sync or [updateStrings].
  List<CarStrings> get syncedStrings =>
      List<CarStrings>.unmodifiable(_syncedStrings);

  /// Most recently pushed localized strings, if any.
  CarStrings? get latestStrings =>
      _syncedStrings.isEmpty ? null : _syncedStrings.last;

  /// Contacts most recently donated via [donateContacts].
  List<CarFavourite> get donatedContacts =>
      List<CarFavourite>.unmodifiable(_donatedContacts);

  /// True when a data update arrived while driving and awaits parking.
  bool get hasPendingDeferredSync => _pendingDeferredSync;

  @override
  Stream<CarCallRequest> get callRequests => _callController.stream;

  @override
  Stream<CarVoicemailRequest> get voicemailRequests =>
      _voicemailController.stream;

  @override
  Stream<CarDrivingState> get drivingState => _drivingController.stream;

  @override
  CarDrivingState get currentDrivingState => _drivingState;

  void setCapabilities(CarCapabilities capabilities) {
    _capabilities = capabilities;
  }

  /// Simulates a driver starting a call from CarPlay, Android Auto or voice.
  void simulateCallRequest(CarCallRequest request) {
    if (_disposed || !request.hasTarget) {
      return;
    }
    _callController.add(request);
  }

  /// Simulates a driver opening a voicemail message in the car.
  void simulateVoicemailRequest(CarVoicemailRequest request) {
    if (_disposed || request.voicemailId.trim().isEmpty) {
      return;
    }
    _voicemailController.add(request);
  }

  /// Simulates the car connecting, moving, parking or changing item limits.
  void simulateDrivingState(CarDrivingState next) {
    if (_disposed) {
      return;
    }
    final previous = _drivingState;
    _drivingState = next;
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

    await syncNow(allowWhileDriving: true);
    _sourceSubscription = source.onChanged.listen((_) {
      unawaited(syncNow());
    });
  }

  @override
  Future<void> syncNow({bool allowWhileDriving = false}) async {
    _ensureNotDisposed();
    final source = _source;
    if (source == null) {
      return;
    }

    final generation = ++_syncGeneration;
    final raw = await source.loadSnapshot();
    if (_disposed || generation != _syncGeneration) {
      return;
    }

    final securityStateChanged =
        raw.signedIn != _lastPushedSignedIn || raw.locked != _lastPushedLocked;

    if (_hasPushedInitialSnapshot &&
        _drivingState.connected &&
        _drivingState.driving &&
        !allowWhileDriving &&
        !securityStateChanged &&
        raw.signedIn &&
        !raw.locked) {
      _pendingDeferredSync = true;
      return;
    }

    final limit = CarDistractionLimits.clampListLimit(
      _drivingState.maxListItems,
    );
    final sanitized = sanitizeCarSnapshot(raw, maxListItems: limit);
    if (_lastLanguageCode != null &&
        _lastLanguageCode != sanitized.languageCode &&
        _explicitStringsLanguage != sanitized.languageCode) {
      _explicitStrings = null;
      _explicitStringsLanguage = null;
    }
    _lastLanguageCode = sanitized.languageCode;
    final strings = sanitizeCarStrings(
      _stringsResolver?.call(sanitized.languageCode) ??
          _explicitStrings ??
          CarStringsTable.resolve(sanitized.languageCode),
    );

    _syncedSnapshots.add(sanitized);
    _syncedStrings.add(strings);
    _hasPushedInitialSnapshot = true;
    _lastPushedSignedIn = sanitized.signedIn;
    _lastPushedLocked = sanitized.locked;
    _pendingDeferredSync = false;

    if (sanitized.signedIn && !sanitized.locked) {
      _donatedContacts = sanitizeDonatedContacts(raw.favourites);
    } else {
      _donatedContacts = const <CarFavourite>[];
    }
  }

  @override
  Future<void> updateStrings(CarStrings strings) async {
    _ensureNotDisposed();
    final sanitized = sanitizeCarStrings(strings);
    _explicitStrings = sanitized;
    _explicitStringsLanguage = _lastLanguageCode;
    _syncedStrings.add(sanitized);
  }

  @override
  Future<void> donateContacts(List<CarFavourite> contacts) async {
    _ensureNotDisposed();
    _donatedContacts = sanitizeDonatedContacts(contacts);
  }

  @override
  Future<CarCapabilities> getCapabilities() async {
    _ensureNotDisposed();
    return _capabilities;
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('FakeCarBridge has been disposed.');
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
    await _callController.close();
    await _voicemailController.close();
    await _drivingController.close();
  }
}
