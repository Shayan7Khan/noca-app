import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/post_type_response.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/feed_repository/feed_cache_manager.dart';
import 'package:noca/core/repo/repository_result.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import '../../enums/data_source.dart';

/// Feed-specific data structure
class FeedData {
  final List<PostModel> posts;
  final List<PostTypeModel> postTypes;
  FeedData({
    required this.posts,
    this.postTypes = const [],
  });
  FeedData.empty()
      : posts = [],
        postTypes = [];
}

typedef FeedResult = RepositoryResult<FeedData>;

class FeedRepository {
  final _log = CustomLogger(className: 'FeedRepository');
  final DatabaseService _dbService = locator<DatabaseService>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();
  final FeedCacheManager _cacheManager = FeedCacheManager();

  /// Ensure the repository is initialized (call early in app lifecycle)
  Future<void> ensureInitialized() async {
    await _cacheManager.ensureInitialized();
  }

  /// Get feed with offline-first strategy
  Future<FeedResult> getFeed({
    required int page,
    String filter = '',
    String postType = '',
    String sort = '',
    String? radius,
    Map<String, dynamic>? location,
  }) async {
    _log.d('getFeed called - page: $page');

    final isConnected = await _connectivity.checkConnection();
    _log.d('Connection status: ${isConnected ? "ONLINE" : "OFFLINE"}');

    // Try to get cached posts for first page
    List<PostModel> cachedPosts = [];
    if (page == 0) {
      cachedPosts = await _cacheManager.getPosts();
    }

    // Handle offline scenario
    if (!isConnected) {
      return _handleOfflineScenario(cachedPosts);
    }

    // Handle online scenario
    return await _handleOnlineScenario(
      page: page,
      filter: filter,
      postType: postType,
      sort: sort,
      radius: radius,
      location: location,
      cachedPosts: cachedPosts,
    );
  }

  /// Get more posts (pagination)
  Future<FeedResult> getMorePosts({
    required int page,
    String filter = '',
    String postType = '',
    String sort = '',
    String? radius,
    Map<String, dynamic>? location,
  }) async {
    _log.d('getMorePosts called - page: $page');

    final isConnected = await _connectivity.checkConnection();

    if (!isConnected) {
      return FeedResult.error(
        'No internet connection',
        isConnected: false,
      );
    }

    return await _fetchPostsFromApi(
      page: page,
      filter: filter,
      postType: postType,
      sort: sort,
      radius: radius,
      location: location,
      shouldCache: false,
    );
  }

  /// Get post types
  Future<FeedResult> getPostTypes() async {
    _log.d('getPostTypes called');

    final isConnected = await _connectivity.checkConnection();
    final cachedPostTypes = await _cacheManager.getPostTypes();

    // Handle offline scenario
    if (!isConnected) {
      return _handleOfflinePostTypes(cachedPostTypes);
    }

    // Handle online scenario
    return await _handleOnlinePostTypes(cachedPostTypes);
  }

  /// Get cached feed synchronously (only if box is already open)
  FeedResult? getCachedFeedSync() {
    try {
      final posts = _cacheManager.getPostsSync();
      final postTypes = _cacheManager.getPostTypesSync();

      if (posts == null || posts.isEmpty) {
        return null;
      }

      return FeedResult.fromCache(
        FeedData(
          posts: posts,
          postTypes: postTypes ?? [],
        ),
        isConnected: true,
      );
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Get cached feed (async)
  Future<FeedResult> getCachedFeed() async {
    _log.d('getCachedFeed called');

    final posts = await _cacheManager.getPosts();
    final postTypes = await _cacheManager.getPostTypes();
    final isConnected = await _connectivity.checkConnection();

    if (posts.isEmpty) {
      return FeedResult.empty(isConnected: isConnected);
    }

    return FeedResult.fromCache(
      FeedData(posts: posts, postTypes: postTypes),
      isConnected: isConnected,
    );
  }

  /// Update cached posts
  Future<void> updateCachedPosts(List<PostModel> posts) async {
    await _cacheManager.savePosts(posts);
  }

  /// Clear cached feed data
  Future<void> clearCache() async {
    await _cacheManager.clearCache();
  }

  /// Check if cached feed data exists
  Future<bool> hasCachedData() async {
    return await _cacheManager.hasCachedData();
  }

  /// Close feed box
  Future<void> close() async {
    await _cacheManager.close();
  }

  // ==================== Private Helper Methods ====================

  /// Handles offline scenario - returns cached data or error
  Future<FeedResult> _handleOfflineScenario(List<PostModel> cachedPosts) async {
    _log.d('Offline - returning cached data');

    if (cachedPosts.isEmpty) {
      return FeedResult.error(
        'No internet connection and no cached data available',
        isConnected: false,
      );
    }

    final cachedPostTypes = await _cacheManager.getPostTypes();

    return FeedResult.fromCache(
      FeedData(posts: cachedPosts, postTypes: cachedPostTypes),
      isConnected: false,
    );
  }

  /// Handles online scenario - fetches from API with fallback to cache
  Future<FeedResult> _handleOnlineScenario({
    required int page,
    required String filter,
    required String postType,
    required String sort,
    required String? radius,
    required Map<String, dynamic>? location,
    required List<PostModel> cachedPosts,
  }) async {
    try {
      _log.d('Online - fetching from API');

      final response = await _dbService.getAllPosts(
        page,
        filter,
        postType,
        sort,
        radius,
        location,
      );

      if (response.success) {
        return await _handleSuccessfulApiResponse(
          posts: response.postList,
          page: page,
          location: location,
        );
      } else {
        return await _handleFailedApiResponse(
          cachedPosts: cachedPosts,
          error: response.error,
        );
      }
    } catch (e) {
      return await _handleApiException(cachedPosts, e);
    }
  }

  /// Handles successful API response - saves to cache and returns
  Future<FeedResult> _handleSuccessfulApiResponse({
    required List<PostModel> posts,
    required int page,
    required Map<String, dynamic>? location,
  }) async {
    // Only cache first page
    if (page == 0) {
      await _cacheManager.savePosts(posts);
      if (location != null) {
        await _cacheManager.saveLocationSearch(location);
      }
    }

    return FeedResult.fromApi(FeedData(posts: posts));
  }

  /// Handles failed API response - falls back to cache if available
  Future<FeedResult> _handleFailedApiResponse({
    required List<PostModel> cachedPosts,
    required String? error,
  }) async {
    _log.w('API error - falling back to cache');

    if (cachedPosts.isNotEmpty) {
      final cachedPostTypes = await _cacheManager.getPostTypes();

      return RepositoryResult(
        data: FeedData(posts: cachedPosts, postTypes: cachedPostTypes),
        source: DataSource.cache,
        isConnected: true,
        errorMessage: 'Failed to fetch new data, showing cached version',
      );
    }

    return FeedResult.error(
      error ?? 'Failed to fetch feed',
      isConnected: true,
    );
  }

  /// Handles API exception - falls back to cache if available
  Future<FeedResult> _handleApiException(
    List<PostModel> cachedPosts,
    dynamic error,
  ) async {
    _log.e('Exception fetching feed: $error');

    if (cachedPosts.isNotEmpty) {
      final cachedPostTypes = await _cacheManager.getPostTypes();

      return RepositoryResult(
        data: FeedData(posts: cachedPosts, postTypes: cachedPostTypes),
        source: DataSource.cache,
        isConnected: true,
        errorMessage: 'Error occurred, showing cached version',
      );
    }

    return FeedResult.error(
      'Failed to fetch feed: $error',
      isConnected: true,
    );
  }

  /// Fetch posts from API (reusable method)
  Future<FeedResult> _fetchPostsFromApi({
    required int page,
    required String filter,
    required String postType,
    required String sort,
    required String? radius,
    required Map<String, dynamic>? location,
    bool shouldCache = false,
  }) async {
    try {
      final response = await _dbService.getAllPosts(
        page,
        filter,
        postType,
        sort,
        radius,
        location,
      );

      if (response.success) {
        if (shouldCache && page == 0) {
          await _cacheManager.savePosts(response.postList);
          if (location != null) {
            await _cacheManager.saveLocationSearch(location);
          }
        }

        return FeedResult.fromApi(FeedData(posts: response.postList));
      } else {
        return FeedResult.error(
          response.error ?? 'Failed to fetch more posts',
          isConnected: true,
        );
      }
    } catch (e) {
      _log.e('Exception fetching posts: $e');
      return FeedResult.error(
        'Failed to fetch posts: $e',
        isConnected: true,
      );
    }
  }

  /// Handles offline post types scenario
  FeedResult _handleOfflinePostTypes(List<PostTypeModel> cachedPostTypes) {
    if (cachedPostTypes.isNotEmpty) {
      return FeedResult.fromCache(
        FeedData(posts: [], postTypes: cachedPostTypes),
        isConnected: false,
      );
    }
    return FeedResult.error('No internet connection', isConnected: false);
  }

  /// Handles online post types scenario
  Future<FeedResult> _handleOnlinePostTypes(
    List<PostTypeModel> cachedPostTypes,
  ) async {
    try {
      final response = await _dbService.getFeedPostType();
      final postTypes = response.postType ?? [];

      if (response.success && postTypes.isNotEmpty) {
        await _cacheManager.savePostTypes(postTypes);

        return FeedResult.fromApi(FeedData(posts: [], postTypes: postTypes));
      } else {
        // Fallback to cache
        if (cachedPostTypes.isNotEmpty) {
          return FeedResult.fromCache(
            FeedData(posts: [], postTypes: cachedPostTypes),
            isConnected: true,
          );
        }
        return FeedResult.error('Failed to fetch post types',
            isConnected: true);
      }
    } catch (e) {
      _log.e('Exception fetching post types: $e');

      // Fallback to cache
      if (cachedPostTypes.isNotEmpty) {
        return FeedResult.fromCache(
          FeedData(posts: [], postTypes: cachedPostTypes),
          isConnected: true,
        );
      }
      return FeedResult.error('Failed to fetch post types: $e',
          isConnected: true);
    }
  }
}
