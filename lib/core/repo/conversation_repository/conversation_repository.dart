import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/conversation_repository/conversation_cache_manager.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/core/enums/data_source.dart';
import 'package:noca/core/repo/repository_result.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/filter_chips.dart';

/// Conversation-specific data structure
class ConversationData {
  final List<ConversationModel> conversations;
  final List<ConversationModel> archivedConversations;
  final int archivedCount;

  ConversationData({
    required this.conversations,
    this.archivedConversations = const [],
    this.archivedCount = 0,
  });

  ConversationData.empty()
      : conversations = [],
        archivedConversations = [],
        archivedCount = 0;
}

/// Type alias for cleaner code
typedef ConversationResult = RepositoryResult<ConversationData>;

class ConversationRepository {
  final _log = CustomLogger(className: 'ConversationRepository');
  final DatabaseService _dbService = locator<DatabaseService>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();
  final ConversationCacheManager _cacheManager = ConversationCacheManager();

  /// Ensure the repository is initialized (call early in app lifecycle)
  Future<void> ensureInitialized() async {
    await _cacheManager.ensureInitialized();
  }

  /// Get conversations with offline-first strategy
  Future<ConversationResult> getConversations({
    required int page,
    required bool isArchived,
    required ConversationType filter,
    String searchText = '',
  }) async {
    _log.d('getConversations called - page: $page, archived: $isArchived');

    final isConnected = await _connectivity.checkConnection();
    _log.d('Connection status: ${isConnected ? "ONLINE" : "OFFLINE"}');

    // Try to get cached conversations for first page
    List<ConversationModel> cachedConversations = [];
    int cachedArchivedCount = 0;

    if (page == 1) {
      if (isArchived) {
        cachedConversations = await _cacheManager.getArchivedConversations();
        cachedArchivedCount = await _cacheManager.getArchivedCount();
      } else {
        cachedConversations = await _cacheManager.getConversations();
        cachedArchivedCount = await _cacheManager.getArchivedCount();
      }
    }

    // Handle offline scenario
    if (!isConnected) {
      return _handleOfflineScenario(
          cachedConversations, cachedArchivedCount, isArchived);
    }

    // Handle online scenario
    return await _handleOnlineScenario(
      page: page,
      isArchived: isArchived,
      filter: filter,
      searchText: searchText,
      cachedConversations: cachedConversations,
      cachedArchivedCount: cachedArchivedCount,
    );
  }

  /// Get more conversations (pagination)
  Future<ConversationResult> getMoreConversations({
    required int page,
    required bool isArchived,
    required ConversationType filter,
    String searchText = '',
  }) async {
    _log.d('getMoreConversations called - page: $page');

    final isConnected = await _connectivity.checkConnection();

    if (!isConnected) {
      return ConversationResult.error(
        'No internet connection',
        isConnected: false,
      );
    }

    return await _fetchConversationsFromApi(
      page: page,
      isArchived: isArchived,
      filter: filter,
      searchText: searchText,
      shouldCache: false,
    );
  }

  /// Get cached conversations synchronously (only if box is already open)
  ConversationResult? getCachedConversationsSync() {
    try {
      final conversations = _cacheManager.getConversationsSync();

      if (conversations == null || conversations.isEmpty) {
        return null;
      }

      return ConversationResult.fromCache(
        ConversationData(conversations: conversations),
        isConnected: true,
      );
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Get cached conversations (async)
  Future<ConversationResult> getCachedConversations(
      {bool isArchived = false}) async {
    _log.d('getCachedConversations called - archived: $isArchived');

    final conversations = isArchived
        ? await _cacheManager.getArchivedConversations()
        : await _cacheManager.getConversations();

    final archivedCount = await _cacheManager.getArchivedCount();
    final isConnected = await _connectivity.checkConnection();

    if (conversations.isEmpty) {
      return ConversationResult.empty(isConnected: isConnected);
    }

    return ConversationResult.fromCache(
      ConversationData(
        conversations: conversations,
        archivedCount: archivedCount,
      ),
      isConnected: isConnected,
    );
  }

  /// Update cached conversations
  Future<void> updateCachedConversations(
    List<ConversationModel> conversations, {
    bool isArchived = false,
  }) async {
    if (isArchived) {
      await _cacheManager.saveArchivedConversations(conversations);
    } else {
      await _cacheManager.saveConversations(conversations);
    }
  }

  /// Update archived count
  Future<void> updateArchivedCount(int count) async {
    await _cacheManager.saveArchivedCount(count);
  }

  /// Clear cached conversation data
  Future<void> clearCache() async {
    await _cacheManager.clearCache();
  }

  /// Check if cached conversation data exists
  Future<bool> hasCachedData() async {
    return await _cacheManager.hasCachedData();
  }

  /// Close conversation box
  Future<void> close() async {
    await _cacheManager.close();
  }

  /// Handles offline scenario - returns cached data or error
  Future<ConversationResult> _handleOfflineScenario(
    List<ConversationModel> cachedConversations,
    int cachedArchivedCount,
    bool isArchived,
  ) async {
    _log.d('Offline - returning cached data');

    if (cachedConversations.isEmpty) {
      return ConversationResult.error(
        'No internet connection and no cached conversations available',
        isConnected: false,
      );
    }

    return ConversationResult.fromCache(
      ConversationData(
        conversations: cachedConversations,
        archivedCount: cachedArchivedCount,
      ),
      isConnected: false,
    );
  }

  /// Handles online scenario - fetches from API with fallback to cache
  Future<ConversationResult> _handleOnlineScenario({
    required int page,
    required bool isArchived,
    required ConversationType filter,
    required String searchText,
    required List<ConversationModel> cachedConversations,
    required int cachedArchivedCount,
  }) async {
    try {
      _log.d('Online - fetching from API');

      final response = await _dbService.getConversations(
        isArchived,
        filter,
        page,
        searchText,
      );

      if (response.success) {
        return await _handleSuccessfulApiResponse(
          conversations: response.body?.archivedConversations ?? [],
          archivedCount: response.body?.totalArchivedConversations ?? 0,
          page: page,
          isArchived: isArchived,
        );
      } else {
        return await _handleFailedApiResponse(
          cachedConversations: cachedConversations,
          cachedArchivedCount: cachedArchivedCount,
          error: response.error,
        );
      }
    } catch (e) {
      return await _handleApiException(
        cachedConversations,
        cachedArchivedCount,
        e,
      );
    }
  }

  /// Handles successful API response - saves to cache and returns
  Future<ConversationResult> _handleSuccessfulApiResponse({
    required List<ConversationModel> conversations,
    required int archivedCount,
    required int page,
    required bool isArchived,
  }) async {
    // Only cache first page AND only if we have data
    if (page == 1 && conversations.isNotEmpty) {
      if (isArchived) {
        await _cacheManager.saveArchivedConversations(conversations);
      } else {
        await _cacheManager.saveConversations(conversations);
      }
      await _cacheManager.saveArchivedCount(archivedCount);
    }

    return ConversationResult.fromApi(
      ConversationData(
        conversations: conversations,
        archivedCount: archivedCount,
      ),
    );
  }

  /// Handles failed API response - falls back to cache if available
  Future<ConversationResult> _handleFailedApiResponse({
    required List<ConversationModel> cachedConversations,
    required int cachedArchivedCount,
    required String? error,
  }) async {
    _log.w('API error - falling back to cache');

    if (cachedConversations.isNotEmpty) {
      return RepositoryResult(
        data: ConversationData(
          conversations: cachedConversations,
          archivedCount: cachedArchivedCount,
        ),
        source: DataSource.cache,
        isConnected: true,
        errorMessage: 'Failed to fetch new data, showing cached version',
      );
    }

    return ConversationResult.error(
      error ?? 'Failed to fetch conversations',
      isConnected: true,
    );
  }

  /// Handles API exception - falls back to cache if available
  Future<ConversationResult> _handleApiException(
    List<ConversationModel> cachedConversations,
    int cachedArchivedCount,
    dynamic error,
  ) async {
    _log.e('Exception fetching conversations: $error');

    if (cachedConversations.isNotEmpty) {
      return RepositoryResult(
        data: ConversationData(
          conversations: cachedConversations,
          archivedCount: cachedArchivedCount,
        ),
        source: DataSource.cache,
        isConnected: true,
        errorMessage: 'Error occurred, showing cached version',
      );
    }

    return ConversationResult.error(
      'Failed to fetch conversations: $error',
      isConnected: true,
    );
  }

  /// Fetch conversations from API (reusable method)
  Future<ConversationResult> _fetchConversationsFromApi({
    required int page,
    required bool isArchived,
    required ConversationType filter,
    required String searchText,
    bool shouldCache = false,
  }) async {
    try {
      final response = await _dbService.getConversations(
        isArchived,
        filter,
        page,
        searchText,
      );

      if (response.success) {
        final conversations = response.body?.archivedConversations ?? [];
        final archivedCount = response.body?.totalArchivedConversations ?? 0;

        // Only cache if we have data
        if (shouldCache && page == 1 && conversations.isNotEmpty) {
          if (isArchived) {
            await _cacheManager.saveArchivedConversations(conversations);
          } else {
            await _cacheManager.saveConversations(conversations);
          }
          await _cacheManager.saveArchivedCount(archivedCount);
        }

        return ConversationResult.fromApi(
          ConversationData(
            conversations: conversations,
            archivedCount: archivedCount,
          ),
        );
      } else {
        return ConversationResult.error(
          response.error ?? 'Failed to fetch more conversations',
          isConnected: true,
        );
      }
    } catch (e) {
      _log.e('Exception fetching conversations: $e');
      return ConversationResult.error(
        'Failed to fetch conversations: $e',
        isConnected: true,
      );
    }
  }
}
