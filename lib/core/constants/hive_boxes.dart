import 'package:hive/hive.dart';

class HiveBoxes {
  // boxes
  static const postModelBox = 'postModelBox';
  static const friendsModelBox = 'friendsModelBox';
  static const conversationModelBox = 'conversationModelBox';
  static const profileModelBox = 'profileModelBox';

  ///
  ///DATA variables
  ///
  static const allPosts = 'allPosts';
  static const postTypes = 'postTypes';
  static const feedSearch = 'feedSearch';
  static const notInterestedItems = 'notInterestedItems';
  static const reportedItems = 'reportedItems';
  //
  static const friendsList = 'friendsList';
  static const bestFriendList = 'bestFriendList';
  static const friendRequestList = 'friendRequestList';
  //
  static const allConversations = 'allConversations';
  static const archivedConversations = 'archivedConversations';
  static const archivedCount = 'archivedCount';
  //
  static const mapDataBox = 'mapDataBox';
  static const mapLocation = 'mapLocation';
  static const nearbyFriends = 'nearbyFriends';
  static const nearbyEvents = 'nearbyEvents';
  static const mapFirstTimeLaunch = 'mapFirstTimeLaunch';
  //
  static const user = 'user';

  ///
  deleteAllBoxes() async {
    // if box exists delete it

    if (Hive.isBoxOpen(postModelBox)) {
      await Hive.deleteBoxFromDisk(postModelBox);
    }
    if (Hive.isBoxOpen(friendsModelBox)) {
      await Hive.deleteBoxFromDisk(friendsModelBox);
    }
    if (Hive.isBoxOpen(conversationModelBox)) {
      await Hive.deleteBoxFromDisk(conversationModelBox);
    }
    if (Hive.isBoxOpen(profileModelBox)) {
      await Hive.deleteBoxFromDisk(profileModelBox);
    }
    if (Hive.isBoxOpen(notInterestedItems)) {
      await Hive.deleteBoxFromDisk(notInterestedItems);
    }
    if (Hive.isBoxOpen(reportedItems)) {
      await Hive.deleteBoxFromDisk(reportedItems);
    }
    if (Hive.isBoxOpen(mapDataBox)) {
      await Hive.deleteBoxFromDisk(mapDataBox);
    }
  }
}
