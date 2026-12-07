import '../models/network_status.dart';

/// Interface implemented by the app to feed network connectivity transitions
/// (Wi-Fi, mobile data, offline) into the call engine.
abstract interface class ConnectivityMonitor {
  NetworkStatus get current;

  Stream<NetworkStatus> get changes;
}

/// Static always-online [ConnectivityMonitor] used when none is supplied.
class StaticConnectivityMonitor implements ConnectivityMonitor {
  const StaticConnectivityMonitor({
    this.current = const NetworkStatus.online(NetworkType.wifi),
  });

  @override
  final NetworkStatus current;

  @override
  Stream<NetworkStatus> get changes => const Stream<NetworkStatus>.empty();
}
