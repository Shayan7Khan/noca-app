import 'package:hive/hive.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';

part 'mutual_friend_model.g.dart';

@HiveType(typeId: 9) // Assign a unique typeId for the FriendsModel
class MutualFriendModel {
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
  int? deletedAt;
  @HiveField(7)
  late FriendsTargetModel target;
  @HiveField(8)
  late FriendsTargetModel source;

  MutualFriendModel(
      {this.id,
      this.fkSourceId,
      this.fkTargetId,
      this.isBestFriend,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      required this.source,
      required this.target});

  MutualFriendModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkSourceId = json['fk_source_id'];
    fkTargetId = json['fk_target_id'];
    isBestFriend = json['is_best_friend'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    source = json['source'] != null
        ? FriendsTargetModel.fromJson(json['source'])
        : FriendsTargetModel.emptyObj();
    target = json['target'] != null
        ? FriendsTargetModel.fromJson(json['target'])
        : FriendsTargetModel.emptyObj();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_id'] = fkSourceId;
    data['fk_target_id'] = fkTargetId;
    data['is_best_friend'] = isBestFriend;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['deletedAt'] = deletedAt;
    data['target'] = target.toJson();
    data['source'] = target.toJson();

    return data;
  }
}
