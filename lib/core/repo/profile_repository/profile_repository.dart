import 'package:noca/core/enums/data_source.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/profile_repository/profile_cache_manager.dart';
import 'package:noca/core/repo/repository_result.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

/// Type alias for cleaner code
typedef ProfileResult = RepositoryResult<User>;

class ProfileRepository {
  final _log = CustomLogger(className: 'ProfileRepository');
  final DatabaseService _dbService = locator<DatabaseService>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();
  final ProfileCacheManager _cacheManager = ProfileCacheManager();

  /// If forceRefresh is true, skip cache and fetch from API
  Future<ProfileResult> getProfile({bool forceRefresh = false}) async {
    _log.d('getProfile called - forceRefresh: $forceRefresh');

    final isConnected = await _connectivity.checkConnection();
    _log.d('Connection status: ${isConnected ? "ONLINE" : "OFFLINE"}');

    // Try to get cached profile if not forcing refresh
    User? cachedProfile;
    if (!forceRefresh) {
      cachedProfile = await _cacheManager.getProfile();
    }

    // Handle offline scenario
    if (!isConnected) {
      return _handleOfflineScenario(cachedProfile);
    }

    // Handle online scenario
    return await _handleOnlineScenario(cachedProfile);
  }

  /// Get cached profile synchronously (only if box is already open)
  ProfileResult? getCachedProfileSync() {
    try {
      final profile = _cacheManager.getProfileSync();

      if (profile == null) {
        return null;
      }

      return ProfileResult.fromCache(profile, isConnected: true);
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Get cached profile (async)
  Future<ProfileResult> getCachedProfile() async {
    _log.d('getCachedProfile called');

    final profile = await _cacheManager.getProfile();
    final isConnected = await _connectivity.checkConnection();

    if (profile == null) {
      return ProfileResult.empty(isConnected: isConnected);
    }

    return ProfileResult.fromCache(profile, isConnected: isConnected);
  }

  /// Update cached profile
  Future<void> updateCachedProfile(User profile) async {
    await _cacheManager.saveProfile(profile);
  }

  /// Clear cached profile
  Future<void> clearCache() async {
    await _cacheManager.clearCache();
  }

  /// Check if cached profile exists
  Future<bool> hasCachedData() async {
    return await _cacheManager.hasCachedData();
  }

  /// Close profile box
  Future<void> close() async {
    await _cacheManager.close();
  }

  /// Handles offline scenario - returns cached data or error
  ProfileResult _handleOfflineScenario(User? cachedProfile) {
    _log.d('Offline - returning cached data');

    if (cachedProfile == null) {
      return ProfileResult.error(
        'No internet connection and no cached profile available',
        isConnected: false,
      );
    }

    return ProfileResult.fromCache(cachedProfile, isConnected: false);
  }

  /// Handles online scenario - fetches from API with fallback to cache
  Future<ProfileResult> _handleOnlineScenario(User? cachedProfile) async {
    try {
      _log.d('Online - fetching from API');

      final response = await _dbService.getUserProfile();

      if (response.success && response.profile != null) {
        return await _handleSuccessfulApiResponse(response.profile!);
      } else {
        return _handleFailedApiResponse(cachedProfile, response.error);
      }
    } catch (e) {
      return _handleApiException(cachedProfile, e);
    }
  }

  /// Handles successful API response - saves to cache and returns
  Future<ProfileResult> _handleSuccessfulApiResponse(User profile) async {
    await _cacheManager.saveProfile(profile);
    return ProfileResult.fromApi(profile);
  }

  /// Handles failed API response - falls back to cache if available
  ProfileResult _handleFailedApiResponse(User? cachedProfile, String? error) {
    _log.w('API error - falling back to cache');

    if (cachedProfile != null) {
      return ProfileResult(
        data: cachedProfile,
        source: DataSource.cache,
        isConnected: true,
        errorMessage: 'Failed to fetch new data, showing cached version',
      );
    }

    return ProfileResult.error(
      error ?? 'Failed to fetch profile',
      isConnected: true,
    );
  }

  /// Handles API exception - falls back to cache if available
  ProfileResult _handleApiException(User? cachedProfile, dynamic error) {
    _log.e('Exception fetching profile: $error');

    if (cachedProfile != null) {
      return ProfileResult(
        data: cachedProfile,
        source: DataSource.cache,
        isConnected: true,
        errorMessage: 'Error occurred, showing cached version',
      );
    }

    return ProfileResult.error(
      'Failed to fetch profile: $error',
      isConnected: true,
    );
  }
}
