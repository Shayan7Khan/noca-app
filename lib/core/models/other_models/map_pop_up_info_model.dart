import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/user_work_model.dart';

class MapPopUpInfoData {
  int? id;
  List<UserWorkObject>? work;
  String? lastName;
  String? firstName;
  FriendsRelation? relation;
  List<ListOfMutualFriends>? listOfMutualFriends = [];
  Map<FriendsRelation, String> get friendsTypeIcon => _friendsTypeIcon;

  ///
  MapPopUpInfoData({
    this.firstName,
    this.lastName,
    this.id,
    this.relation,
    this.listOfMutualFriends,
    this.work,
  });

  MapPopUpInfoData.customData(NearbyFriend friend) {
    listOfMutualFriends = friend.listOfMutualFriends.validateNull;
    firstName = friend.firstName.validateNull;
    id = friend.id.validateNull;
    lastName = friend.lastName.validateNull;
    relation = getRelationType(friend);
    work = friend.works;
  }

  ///get relation type
  FriendsRelation getRelationType(NearbyFriend friend) {
    return friend.isBestFriend == "true"
        ? FriendsRelation.bestFriend
        : friend.isFriend == "true"
            ? FriendsRelation.friend
            : FriendsRelation.friendOfFriend;
  }

  ///return icon for friends
  static final Map<FriendsRelation, String> _friendsTypeIcon = {
    FriendsRelation.bestFriend: kBestFriendsImage,
    FriendsRelation.friend: kFriendsImage,
    FriendsRelation.friendOfFriend: kFriendOfFriendImage
  };
}
