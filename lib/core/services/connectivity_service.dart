import 'dart:async';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();

  factory ConnectivityService() => _instance;

  ConnectivityService._internal() {
    _initialize();
  }

  /// Logger for debugging
  final _log = CustomLogger(className: 'ConnectivityService');

  /// The internet connection checker instance
  final InternetConnectionChecker _connectionChecker =
      InternetConnectionChecker.createInstance();

  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  StreamSubscription<InternetConnectionStatus>? _subscription;

  bool _isConnected = true;

  Stream<bool> get connectionStream => _connectionController.stream;
  bool get isConnected => _isConnected;

  void _initialize() {
    _log.d('ConnectivityService initializing...');

    _subscription = _connectionChecker.onStatusChange.listen(
      (InternetConnectionStatus status) {
        final isConnected = status == InternetConnectionStatus.connected;

        _isConnected = isConnected;
        _connectionController.add(isConnected);

        _log.d(
            'Connection status changed: ${isConnected ? "ONLINE" : "OFFLINE"}');
      },
    );

    checkConnection();
  }

  Future<bool> checkConnection() async {
    try {
      _isConnected = await _connectionChecker.hasConnection;
      _log.d('Connection check result: ${_isConnected ? "ONLINE" : "OFFLINE"}');
      return _isConnected;
    } catch (e) {
      _log.e('Error checking connection: $e');
      // If we can't check, assume we're offline to be safe
      _isConnected = false;
      return false;
    }
  }

  void dispose() {
    _log.d('ConnectivityService disposing...');
    _subscription?.cancel();
    _connectionController.close();
  }
}
