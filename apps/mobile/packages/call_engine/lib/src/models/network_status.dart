import 'package:meta/meta.dart';

/// Active transport type reported by the app's connectivity monitor.
enum NetworkType {
  none,
  wifi,
  mobile,
  ethernet,
  other,
}

/// Snapshot of device network reachability fed into the call engine.
@immutable
class NetworkStatus {
  const NetworkStatus({
    required this.connected,
    required this.type,
  });

  const NetworkStatus.offline()
      : connected = false,
        type = NetworkType.none;

  const NetworkStatus.online(this.type) : connected = true;

  final bool connected;
  final NetworkType type;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is NetworkStatus &&
        other.connected == connected &&
        other.type == type;
  }

  @override
  int get hashCode => Object.hash(connected, type);

  @override
  String toString() => 'NetworkStatus(connected: $connected, type: $type)';
}
