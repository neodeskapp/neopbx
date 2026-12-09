import 'dart:async';

import 'car_bridge.dart';

import 'commands.dart';
import 'distraction.dart';
import 'models.dart';
import 'screens.dart';
import 'state.dart';
import 'strings.dart';

/// A [CarBridge] in memory for the phone app's tests: it keeps what the app
/// hands over and lets a test tap rows as the car would.
class FakeCarBridge implements CarBridge {
  FakeCarBridge({this.maxListItems = CarLimits.defaultListItems});

  int maxListItems;
  final List<CarState> states = <CarState>[];
  final List<List<CarVoiceContact>> donations = <List<CarVoiceContact>>[];
  CarStringsResolver strings = CarStrings.builtIn;
  CarCapabilities capabilities = const CarCapabilities(
    platform: CarPlatform.androidAuto,
    carUiEnabled: true,
    voiceCallingSupported: true,
    maxListItems: 12,
    maxTabs: 4,
  );
  bool started = false;
  bool disposed = false;

  final _commands = StreamController<CarCommand>.broadcast();
  final _calls = StreamController<CarCallRequest>.broadcast();
  final _driving = StreamController<CarDrivingState>.broadcast();
  CarDrivingState _drivingState = CarDrivingState.disconnected;

  CarState? get latest => states.lastOrNull;

  /// The model the car would show for the last state.
  CarModel? get model {
    final s = latest;
    if (s == null) return null;
    return sanitizeCarModel(
      buildCarModel(s, strings(s.languageCode), maxListItems: maxListItems),
      maxListItems: maxListItems,
    );
  }

  @override
  Stream<CarCommand> get commands => _commands.stream;

  @override
  Stream<CarCallRequest> get callRequests => _calls.stream;

  @override
  Stream<CarDrivingState> get drivingState => _driving.stream;

  @override
  CarDrivingState get currentDrivingState => _drivingState;

  @override
  Future<void> start({CarStringsResolver? strings}) async {
    if (strings != null) this.strings = strings;
    started = true;
  }

  @override
  void update(CarState state) => states.add(state);

  @override
  Future<void> flush() async {}

  @override
  Future<void> donateContacts(List<CarVoiceContact> contacts) async => donations.add(List.of(contacts));

  @override
  Future<CarCapabilities> getCapabilities() async => capabilities;

  /// Taps the row [itemId] of [screenId] as the car would; false when the
  /// row is not there or does nothing.
  bool tap(String screenId, String itemId) {
    final screen = model?.screen(screenId);
    final action =
        screen?.item(itemId)?.actionId ??
        screen?.buttons.where((b) => b.actionId.startsWith(itemId)).firstOrNull?.actionId;
    if (action == null || (model?.blocked ?? true)) return false;
    final command = CarCommand.parse(action);
    if (command == null) return false;
    _commands.add(command);
    return true;
  }

  /// Sends a command as if a row with it was tapped.
  void send(CarCommand command) => _commands.add(command);

  void simulateCallRequest(CarCallRequest request) => _calls.add(request);

  void simulateDrivingState(CarDrivingState state) {
    _drivingState = state;
    _driving.add(state);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _commands.close();
    await _calls.close();
    await _driving.close();
  }
}
