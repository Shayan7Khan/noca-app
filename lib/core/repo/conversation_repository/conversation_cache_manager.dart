import 'package:hive/hive.dart';
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/hive_servies.dart';

class ConversationCacheManager {
  final _log = CustomLogger(className: 'ConversationCacheManager');
  final HiveServices _hiveServices = HiveServices();
  Box? _conversationBox;

  /// Opens and returns the conversation box
  Future<Box?> openBox() async {
    try {
      if (_conversationBox == null || !_conversationBox!.isOpen) {
        _log.d('Opening conversation box...');
        _conversationBox =
            await _hiveServices.openBox(HiveBoxes.conversationModelBox);
        _log.d('Conversation box opened successfully');
      }
      return _conversationBox;
    } catch (e) {
      _log.e('Error opening conversation box: $e');
      return null;
    }
  }

  /// Ensure the box is initialized (call early in app lifecycle)
  Future<void> ensureInitialized() async {
    await openBox();
  }

  /// Gets cached conversations from Hive
  Future<List<ConversationModel>> getConversations() async {
    try {
      final box = await openBox();
      if (box == null) {
        _log.w('Conversation box is null, cannot read cache');
        return [];
      }

      final cachedData = box.get(HiveBoxes.allConversations);

      if (cachedData == null) {
        _log.d('No cached conversations found');
        return [];
      }

      final conversations = _parseConversations(cachedData);
      _log.d('Loaded ${conversations.length} conversations from cache');
      return conversations;
    } catch (e) {
      _log.e('Error reading conversations cache: $e');
      return [];
    }
  }

  /// Gets cached conversations synchronously (only if box is already open)
  List<ConversationModel>? getConversationsSync() {
    try {
      if (_conversationBox == null || !_conversationBox!.isOpen) {
        _log.d('Box not open yet, cannot get sync');
        return null;
      }

      final cachedData = _conversationBox!.get(HiveBoxes.allConversations);

      if (cachedData == null || (cachedData as List).isEmpty) {
        _log.d('No sync cache data');
        return null;
      }

      final conversations = _parseConversations(cachedData);
      _log.d('SYNC: Loaded ${conversations.length} conversations instantly!');
      return conversations;
    } catch (e) {
      _log.e('Error in sync cache read: $e');
      return null;
    }
  }

  /// Saves conversations to Hive cache
  Future<void> saveConversations(List<ConversationModel> conversations) async {
    try {
      final box = await openBox();
      if (box == null) {
        _log.w('Conversation box is null, cannot save to cache');
        return;
      }

      await box.put(HiveBoxes.allConversations, conversations);
      _log.d('Saved ${conversations.length} conversations to cache');
    } catch (e) {
      _log.e('Error saving conversations to cache: $e');
    }
  }

  /// Gets cached archived conversations from Hive
  Future<List<ConversationModel>> getArchivedConversations() async {
    try {
      final box = await openBox();
      if (box == null) return [];

      final cachedData = box.get(HiveBoxes.archivedConversations);

      if (cachedData == null) return [];

      final conversations = _parseConversations(cachedData);
      _log.d(
          'Loaded ${conversations.length} archived conversations from cache');
      return conversations;
    } catch (e) {
      _log.e('Error reading archived conversations cache: $e');
      return [];
    }
  }

  /// Saves archived conversations to Hive cache
  Future<void> saveArchivedConversations(
      List<ConversationModel> conversations) async {
    try {
      final box = await openBox();
      if (box == null) return;

      await box.put(HiveBoxes.archivedConversations, conversations);
      _log.d('Saved ${conversations.length} archived conversations to cache');
    } catch (e) {
      _log.e('Error saving archived conversations to cache: $e');
    }
  }

  /// Gets cached archived count
  Future<int> getArchivedCount() async {
    try {
      final box = await openBox();
      if (box == null) return 0;

      final count = box.get(HiveBoxes.archivedCount, defaultValue: 0);
      return count as int;
    } catch (e) {
      _log.e('Error reading archived count cache: $e');
      return 0;
    }
  }

  /// Saves archived count to cache
  Future<void> saveArchivedCount(int count) async {
    try {
      final box = await openBox();
      if (box == null) return;

      await box.put(HiveBoxes.archivedCount, count);
      _log.d('Saved archived count to cache: $count');
    } catch (e) {
      _log.e('Error saving archived count to cache: $e');
    }
  }

  /// Clears all cached conversation data
  Future<void> clearCache() async {
    try {
      final box = await openBox();
      if (box == null) return;

      await box.delete(HiveBoxes.allConversations);
      await box.delete(HiveBoxes.archivedConversations);
      await box.delete(HiveBoxes.archivedCount);
      _log.d('Conversation cache cleared');
    } catch (e) {
      _log.e('Error clearing conversation cache: $e');
    }
  }

  /// Checks if cached conversations exist
  Future<bool> hasCachedData() async {
    try {
      final box = await openBox();
      if (box == null) return false;

      final cachedData = box.get(HiveBoxes.allConversations);
      if (cachedData == null) return false;

      if (cachedData is List && cachedData.isNotEmpty) {
        return true;
      }
      return false;
    } catch (e) {
      _log.e('Error checking conversation cache: $e');
      return false;
    }
  }

  /// Closes the conversation box
  Future<void> close() async {
    if (_conversationBox != null && _conversationBox!.isOpen) {
      await _conversationBox!.close();
      _log.d('Conversation box closed');
    }
  }

  /// Helper method to parse conversations from different storage formats
  List<ConversationModel> _parseConversations(dynamic cachedData) {
    try {
      return List<ConversationModel>.from(
        (cachedData as List).map((item) {
          if (item is ConversationModel) {
            return item;
          }
          if (item is Map) {
            return ConversationModel.fromJson(Map<String, dynamic>.from(item));
          }
          try {
            return ConversationModel.fromJson(item.toJson());
          } catch (e) {
            _log.e('Unable to convert cache item: $item');
            return null;
          }
        }).whereType<ConversationModel>(),
      );
    } catch (e) {
      _log.e('Error parsing conversations: $e');
      return [];
    }
  }
}
