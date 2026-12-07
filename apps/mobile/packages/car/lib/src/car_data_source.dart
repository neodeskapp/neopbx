import 'dart:async';

import 'models.dart';

/// Plain data interface implemented by the phone app to feed CarPlay and
/// Android Auto lists.
abstract interface class CarDataSource {
  /// Loads the current favourites, recent calls, voicemail list, sign-in state
  /// and language code.
  Future<CarSnapshot> loadSnapshot();

  /// Fires whenever any of the lists, sign-in state or language changed.
  Stream<void> get onChanged;
}

/// In-memory [CarDataSource] useful for tests and the example app.
class MemoryCarDataSource implements CarDataSource {
  MemoryCarDataSource([CarSnapshot initial = const CarSnapshot()])
    : _snapshot = initial;

  CarSnapshot _snapshot;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  bool _disposed = false;

  CarSnapshot get current => _snapshot;

  @override
  Future<CarSnapshot> loadSnapshot() async => _snapshot;

  @override
  Stream<void> get onChanged => _changes.stream;

  void update(CarSnapshot next) {
    if (_disposed) {
      return;
    }
    _snapshot = next;
    _changes.add(null);
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _changes.close();
  }
}
