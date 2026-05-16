import 'package:hive/hive.dart';
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/models/other_models/friends_model.dart';
import 'package:noca/core/models/other_models/friends_request_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/hive_servies.dart';
import 'package:noca/locator.dart';

class FriendsResult {
  final List<FriendsModel> friendsList;
  final List<FriendsModel> bestFriendList;
  final List<FriendRequest> friendRequestList;
  final DataSource source;
  final bool isConnected;
  final String? errorMessage;
  final bool success;

  FriendsResult({
    required this.friendsList,
    required this.bestFriendList,
    required this.friendRequestList,
    required this.source,
    required this.isConnected,
    this.errorMessage,
    this.success = true,
  });

  factory FriendsResult.error(String message, {bool isConnected = false}) {
    return FriendsResult(
      friendsList: [],
      bestFriendList: [],
      friendRequestList: [],
      source: DataSource.none,
      isConnected: isConnected,
      errorMessage: message,
      success: false,
    );
  }

  factory FriendsResult.empty({bool isConnected = false}) {
    return FriendsResult(
      friendsList: [],
      bestFriendList: [],
      friendRequestList: [],
      source: DataSource.none,
      isConnected: isConnected,
      success: true,
    );
  }
}

enum DataSource {
  cache,
  api,
  none,
}

class FriendsRepository {
  final _log = CustomLogger(className: 'FriendsRepository');
  final DatabaseService _dbService = locator<DatabaseService>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();
  final HiveServices _hiveServices = HiveServices();
  Box? _friendsBox;

  Future<Box?> _getFriendsBox() async {
    try {
      if (_friendsBox == null || !_friendsBox!.isOpen) {
        _log.d('Opening friends box...');
        _friendsBox = await _hiveServices.openBox(HiveBoxes.friendsModelBox);
        _log.d('Friends box opened successfully');
      }
      return _friendsBox;
    } catch (e) {
      _log.e('Error opening friends box: $e');
      return null;
    }
  }

  /// Ensure the repository is initialized (box is open) for sync cache access
  Future<void> ensureInitialized() async {
    await _getFriendsBox();
  }

  Future<List<FriendsModel>> _getCachedFriendsList() async {
    try {
      final box = await _getFriendsBox();
      if (box == null) {
        _log.w('Friends box is null, cannot read cache');
        return [];
      }

      final cachedData = box.get(HiveBoxes.friendsList);

      if (cachedData == null) {
        _log.d('No cached friends list found');
        return [];
      }

      final friends = List<FriendsModel>.from(
        (cachedData as List).map((item) {
          if (item is FriendsModel) {
            return item;
          }
          if (item is Map) {
            return FriendsModel.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return FriendsModel.fromJson(item.toJson());
          } catch (e) {
            _log.e('Unable to convert cache item: $item');
            return null;
          }
        }).whereType<FriendsModel>(),
      );

      _log.d('Loaded ${friends.length} friends from cache');
      return friends;
    } catch (e) {
      _log.e('Error reading friends cache: $e');
      return [];
    }
  }

  Future<List<FriendsModel>> _getCachedBestFriendsList() async {
    try {
      final box = await _getFriendsBox();
      if (box == null) return [];

      final cachedData = box.get(HiveBoxes.bestFriendList);

      if (cachedData == null) return [];

      return List<FriendsModel>.from(
        (cachedData as List).map((item) {
          if (item is FriendsModel) {
            return item;
          }
          if (item is Map) {
            return FriendsModel.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return FriendsModel.fromJson(item.toJson());
          } catch (e) {
            return null;
          }
        }).whereType<FriendsModel>(),
      );
    } catch (e) {
      _log.e('Error reading best friends cache: $e');
      return [];
    }
  }

  Future<List<FriendRequest>> _getCachedFriendRequestList() async {
    try {
      final box = await _getFriendsBox();
      if (box == null) return [];

      final cachedData = box.get(HiveBoxes.friendRequestList);

      if (cachedData == null) return [];

      return List<FriendRequest>.from(
        (cachedData as List).map((item) {
          if (item is FriendRequest) {
            return item;
          }
          if (item is Map) {
            return FriendRequest.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return FriendRequest.fromJson(item.toJson());
          } catch (e) {
            return null;
          }
        }).whereType<FriendRequest>(),
      );
    } catch (e) {
      _log.e('Error reading friend requests cache: $e');
      return [];
    }
  }

  Future<void> _saveCachedFriendsList(List<FriendsModel> friends) async {
    try {
      final box = await _getFriendsBox();
      if (box == null) {
        _log.w('Friends box is null, cannot save to cache');
        return;
      }

      await box.put(HiveBoxes.friendsList, friends);
      _log.d('Saved ${friends.length} friends to cache');
    } catch (e) {
      _log.e('Error saving friends to cache: $e');
    }
  }

  Future<void> _saveCachedBestFriendsList(
      List<FriendsModel> bestFriends) async {
    try {
      final box = await _getFriendsBox();
      if (box == null) return;

      await box.put(HiveBoxes.bestFriendList, bestFriends);
      _log.d('Saved ${bestFriends.length} best friends to cache');
    } catch (e) {
      _log.e('Error saving best friends to cache: $e');
    }
  }

  Future<void> _saveCachedFriendRequestList(
      List<FriendRequest> requests) async {
    try {
      final box = await _getFriendsBox();
      if (box == null) return;

      await box.put(HiveBoxes.friendRequestList, requests);
      _log.d('Saved ${requests.length} friend requests to cache');
    } catch (e) {
      _log.e('Error saving friend requests to cache: $e');
    }
  }

  /// Filter best friends from friends list
  List<FriendsModel> _filterBestFriends(List<FriendsModel> friends) {
    return friends.where((friend) => friend.isBestFriend ?? false).toList();
  }

  /// Get friends data - tries cache first if offline, then API
  Future<FriendsResult> getFriends({bool forceRefresh = false}) async {
    _log.d('getFriends called - forceRefresh: $forceRefresh');

    final isConnected = await _connectivity.checkConnection();
    _log.d('Connection status: ${isConnected ? "ONLINE" : "OFFLINE"}');

    // Load cached data
    List<FriendsModel> cachedFriends = await _getCachedFriendsList();
    List<FriendsModel> cachedBestFriends = await _getCachedBestFriendsList();
    List<FriendRequest> cachedRequests = await _getCachedFriendRequestList();

    if (!isConnected) {
      _log.d('Offline - returning cached data');

      if (cachedFriends.isEmpty &&
          cachedBestFriends.isEmpty &&
          cachedRequests.isEmpty) {
        return FriendsResult.error(
          'No internet connection and no cached data available',
          isConnected: false,
        );
      }

      return FriendsResult(
        friendsList: cachedFriends,
        bestFriendList: cachedBestFriends,
        friendRequestList: cachedRequests,
        source: DataSource.cache,
        isConnected: false,
      );
    }

    try {
      _log.d('Online - fetching from API');

      final response = await _dbService.getFriends();

      if (response.success) {
        final friends =
            response.friendsAndRequests?.friendsList ?? <FriendsModel>[];
        final requests =
            response.friendsAndRequests?.friendRequest ?? <FriendRequest>[];
        final bestFriends = _filterBestFriends(friends);

        // Save to cache
        await _saveCachedFriendsList(friends);
        await _saveCachedBestFriendsList(bestFriends);
        await _saveCachedFriendRequestList(requests);

        return FriendsResult(
          friendsList: friends,
          bestFriendList: bestFriends,
          friendRequestList: requests,
          source: DataSource.api,
          isConnected: true,
        );
      } else {
        _log.w('API error - falling back to cache');

        if (cachedFriends.isNotEmpty) {
          return FriendsResult(
            friendsList: cachedFriends,
            bestFriendList: cachedBestFriends,
            friendRequestList: cachedRequests,
            source: DataSource.cache,
            isConnected: true,
            errorMessage: 'Failed to fetch new data, showing cached version',
          );
        }

        return FriendsResult.error(
          response.error ?? 'Failed to fetch friends',
          isConnected: true,
        );
      }
    } catch (e) {
      _log.e('Exception fetching friends: $e');

      if (cachedFriends.isNotEmpty) {
        return FriendsResult(
          friendsList: cachedFriends,
          bestFriendList: cachedBestFriends,
          friendRequestList: cachedRequests,
          source: DataSource.cache,
          isConnected: true,
          errorMessage: 'Error occurred, showing cached version',
        );
      }

      return FriendsResult.error(
        'Failed to fetch friends: $e',
        isConnected: true,
      );
    }
  }

  /// Returns null if box not open yet - for synchronous loading
  FriendsResult? getCachedFriendsSync() {
    try {
      // Only works if box is already open
      if (_friendsBox == null || !_friendsBox!.isOpen) {
        _log.d('Box not open yet, cannot get sync');
        return null;
      }

      final friendsData = _friendsBox!.get(HiveBoxes.friendsList);
      final bestFriendsData = _friendsBox!.get(HiveBoxes.bestFriendList);
      final requestsData = _friendsBox!.get(HiveBoxes.friendRequestList);

      if (friendsData == null || (friendsData as List).isEmpty) {
        _log.d('No sync cache data');
        return null;
      }

      // Parse friends list
      final friends = List<FriendsModel>.from(
        (friendsData).map((item) {
          if (item is FriendsModel) return item;
          if (item is Map) {
            return FriendsModel.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return FriendsModel.fromJson(item.toJson());
          } catch (e) {
            return null;
          }
        }).whereType<FriendsModel>(),
      );

      // Parse best friends list
      List<FriendsModel> bestFriends = [];
      if (bestFriendsData != null) {
        bestFriends = List<FriendsModel>.from(
          (bestFriendsData as List).map((item) {
            if (item is FriendsModel) return item;
            if (item is Map) {
              return FriendsModel.fromJson(Map<String, dynamic>.from(item));
            }
            try {
              return FriendsModel.fromJson(item.toJson());
            } catch (e) {
              return null;
            }
          }).whereType<FriendsModel>(),
        );
      }

      // Parse friend requests list
      List<FriendRequest> requests = [];
      if (requestsData != null) {
        requests = List<FriendRequest>.from(
          (requestsData as List).map((item) {
            if (item is FriendRequest) return item;
            if (item is Map) {
              return FriendRequest.fromJson(Map<String, dynamic>.from(item));
            }
            try {
              return FriendRequest.fromJson(item.toJson());
            } catch (e) {
              return null;
            }
          }).whereType<FriendRequest>(),
        );
      }

      _log.d('SYNC: Loaded ${friends.length} friends instantly!');

      return FriendsResult(
        friendsList: friends,
        bestFriendList: bestFriends,
        friendRequestList: requests,
        source: DataSource.cache,
        isConnected: true,
      );
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Get cached friends data (async)
  Future<FriendsResult> getCachedFriends() async {
    _log.d('getCachedFriends called');

    final friends = await _getCachedFriendsList();
    final bestFriends = await _getCachedBestFriendsList();
    final requests = await _getCachedFriendRequestList();
    final isConnected = await _connectivity.checkConnection();

    if (friends.isEmpty && bestFriends.isEmpty && requests.isEmpty) {
      return FriendsResult.empty(isConnected: isConnected);
    }

    return FriendsResult(
      friendsList: friends,
      bestFriendList: bestFriends,
      friendRequestList: requests,
      source: DataSource.cache,
      isConnected: isConnected,
    );
  }

  /// Update cached friends data
  Future<void> updateCachedFriends({
    List<FriendsModel>? friendsList,
    List<FriendsModel>? bestFriendList,
    List<FriendRequest>? friendRequestList,
  }) async {
    if (friendsList != null) {
      await _saveCachedFriendsList(friendsList);
    }
    if (bestFriendList != null) {
      await _saveCachedBestFriendsList(bestFriendList);
    }
    if (friendRequestList != null) {
      await _saveCachedFriendRequestList(friendRequestList);
    }
  }

  /// Clear all cached friends data
  Future<void> clearCache() async {
    try {
      final box = await _getFriendsBox();
      if (box == null) return;

      await box.delete(HiveBoxes.friendsList);
      await box.delete(HiveBoxes.bestFriendList);
      await box.delete(HiveBoxes.friendRequestList);
      _log.d('Friends cache cleared');
    } catch (e) {
      _log.e('Error clearing friends cache: $e');
    }
  }

  /// Check if cached friends data exists
  Future<bool> hasCachedData() async {
    try {
      final box = await _getFriendsBox();
      if (box == null) return false;

      final cachedData = box.get(HiveBoxes.friendsList);
      if (cachedData == null) return false;

      if (cachedData is List && cachedData.isNotEmpty) {
        return true;
      }
      return false;
    } catch (e) {
      _log.e('Error checking cache: $e');
      return false;
    }
  }

  /// Close friends box
  Future<void> close() async {
    if (_friendsBox != null && _friendsBox!.isOpen) {
      await _friendsBox!.close();
      _log.d('Friends box closed');
    }
  }
}
