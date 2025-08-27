import 'package:connectivity_plus/connectivity_plus.dart';

/// Network connectivity checker interface
/// Provides methods to check internet connectivity status
abstract class NetworkInfo {
  /// Check if the device is connected to the internet
  Future<bool> get isConnected;
  
  /// Get the current connectivity status
  Future<ConnectivityResult> get connectivityStatus;
  
  /// Stream of connectivity changes
  Stream<ConnectivityResult> get onConnectivityChanged;
}

/// Implementation of NetworkInfo using connectivity_plus package
/// Provides real network connectivity checking
class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl({required this.connectivity});

  @override
  Future<bool> get isConnected async {
    final result = await connectivity.checkConnectivity();
    return _isConnectivityResultConnected(result);
  }

  @override
  Future<ConnectivityResult> get connectivityStatus async {
    return await connectivity.checkConnectivity();
  }

  @override
  Stream<ConnectivityResult> get onConnectivityChanged {
    return connectivity.onConnectivityChanged;
  }

  /// Helper method to determine if connectivity result indicates connection
  bool _isConnectivityResultConnected(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        return true;
      case ConnectivityResult.none:
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.vpn:
      case ConnectivityResult.other:
        return false;
    }
  }
}

/// Mock implementation for testing
/// Allows controlled testing of network scenarios
class MockNetworkInfo implements NetworkInfo {
  final bool _isConnected;
  final ConnectivityResult _connectivityResult;

  MockNetworkInfo({
    bool isConnected = true,
    ConnectivityResult connectivityResult = ConnectivityResult.wifi,
  })  : _isConnected = isConnected,
        _connectivityResult = connectivityResult;

  @override
  Future<bool> get isConnected async => _isConnected;

  @override
  Future<ConnectivityResult> get connectivityStatus async => _connectivityResult;

  @override
  Stream<ConnectivityResult> get onConnectivityChanged {
    return Stream.value(_connectivityResult);
  }
}