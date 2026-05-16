import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';

class FriendWithFriendsOfFriendsForGroupResponse {
  bool? success;
  String? error;
  Body? body;

  FriendWithFriendsOfFriendsForGroupResponse(
      {this.success, this.error, this.body});

  FriendWithFriendsOfFriendsForGroupResponse.fromJson(
      Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? Body.fromJson(json['body']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = body!.toJson();
    }
    return data;
  }
}

class Body {
  List<User>? friends;
  List<User>? friendsOfFriends;
  List<ConversationModel> groups = [];

  Body({this.friends, this.friendsOfFriends, this.groups = const []});

  Body.fromJson(Map<String, dynamic> json) {
    if (json['friends'] != null) {
      friends = <User>[];
      json['friends'].forEach((v) {
        friends!.add(User.fromJson(v));
      });
    }
    if (json['friendsOfFriends'] != null) {
      friendsOfFriends = <User>[];
      json['friendsOfFriends'].forEach((v) {
        friendsOfFriends!.add(User.fromJson(v));
      });
    }
    if (json['groups'] != null) {
      groups = <ConversationModel>[];
      json['groups'].forEach((v) {
        groups.add(ConversationModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (friends != null) {
      data['friends'] = friends!.map((v) => v.toJson()).toList();
    }
    if (friendsOfFriends != null) {
      data['friendsOfFriends'] =
          friendsOfFriends!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
