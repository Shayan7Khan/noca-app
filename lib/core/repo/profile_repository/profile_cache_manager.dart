import 'package:hive/hive.dart';
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/hive_servies.dart';

class ProfileCacheManager {
  final _log = CustomLogger(className: 'ProfileCacheManager');
  final HiveServices _hiveServices = HiveServices();
  Box? _profileBox;

  /// Opens and returns the profile box
  Future<Box?> openBox() async {
    try {
      if (_profileBox == null || !_profileBox!.isOpen) {
        _log.d('Opening profile box...');
        _profileBox = await _hiveServices.openBox(HiveBoxes.profileModelBox);
        _log.d('Profile box opened successfully');
      }
      return _profileBox;
    } catch (e) {
      _log.e('Error opening profile box: $e');
      return null;
    }
  }

  /// Gets cached profile from Hive
  Future<User?> getProfile() async {
    try {
      final box = await openBox();
      if (box == null) {
        _log.w('Profile box is null, cannot read cache');
        return null;
      }
      final cachedData = box.get(HiveBoxes.user);
      if (cachedData == null) {
        _log.d('No cached profile found');
        return null;
      }

      return _parseProfile(cachedData);
    } catch (e) {
      _log.e('Error reading profile cache: $e');
      return null;
    }
  }

  /// Gets cached profile synchronously (only if box is already open)
  User? getProfileSync() {
    try {
      if (_profileBox == null || !_profileBox!.isOpen) {
        _log.d('Box not open yet, cannot get sync');
        return null;
      }

      final cachedData = _profileBox!.get(HiveBoxes.user);

      if (cachedData == null) {
        _log.d('No sync cache data');
        return null;
      }

      final user = _parseProfile(cachedData);
      if (user != null) {
        _log.d(
            'SYNC: Loaded profile instantly: ${user.firstName} ${user.lastName}');
      }
      return user;
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Saves profile to Hive cache
  Future<void> saveProfile(User profile) async {
    try {
      final box = await openBox();
      if (box == null) {
        _log.w('Profile box is null, cannot save to cache');
        return;
      }

      await box.put(HiveBoxes.user, profile);
      _log.d(
          'Saved profile to cache: ${profile.firstName} ${profile.lastName}');
    } catch (e) {
      _log.e('Error saving profile to cache: $e');
    }
  }

  /// Clears cached profile
  Future<void> clearCache() async {
    try {
      final box = await openBox();
      if (box == null) return;

      await box.delete(HiveBoxes.user);
      _log.d('Profile cache cleared');
    } catch (e) {
      _log.e('Error clearing profile cache: $e');
    }
  }

  /// Checks if cached profile exists
  Future<bool> hasCachedData() async {
    try {
      final box = await openBox();
      if (box == null) return false;

      final cachedData = box.get(HiveBoxes.user);
      return cachedData != null;
    } catch (e) {
      _log.e('Error checking profile cache: $e');
      return false;
    }
  }

  /// Closes the profile box
  Future<void> close() async {
    if (_profileBox != null && _profileBox!.isOpen) {
      await _profileBox!.close();
      _log.d('Profile box closed');
    }
  }

  /// Helper method to parse profile from different storage formats
  User? _parseProfile(dynamic cachedData) {
    try {
      if (cachedData is User) {
        return cachedData;
      } else if (cachedData is Map) {
        return User.fromJson(Map<String, dynamic>.from(cachedData));
      } else {
        return User.fromJson(cachedData.toJson());
      }
    } catch (e) {
      _log.e('Unable to parse cached profile: $e');
      return null;
    }
  }
}
