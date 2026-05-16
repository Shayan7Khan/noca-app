import 'package:noca/core/models/responses/base_responses/base_response.dart';

import '../other_models/user_profile_model.dart';

class FriendsWithFofResponse extends BaseResponse {
  final Body body;

  FriendsWithFofResponse(super.success, super.error, this.body);

  factory FriendsWithFofResponse.fromJson(Map<String, dynamic> json) =>
      FriendsWithFofResponse(
        json['success'],
        json['error'],
        Body.fromJson(json['body']),
      );

  @override
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = body.toJson();
    return data;
  }
}

class Body {
  Body({
    required this.friends,
    required this.friendsOfFriends,
  });
  final List<Friends> friends;
  final List<FriendsOfFriends> friendsOfFriends;

  factory Body.fromJson(Map<String, dynamic> json) => Body(
        friends: json['friends'] == null
            ? const []
            : List.from(json['friends'])
                .map((e) => Friends.fromJson(e))
                .toList(),
        friendsOfFriends: json['friendsOfFriends'] == null
            ? const []
            : List.from(json['friendsOfFriends'])
                .map((e) => FriendsOfFriends.fromJson(e))
                .toList(),
      );

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['friends'] = friends.map((e) => e.toJson()).toList();
    data['friendsOfFriends'] = friendsOfFriends.map((e) => e.toJson()).toList();
    return data;
  }
}

class Friends {
  Friends({
    required this.id,
    required this.fkSourceId,
    required this.fkTargetId,
    required this.initiatedBySource,
    required this.initiatedByTarget,
    required this.createdAt,
    required this.updatedAt,
    this.source,
    this.target,
    this.isBestFriend = false,
  });
  final int id;
  final int fkSourceId;
  final int fkTargetId;
  final bool initiatedBySource;
  final bool initiatedByTarget;
  final int createdAt;
  final int updatedAt;
  final bool isBestFriend;
  User? source;
  User? target;

  factory Friends.fromJson(Map<String, dynamic> json) => Friends(
        id: json['id'],
        fkSourceId: json['fk_source_id'],
        fkTargetId: json['fk_target_id'],
        initiatedBySource: json['initiated_by_source'],
        initiatedByTarget: json['initiated_by_target'],
        createdAt: json['createdAt'],
        updatedAt: json['updatedAt'],
        isBestFriend: json['isBestFriend'] ?? false,
        source: json['source'] == null ? null : User.fromJson(json['source']),
        target: json['target'] == null ? null : User.fromJson(json['target']),
      );

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_id'] = fkSourceId;
    data['fk_target_id'] = fkTargetId;
    data['initiated_by_source'] = initiatedBySource;
    data['initiated_by_target'] = initiatedByTarget;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['source'] = source?.toJson();
    data['target'] = target?.toJson();
    return data;
  }
}

class FriendsOfFriends {
  FriendsOfFriends({
    required this.id,
    required this.fkSourceId,
    required this.fkTargetId,
    required this.initiatedBySource,
    required this.initiatedByTarget,
    required this.createdAt,
    required this.updatedAt,
    this.source,
    this.target,
  });
  final int id;
  final int fkSourceId;
  final int fkTargetId;
  final bool initiatedBySource;
  final bool initiatedByTarget;
  final int createdAt;
  final int updatedAt;
  final User? source;
  final User? target;

  factory FriendsOfFriends.fromJson(Map<String, dynamic> json) =>
      FriendsOfFriends(
        id: json['id'],
        fkSourceId: json['fk_source_id'],
        fkTargetId: json['fk_target_id'],
        initiatedBySource: json['initiated_by_source'],
        initiatedByTarget: json['initiated_by_target'],
        createdAt: json['createdAt'],
        updatedAt: json['updatedAt'],
        source: json['source'] != null ? User.fromJson(json['source']) : null,
        target: json['target'] != null ? User.fromJson(json['target']) : null,
      );

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_id'] = fkSourceId;
    data['fk_target_id'] = fkTargetId;
    data['initiated_by_source'] = initiatedBySource;
    data['initiated_by_target'] = initiatedByTarget;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['source'] = source?.toJson();
    data['target'] = target?.toJson();
    return data;
  }
}
