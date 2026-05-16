import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive/hive.dart';
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/hive_servies.dart';
import 'package:noca/locator.dart';

class MapResult {
  final List<NearbyFriend> friends;
  final List<PostModel> events;
  final Position? userLocation;
  final bool isFirstTime;
  final DataSource source;
  final bool isConnected;
  final String? errorMessage;
  final bool success;

  MapResult({
    required this.friends,
    required this.events,
    this.userLocation,
    this.isFirstTime = false,
    required this.source,
    required this.isConnected,
    this.errorMessage,
    this.success = true,
  });

  factory MapResult.error(String message, {bool isConnected = false}) {
    return MapResult(
      friends: [],
      events: [],
      userLocation: null,
      isFirstTime: false,
      source: DataSource.none,
      isConnected: isConnected,
      errorMessage: message,
      success: false,
    );
  }

  factory MapResult.empty(
      {bool isConnected = false, bool isFirstTime = false}) {
    return MapResult(
      friends: [],
      events: [],
      userLocation: null,
      isFirstTime: isFirstTime,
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

class MapRepository {
  final _log = CustomLogger(className: 'MapRepository');
  final DatabaseService _dbService = locator<DatabaseService>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();
  final HiveServices _hiveServices = HiveServices();
  Box? _mapBox;

  Future<Box?> _getMapBox() async {
    try {
      if (_mapBox == null || !_mapBox!.isOpen) {
        _log.d('Opening map data box...');
        _mapBox = await _hiveServices.openBox(HiveBoxes.mapDataBox);
        _log.d('Map data box opened successfully');
      }
      return _mapBox;
    } catch (e) {
      _log.e('Error opening map data box: $e');
      return null;
    }
  }

  /// Ensure the repository is initialized (box is open) for sync cache access
  /// Call this early (e.g., in splash) to enable instant map loading
  Future<void> ensureInitialized() async {
    await _getMapBox();
  }

  /// Check if this is the first time user is opening maps
  Future<bool> isFirstTimeLaunch() async {
    try {
      final box = await _getMapBox();
      if (box == null) return true;

      final hasLaunched = box.get(HiveBoxes.mapFirstTimeLaunch);
      return hasLaunched != true;
    } catch (e) {
      _log.e('Error checking first time launch: $e');
      return true;
    }
  }

  /// Mark that the user has launched maps at least once
  Future<void> markLaunched() async {
    try {
      final box = await _getMapBox();
      if (box == null) return;

      await box.put(HiveBoxes.mapFirstTimeLaunch, true);
      _log.d('Marked map as launched');
    } catch (e) {
      _log.e('Error marking map as launched: $e');
    }
  }

  /// Get cached location data
  Future<Map<String, dynamic>?> _getCachedLocation() async {
    try {
      final box = await _getMapBox();
      if (box == null) {
        _log.w('Map box is null, cannot read location cache');
        return null;
      }

      final cachedData = box.get(HiveBoxes.mapLocation);

      if (cachedData == null) {
        _log.d('No cached location found');
        return null;
      }

      _log.d('Loaded location from cache: $cachedData');
      return Map<String, dynamic>.from(cachedData);
    } catch (e) {
      _log.e('Error reading location cache: $e');
      return null;
    }
  }

  /// Save location data to cache
  Future<void> _saveLocation(Map<String, dynamic> location) async {
    try {
      final box = await _getMapBox();
      if (box == null) {
        _log.w('Map box is null, cannot save location');
        return;
      }

      await box.put(HiveBoxes.mapLocation, location);
      _log.d('Saved location to cache: $location');
    } catch (e) {
      _log.e('Error saving location to cache: $e');
    }
  }

  /// Get cached nearby friends
  Future<List<NearbyFriend>> _getCachedFriends() async {
    try {
      final box = await _getMapBox();
      if (box == null) {
        _log.w('Map box is null, cannot read friends cache');
        return [];
      }

      final cachedData = box.get(HiveBoxes.nearbyFriends);

      if (cachedData == null) {
        _log.d('No cached friends found');
        return [];
      }

      final friends = List<NearbyFriend>.from(
        (cachedData as List).map((item) {
          if (item is NearbyFriend) {
            return item;
          }
          if (item is Map) {
            return NearbyFriend.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return NearbyFriend.fromJson(item.toJson());
          } catch (e) {
            _log.e('Unable to convert friend cache item: $item');
            return null;
          }
        }).whereType<NearbyFriend>(),
      );

      _log.d('Loaded ${friends.length} friends from cache');
      return friends;
    } catch (e) {
      _log.e('Error reading friends cache: $e');
      return [];
    }
  }

  /// Save nearby friends to cache
  Future<void> _saveFriends(List<NearbyFriend> friends) async {
    try {
      final box = await _getMapBox();
      if (box == null) {
        _log.w('Map box is null, cannot save friends');
        return;
      }

      final friendsJson = friends.map((f) => f.toJson()).toList();
      await box.put(HiveBoxes.nearbyFriends, friendsJson);
      _log.d('Saved ${friends.length} friends to cache (as Maps)');
    } catch (e) {
      _log.e('Error saving friends to cache: $e');
    }
  }

  /// Get cached events
  Future<List<PostModel>> _getCachedEvents() async {
    try {
      final box = await _getMapBox();
      if (box == null) {
        _log.w('Map box is null, cannot read events cache');
        return [];
      }

      final cachedData = box.get(HiveBoxes.nearbyEvents);

      if (cachedData == null) {
        _log.d('No cached events found');
        return [];
      }

      final events = List<PostModel>.from(
        (cachedData as List).map((item) {
          if (item is PostModel) {
            return item;
          }
          if (item is Map) {
            return PostModel.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return PostModel.fromJson(item.toJson());
          } catch (e) {
            _log.e('Unable to convert event cache item: $item');
            return null;
          }
        }).whereType<PostModel>(),
      );

      _log.d('Loaded ${events.length} events from cache');
      return events;
    } catch (e) {
      _log.e('Error reading events cache: $e');
      return [];
    }
  }

  /// Save events to cache
  Future<void> _saveEvents(List<PostModel> events) async {
    try {
      final box = await _getMapBox();
      if (box == null) {
        _log.w('Map box is null, cannot save events');
        return;
      }

      final eventsJson = events.map((e) => e.toJson()).toList();
      await box.put(HiveBoxes.nearbyEvents, eventsJson);
      _log.d('Saved ${events.length} events to cache (as Maps)');
    } catch (e) {
      _log.e('Error saving events to cache: $e');
    }
  }

  /// Get map data - tries cache first if offline, then API
  Future<MapResult> getMapData({
    required LatLng location,
    String? radius,
    bool forceRefresh = false,
  }) async {
    _log.d(
        'getMapData called - location: $location, forceRefresh: $forceRefresh');

    final isConnected = await _connectivity.checkConnection();
    final isFirstTime = await isFirstTimeLaunch();
    _log.d('Connection status: ${isConnected ? "ONLINE" : "OFFLINE"}');
    _log.d('First time launch: $isFirstTime');

    // Load cached data
    List<NearbyFriend> cachedFriends = await _getCachedFriends();
    List<PostModel> cachedEvents = await _getCachedEvents();
    Map<String, dynamic>? cachedLocation = await _getCachedLocation();

    if (!isConnected) {
      _log.d('Offline - returning cached data');

      if (cachedFriends.isEmpty && cachedEvents.isEmpty) {
        return MapResult.error(
          'No internet connection and no cached data available',
          isConnected: false,
        );
      }

      Position? position;
      if (cachedLocation != null) {
        position = Position(
          latitude: cachedLocation['latitude'],
          longitude: cachedLocation['longitude'],
          timestamp: DateTime.now(),
          accuracy: 1,
          altitude: 1,
          altitudeAccuracy: 1,
          heading: 1,
          headingAccuracy: 1,
          speed: 1,
          speedAccuracy: 1,
        );
      }

      return MapResult(
        friends: cachedFriends,
        events: cachedEvents,
        userLocation: position,
        isFirstTime: isFirstTime,
        source: DataSource.cache,
        isConnected: false,
      );
    }

    try {
      _log.d('Online - fetching from API');

      final response = await _dbService.getNearbyFriends(
        location,
        radius ?? '',
        '', // filter params - empty for now
        null, // location search - null for now
      );

      if (response.success) {
        final friends = response.nearbyUsersList;
        final events = response.nearbyEventsList;

        // Save to cache
        await _saveFriends(friends);
        await _saveEvents(events);
        await _saveLocation({
          'latitude': location.latitude,
          'longitude': location.longitude,
          'zoom': 13.0, // Default zoom
        });

        // Mark as launched if first time
        if (isFirstTime) {
          await markLaunched();
        }

        return MapResult(
          friends: friends,
          events: events,
          userLocation: Position(
            latitude: location.latitude,
            longitude: location.longitude,
            timestamp: DateTime.now(),
            accuracy: 1,
            altitude: 1,
            altitudeAccuracy: 1,
            heading: 1,
            headingAccuracy: 1,
            speed: 1,
            speedAccuracy: 1,
          ),
          isFirstTime: isFirstTime,
          source: DataSource.api,
          isConnected: true,
        );
      } else {
        _log.w('API error - falling back to cache');

        if (cachedFriends.isNotEmpty || cachedEvents.isNotEmpty) {
          Position? position;
          if (cachedLocation != null) {
            position = Position(
              latitude: cachedLocation['latitude'],
              longitude: cachedLocation['longitude'],
              timestamp: DateTime.now(),
              accuracy: 1,
              altitude: 1,
              altitudeAccuracy: 1,
              heading: 1,
              headingAccuracy: 1,
              speed: 1,
              speedAccuracy: 1,
            );
          }

          return MapResult(
            friends: cachedFriends,
            events: cachedEvents,
            userLocation: position,
            isFirstTime: isFirstTime,
            source: DataSource.cache,
            isConnected: true,
            errorMessage: 'Failed to fetch new data, showing cached version',
          );
        }

        return MapResult.error(
          response.error ?? 'Failed to fetch map data',
          isConnected: true,
        );
      }
    } catch (e) {
      _log.e('Exception fetching map data: $e');

      if (cachedFriends.isNotEmpty || cachedEvents.isNotEmpty) {
        Position? position;
        if (cachedLocation != null) {
          position = Position(
            latitude: cachedLocation['latitude'],
            longitude: cachedLocation['longitude'],
            timestamp: DateTime.now(),
            accuracy: 1,
            altitude: 1,
            altitudeAccuracy: 1,
            heading: 1,
            headingAccuracy: 1,
            speed: 1,
            speedAccuracy: 1,
          );
        }

        return MapResult(
          friends: cachedFriends,
          events: cachedEvents,
          userLocation: position,
          isFirstTime: isFirstTime,
          source: DataSource.cache,
          isConnected: true,
          errorMessage: 'Error occurred, showing cached version',
        );
      }

      return MapResult.error(
        'Failed to fetch map data: $e',
        isConnected: true,
      );
    }
  }

  /// Deep cast dynamic maps and lists to string-keyed maps for compatibility with fromJson
  dynamic _deepCastMap(dynamic data) {
    if (data is Map) {
      return data
          .map((key, value) => MapEntry(key.toString(), _deepCastMap(value)));
    } else if (data is List) {
      return data.map((item) => _deepCastMap(item)).toList();
    }
    return data;
  }

  /// Returns null if box not open yet - for synchronous loading
  MapResult? getCachedMapDataSync() {
    try {
      // Only works if box is already open
      if (_mapBox == null || !_mapBox!.isOpen) {
        _log.d('Box not open yet, cannot get sync');
        return null;
      }

      final friendsData = _mapBox!.get(HiveBoxes.nearbyFriends);
      final eventsData = _mapBox!.get(HiveBoxes.nearbyEvents);
      final locationData = _mapBox!.get(HiveBoxes.mapLocation);
      final hasLaunched = _mapBox!.get(HiveBoxes.mapFirstTimeLaunch);

      if (friendsData == null && eventsData == null) {
        _log.d('No sync cache data');
        return null;
      }

      // Parse friends
      List<NearbyFriend> friends = [];
      if (friendsData != null) {
        for (var item in (friendsData as List)) {
          try {
            if (item is Map) {
              final castedItem = _deepCastMap(item) as Map<String, dynamic>;
              friends.add(NearbyFriend.fromJson(castedItem));
            } else if (item is NearbyFriend) {
              friends.add(item);
            }
          } catch (e) {
            _log.e('Failed to parse friend from cache: $e');
            // Continue to next item
          }
        }
      }

      // Parse events
      List<PostModel> events = [];
      if (eventsData != null) {
        for (var item in (eventsData as List)) {
          try {
            if (item is Map) {
              final castedItem = _deepCastMap(item) as Map<String, dynamic>;
              events.add(PostModel.fromJson(castedItem));
            } else if (item is PostModel) {
              events.add(item);
            }
          } catch (e) {
            _log.e('Failed to parse event from cache: $e');
            // Continue to next item
          }
        }
      }

      // Parse location
      Position? position;
      if (locationData != null) {
        final locMap = _deepCastMap(locationData) as Map<String, dynamic>;
        position = Position(
          latitude: locMap['latitude'],
          longitude: locMap['longitude'],
          timestamp: DateTime.now(),
          accuracy: 1,
          altitude: 1,
          altitudeAccuracy: 1,
          heading: 1,
          headingAccuracy: 1,
          speed: 1,
          speedAccuracy: 1,
        );
      }

      _log.d(
          'SYNC: Loaded ${friends.length} friends, ${events.length} events instantly!');

      return MapResult(
        friends: friends,
        events: events,
        userLocation: position,
        isFirstTime: hasLaunched != true,
        source: DataSource.cache,
        isConnected: true,
      );
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Get cached map data (async)
  Future<MapResult> getCachedMapData() async {
    _log.d('getCachedMapData called');

    final friends = await _getCachedFriends();
    final events = await _getCachedEvents();
    final locationData = await _getCachedLocation();
    final isConnected = await _connectivity.checkConnection();
    final isFirstTime = await isFirstTimeLaunch();

    Position? position;
    if (locationData != null) {
      position = Position(
        latitude: locationData['latitude'],
        longitude: locationData['longitude'],
        timestamp: DateTime.now(),
        accuracy: 1,
        altitude: 1,
        altitudeAccuracy: 1,
        heading: 1,
        headingAccuracy: 1,
        speed: 1,
        speedAccuracy: 1,
      );
    }

    if (friends.isEmpty && events.isEmpty) {
      return MapResult.empty(
        isConnected: isConnected,
        isFirstTime: isFirstTime,
      );
    }

    return MapResult(
      friends: friends,
      events: events,
      userLocation: position,
      isFirstTime: isFirstTime,
      source: DataSource.cache,
      isConnected: isConnected,
    );
  }

  /// Save location to cache (for user-initiated location changes)
  Future<void> saveLocation({
    required double latitude,
    required double longitude,
    double? zoom,
  }) async {
    await _saveLocation({
      'latitude': latitude,
      'longitude': longitude,
      'zoom': zoom ?? 13.0,
    });
  }

  /// Update cached map data
  Future<void> updateCachedMapData({
    List<NearbyFriend>? friends,
    List<PostModel>? events,
    Map<String, dynamic>? location,
  }) async {
    if (friends != null) {
      await _saveFriends(friends);
    }
    if (events != null) {
      await _saveEvents(events);
    }
    if (location != null) {
      await _saveLocation(location);
    }
  }

  /// Clear all cached map data
  Future<void> clearCache() async {
    try {
      final box = await _getMapBox();
      if (box == null) return;

      await box.delete(HiveBoxes.nearbyFriends);
      await box.delete(HiveBoxes.nearbyEvents);
      await box.delete(HiveBoxes.mapLocation);
      await box.delete(HiveBoxes.mapFirstTimeLaunch);
      _log.d('Map cache cleared');
    } catch (e) {
      _log.e('Error clearing map cache: $e');
    }
  }

  /// Check if cached map data exists
  Future<bool> hasCachedData() async {
    try {
      final box = await _getMapBox();
      if (box == null) return false;

      final friendsData = box.get(HiveBoxes.nearbyFriends);
      final eventsData = box.get(HiveBoxes.nearbyEvents);

      return (friendsData != null && (friendsData as List).isNotEmpty) ||
          (eventsData != null && (eventsData as List).isNotEmpty);
    } catch (e) {
      _log.e('Error checking cache: $e');
      return false;
    }
  }

  /// Close map box
  Future<void> close() async {
    if (_mapBox != null && _mapBox!.isOpen) {
      await _mapBox!.close();
      _log.d('Map box closed');
    }
  }
}
