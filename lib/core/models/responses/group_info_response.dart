import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';

class GroupInfoResponse extends BaseResponse {
  // GroupChatsBodyChatGroup groupChat;
  Body? body;

  GroupInfoResponse(success, error, this.body) : super(success, error);

  GroupInfoResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    body = json['body'] != null ? Body.fromJson(json['body']) : null;
  }

  @override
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
  GroupModel? group;
  List<UsersInGroup>? usersInGroup;

  Body({this.group, this.usersInGroup});

  Body.fromJson(Map<String, dynamic> json) {
    group = json['group'] != null ? GroupModel.fromJson(json['group']) : null;
    if (json['usersInGroup'] != null) {
      usersInGroup = <UsersInGroup>[];
      json['usersInGroup'].forEach((v) {
        usersInGroup!.add(UsersInGroup.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (group != null) {
      data['group'] = group!.toJson();
    }
    if (usersInGroup != null) {
      data['usersInGroup'] = usersInGroup!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

// class Group {
//   int? id;
//   int? adminId;
//   String? name;
//   String? description;
//   Null? profilePicture;
//   Null? lastMessage;
//   Null? lastMessageFrom;
//   bool? lastMessageStatus;
//   String? type;
//   int? createdAt;
//   int? updatedAt;

//   Group(
//       {this.id,
//       this.adminId,
//       this.name,
//       this.description,
//       this.profilePicture,
//       this.lastMessage,
//       this.lastMessageFrom,
//       this.lastMessageStatus,
//       this.type,
//       this.createdAt,
//       this.updatedAt});

//   Group.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     adminId = json['admin_id'];
//     name = json['name'];
//     description = json['description'];
//     profilePicture = json['profile_picture'];
//     lastMessage = json['last_message'];
//     lastMessageFrom = json['last_message_from'];
//     lastMessageStatus = json['last_message_status'];
//     type = json['type'];
//     createdAt = json['createdAt'];
//     updatedAt = json['updatedAt'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['admin_id'] = adminId;
//     data['name'] = name;
//     data['description'] = description;
//     data['profile_picture'] = profilePicture;
//     data['last_message'] = lastMessage;
//     data['last_message_from'] = lastMessageFrom;
//     data['last_message_status'] = lastMessageStatus;
//     data['type'] = type;
//     data['createdAt'] = createdAt;
//     data['updatedAt'] = updatedAt;
//     return data;
//   }
// }

class UsersInGroup {
  int? id;
  int? fkUserId;
  int? fkConversationId;
  String? type;
  int? createdAt;
  int? updatedAt;
  User? user;
  List<ListOfMutualFriends>? listOfMutualFriends;

  UsersInGroup(
      {this.id,
      this.fkUserId,
      this.fkConversationId,
      this.type,
      this.createdAt,
      this.updatedAt,
      this.user,
      this.listOfMutualFriends});

  UsersInGroup.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkConversationId = json['fk_conversation_id'];
    type = json['type'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    if (json['listOfMutualFriends'] != null) {
      listOfMutualFriends = <ListOfMutualFriends>[];
      json['listOfMutualFriends'].forEach((v) {
        listOfMutualFriends!.add(ListOfMutualFriends.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_conversation_id'] = fkConversationId;
    data['type'] = type;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    if (listOfMutualFriends != null) {
      data['listOfMutualFriends'] =
          listOfMutualFriends!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

// class User {
//   int? id;
//   String? firstName;
//   String? lastName;
//   String? imageUrl;
//   String? userName;
//   String? isFriend;
//   String? isBestFriend;

//   User(
//       {this.id,
//       this.firstName,
//       this.lastName,
//       this.imageUrl,
//       this.userName,
//       this.isFriend,
//       this.isBestFriend});

//   User.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     firstName = json['first_name'];
//     lastName = json['last_name'];
//     imageUrl = json['image_url'];
//     userName = json['user_name'];
//     isFriend = json['is_friend'];
//     isBestFriend = json['is_best_friend'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['first_name'] = firstName;
//     data['last_name'] = lastName;
//     data['image_url'] = imageUrl;
//     data['user_name'] = userName;
//     data['is_friend'] = isFriend;
//     data['is_best_friend'] = isBestFriend;
//     return data;
//   }
// }

// class ListOfMutualFriends {
//   int? id;
//   int? fkSourceId;
//   int? fkTargetId;
//   bool? initiatedBySource;
//   bool? initiatedByTarget;
//   int? createdAt;
//   int? updatedAt;
//   Target? target;
//   Source? source;

//   ListOfMutualFriends(
//       {this.id,
//       this.fkSourceId,
//       this.fkTargetId,
//       this.initiatedBySource,
//       this.initiatedByTarget,
//       this.createdAt,
//       this.updatedAt,
//       this.target,
//       this.source});

//   ListOfMutualFriends.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     fkSourceId = json['fk_source_id'];
//     fkTargetId = json['fk_target_id'];
//     initiatedBySource = json['initiated_by_source'];
//     initiatedByTarget = json['initiated_by_target'];
//     createdAt = json['createdAt'];
//     updatedAt = json['updatedAt'];
//     target = json['target'] != null ? Target.fromJson(json['target']) : null;
//     source = json['source'] != null ? Source.fromJson(json['source']) : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['fk_source_id'] = fkSourceId;
//     data['fk_target_id'] = fkTargetId;
//     data['initiated_by_source'] = initiatedBySource;
//     data['initiated_by_target'] = initiatedByTarget;
//     data['createdAt'] = createdAt;
//     data['updatedAt'] = updatedAt;
//     if (target != null) {
//       data['target'] = target!.toJson();
//     }
//     if (source != null) {
//       data['source'] = source!.toJson();
//     }
//     return data;
//   }
// }

// class Target {
//   int? id;
//   String? firstName;
//   String? lastName;
//   String? imageUrl;

//   Target({this.id, this.firstName, this.lastName, this.imageUrl});

//   Target.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     firstName = json['first_name'];
//     lastName = json['last_name'];
//     imageUrl = json['image_url'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['first_name'] = firstName;
//     data['last_name'] = lastName;
//     data['image_url'] = imageUrl;
//     return data;
//   }
// }

// class Source {
//   int? id;
//   String? firstName;
//   String? lastName;
//   String? imageUrl;

//   Source({this.id, this.firstName, this.lastName, this.imageUrl});

//   Source.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     firstName = json['first_name'];
//     lastName = json['last_name'];
//     imageUrl = json['image_url'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['first_name'] = firstName;
//     data['last_name'] = lastName;
//     data['image_url'] = imageUrl;
//     return data;
//   }
// }
