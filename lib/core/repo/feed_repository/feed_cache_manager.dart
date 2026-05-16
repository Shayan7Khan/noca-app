import 'package:hive/hive.dart';
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/post_type_response.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/hive_servies.dart';

class FeedCacheManager {
  final _log = CustomLogger(className: 'FeedCacheManager');
  final HiveServices _hiveServices = HiveServices();
  Box? _postsBox;

  /// Opens and returns the posts box
  Future<Box?> openBox() async {
    try {
      if (_postsBox == null || !_postsBox!.isOpen) {
        _log.d('Opening posts box...');
        _postsBox = await _hiveServices.openBox(HiveBoxes.postModelBox);
        _log.d('Posts box opened successfully');
      }
      return _postsBox;
    } catch (e) {
      _log.e('Error opening posts box: $e');
      return null;
    }
  }

  /// Ensure the box is initialized (call early in app lifecycle)
  Future<void> ensureInitialized() async {
    await openBox();
  }

  /// Gets cached posts from Hive
  Future<List<PostModel>> getPosts() async {
    try {
      final box = await openBox();
      if (box == null) {
        _log.w('Posts box is null, cannot read cache');
        return [];
      }

      final cachedData = box.get(HiveBoxes.allPosts);

      if (cachedData == null) {
        _log.d('No cached posts found');
        return [];
      }

      final posts = _parsePosts(cachedData);
      _log.d('Loaded ${posts.length} posts from cache');
      return posts;
    } catch (e) {
      _log.e('Error reading posts cache: $e');
      return [];
    }
  }

  /// Gets cached posts synchronously (only if box is already open)
  List<PostModel>? getPostsSync() {
    try {
      if (_postsBox == null || !_postsBox!.isOpen) {
        _log.d('Box not open yet, cannot get sync');
        return null;
      }

      final cachedData = _postsBox!.get(HiveBoxes.allPosts);

      if (cachedData == null || (cachedData as List).isEmpty) {
        _log.d('No sync cache data');
        return null;
      }

      final posts = _parsePosts(cachedData);
      _log.d('SYNC: Loaded ${posts.length} posts instantly!');
      return posts;
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Saves posts to Hive cache
  Future<void> savePosts(List<PostModel> posts) async {
    try {
      final box = await openBox();
      if (box == null) {
        _log.w('Posts box is null, cannot save to cache');
        return;
      }

      await box.put(HiveBoxes.allPosts, posts);
      _log.d('Saved ${posts.length} posts to cache');
    } catch (e) {
      _log.e('Error saving posts to cache: $e');
    }
  }

  /// Gets cached post types from Hive
  Future<List<PostTypeModel>> getPostTypes() async {
    try {
      final box = await openBox();
      if (box == null) return [];

      final cachedData = box.get(HiveBoxes.postTypes);

      if (cachedData == null) return [];

      final postTypes = _parsePostTypes(cachedData);
      _log.d('Loaded ${postTypes.length} post types from cache');
      return postTypes;
    } catch (e) {
      _log.e('Error reading post types cache: $e');
      return [];
    }
  }

  /// Gets cached post types synchronously (only if box is already open)
  List<PostTypeModel>? getPostTypesSync() {
    try {
      if (_postsBox == null || !_postsBox!.isOpen) {
        return null;
      }

      final cachedData = _postsBox!.get(HiveBoxes.postTypes);

      if (cachedData == null) return null;

      return _parsePostTypes(cachedData);
    } catch (e) {
      _log.e('Error in sync post types read: $e');
      return null;
    }
  }

  /// Saves post types to Hive cache
  Future<void> savePostTypes(List<PostTypeModel> postTypes) async {
    try {
      final box = await openBox();
      if (box == null) return;

      await box.put(HiveBoxes.postTypes, postTypes);
      _log.d('Saved ${postTypes.length} post types to cache');
    } catch (e) {
      _log.e('Error saving post types to cache: $e');
    }
  }

  /// Saves location search data to cache
  Future<void> saveLocationSearch(Map<String, dynamic>? location) async {
    try {
      final box = await openBox();
      if (box == null) return;

      await box.put(HiveBoxes.feedSearch, location);
      _log.d('Saved location search to cache');
    } catch (e) {
      _log.e('Error saving location search to cache: $e');
    }
  }

  /// Gets cached location search
  Future<Map<String, dynamic>?> getLocationSearch() async {
    try {
      final box = await openBox();
      if (box == null) return null;

      final cachedData = box.get(HiveBoxes.feedSearch);
      return cachedData as Map<String, dynamic>?;
    } catch (e) {
      _log.e('Error reading location search cache: $e');
      return null;
    }
  }

  /// Clears all cached feed data
  Future<void> clearCache() async {
    try {
      final box = await openBox();
      if (box == null) return;

      await box.delete(HiveBoxes.allPosts);
      await box.delete(HiveBoxes.postTypes);
      await box.delete(HiveBoxes.feedSearch);
      _log.d('Feed cache cleared');
    } catch (e) {
      _log.e('Error clearing feed cache: $e');
    }
  }

  /// Checks if cached posts exist
  Future<bool> hasCachedData() async {
    try {
      final box = await openBox();
      if (box == null) return false;

      final cachedData = box.get(HiveBoxes.allPosts);
      if (cachedData == null) return false;

      if (cachedData is List && cachedData.isNotEmpty) {
        return true;
      }
      return false;
    } catch (e) {
      _log.e('Error checking feed cache: $e');
      return false;
    }
  }

  /// Closes the posts box
  Future<void> close() async {
    if (_postsBox != null && _postsBox!.isOpen) {
      await _postsBox!.close();
      _log.d('Posts box closed');
    }
  }

  // ==================== Private Helper Methods ====================

  /// Helper method to parse posts from different storage formats
  List<PostModel> _parsePosts(dynamic cachedData) {
    try {
      return List<PostModel>.from(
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
            _log.e('Unable to convert cache item: $item');
            return null;
          }
        }).whereType<PostModel>(),
      );
    } catch (e) {
      _log.e('Error parsing posts: $e');
      return [];
    }
  }

  /// Helper method to parse post types from different storage formats
  List<PostTypeModel> _parsePostTypes(dynamic cachedData) {
    try {
      return List<PostTypeModel>.from(
        (cachedData as List).map((item) {
          if (item is PostTypeModel) {
            return item;
          }
          if (item is Map) {
            return PostTypeModel.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return PostTypeModel.fromJson(item.toJson());
          } catch (e) {
            return null;
          }
        }).whereType<PostTypeModel>(),
      );
    } catch (e) {
      _log.e('Error parsing post types: $e');
      return [];
    }
  }
}
