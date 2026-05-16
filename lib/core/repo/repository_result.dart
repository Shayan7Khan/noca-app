/// A unified result model for repository responses.
/// It wraps:
/// - the data (if available)
/// - the source of the data (API, cache, or none)
/// - network connectivity status
/// - success or error state
///
/// This ensures consistent handling of repository results throughout the app.

import 'package:noca/core/enums/data_source.dart';

class RepositoryResult<T> {
  final T? data;
  final DataSource source;
  final bool isConnected;
  final String? errorMessage;
  final bool success;

  RepositoryResult({
    this.data,
    required this.source,
    required this.isConnected,
    this.errorMessage,
    this.success = true,
  });

  factory RepositoryResult.error(String message, {bool isConnected = false}) {
    return RepositoryResult<T>(
      data: null,
      source: DataSource.none,
      isConnected: isConnected,
      errorMessage: message,
      success: false,
    );
  }

  factory RepositoryResult.empty({bool isConnected = false}) {
    return RepositoryResult<T>(
      data: null,
      source: DataSource.none,
      isConnected: isConnected,
      success: true,
    );
  }

  factory RepositoryResult.fromCache(T data, {bool isConnected = false}) {
    return RepositoryResult<T>(
      data: data,
      source: DataSource.cache,
      isConnected: isConnected,
      success: true,
    );
  }

  factory RepositoryResult.fromApi(T data, {bool isConnected = true}) {
    return RepositoryResult<T>(
      data: data,
      source: DataSource.api,
      isConnected: isConnected,
      success: true,
    );
  }
}
