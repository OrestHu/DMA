import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

enum ConnectionStatus {
  unknown,
  connected,
  disconnected,
}

class ConnectivityController extends ChangeNotifier {
  ConnectivityController({required Connectivity connectivity})
      : _connectivity = connectivity;

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  ConnectionStatus _status = ConnectionStatus.unknown;

  ConnectionStatus get status => _status;
  bool get isConnected => _status == ConnectionStatus.connected;
  bool get isDisconnected => _status == ConnectionStatus.disconnected;

  Future<void> initialize() async {
    final results = await _connectivity.checkConnectivity();
    _updateStatus(results);
    _subscription = _connectivity.onConnectivityChanged.listen(_updateStatus);
  }

  Future<bool> refreshStatus() async {
    final results = await _connectivity.checkConnectivity();
    _updateStatus(results);
    return isConnected;
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final status = _mapResults(results);
    if (status == _status) {
      return;
    }
    _status = status;
    notifyListeners();
  }

  ConnectionStatus _mapResults(List<ConnectivityResult> results) {
    if (results.isEmpty) {
      return ConnectionStatus.unknown;
    }

    final hasConnection = results.any(
      (result) => result != ConnectivityResult.none,
    );
    return hasConnection
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected;
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
