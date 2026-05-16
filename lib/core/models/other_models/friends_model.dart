import 'package:hive/hive.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
part 'friends_model.g.dart';

@HiveType(typeId: 7) // Assign a unique typeId for the FriendsModel

class FriendsModel {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int? fkSourceId;

  @HiveField(2)
  int? fkTargetId;

  @HiveField(3)
  bool? isBestFriend;

  @HiveField(4)
  int? createdAt;

  @HiveField(5)
  int? updatedAt;

  @HiveField(6)
  bool? bestFriendInitiatedBySource;

  @HiveField(7)
  bool? bestFriendInitiatedByTarget;

  @HiveField(8)
  late FriendsModelUser friend;

  @HiveField(9)
  List<MutualFriendModel> listOfMutualFriends = [];

  FriendsModel(
      {this.id,
      this.fkSourceId,
      this.fkTargetId,
      this.isBestFriend,
      this.createdAt,
      this.bestFriendInitiatedBySource,
      this.bestFriendInitiatedByTarget,
      this.updatedAt,
      required this.friend});

  FriendsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkSourceId = json['fk_source_id'];
    fkTargetId = json['fk_target_id'];
    isBestFriend = json['is_best_friend'] == "true" ? true : false;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    bestFriendInitiatedBySource = json['initiated_by_source'];
    bestFriendInitiatedByTarget = json['initiated_by_target'];

    ///
    friend = json['user'] != null
        ? FriendsModelUser.fromJson(json['user'])
        : FriendsModelUser.dummyUser();

    ///
    listOfMutualFriends = <MutualFriendModel>[];
    if (json['listOfMutualFriends'] != null) {
      json['listOfMutualFriends'].forEach((v) {
        listOfMutualFriends.add(MutualFriendModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_id'] = fkSourceId;
    data['fk_target_id'] = fkTargetId;
    data['is_best_friend'] = (isBestFriend ?? false) ? "true" : "false";
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['initiated_by_source'] = bestFriendInitiatedBySource;
    data['initiated_by_target'] = bestFriendInitiatedByTarget;
    data['user'] = friend.toJson();
    data['listOfMutualFriends'] =
        listOfMutualFriends.map((v) => v.toJson()).toList();
    return data;
  }
}

@HiveType(typeId: 8) // Assign a unique typeId for the FriendsModelUser
class FriendsModelUser {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? firstName;

  @HiveField(2)
  String? lastName;

  @HiveField(3)
  String? imageUrl;

  @HiveField(4)
  bool? isBestFriend;

  FriendsModelUser(
      {this.id,
      this.firstName,
      this.lastName,
      this.imageUrl,
      this.isBestFriend});

  FriendsModelUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    imageUrl = json['image_url'];
    isBestFriend = json['isBestFriend'] ?? false;
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['image_url'] = imageUrl;
    data['isBestFriend'] = isBestFriend;
    return data;
  }

  FriendsModelUser.dummyUser() {
    id = 0;
    firstName = "user";
    lastName = "";
    imageUrl = "";
  }
}
