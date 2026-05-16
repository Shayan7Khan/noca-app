import 'package:noca/core/models/responses/base_responses/base_response.dart';

class ConversationCreatedResponse extends BaseResponse {
  Body? body;

  ConversationCreatedResponse(super.success, super.error, this.body);

  ConversationCreatedResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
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
  Conversation? conversation;
  bool? isHistory;
  // bool? isRestricted;

  Body({
    this.conversation,
    this.isHistory,
    // this.isRestricted
  });

  Body.fromJson(Map<String, dynamic> json) {
    conversation =
        json['conversation'] != null ? Conversation.fromJson(json) : null;
    isHistory = json['isHistory'];
    // isRestricted = json['isRestricted'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (conversation != null) {
      data['conversation'] = conversation!.toJson();
    }
    // data['isRestricted'] = isRestricted;
    data['isHistory'] = isHistory;
    return data;
  }
}

class Conversation {
  int? id;
  int? fkSourceUserId;
  dynamic fkTargetUserId;
  int? createdAt;
  int? updatedAt;
  bool? lastMessageStatus;
  String? lastMessage;
  bool? isFriend;
  bool? isBestFriend;
  bool? isFriendOfFriend;

  Conversation(
      {this.id,
      this.fkSourceUserId,
      this.fkTargetUserId,
      this.createdAt,
      this.lastMessageStatus,
      this.lastMessage,
      this.isBestFriend,
      this.isFriendOfFriend,
      this.isFriend,
      this.updatedAt});

  Conversation.fromJson(Map<String, dynamic> map) {
    Map<String, dynamic> json = map['conversation'];
    id = json['id'];
    fkSourceUserId = json['fk_source_user_id'];
    fkTargetUserId = json['fk_target_user_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    lastMessageStatus = json['last_message_status'];
    lastMessage = json['last_message'];
    isFriend = map['is_friend'];
    isBestFriend = map['is_best_friend'];
    // isFriendOfFriend = json['is_friend_of_friend'];
  }
  Conversation.dummyObj() {
    id = 0;
    fkSourceUserId = 0;
    fkTargetUserId = 0;
    lastMessageStatus = false;
    lastMessage = '';
    isFriend = false;
    isBestFriend = false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_user_id'] = fkSourceUserId;
    data['fk_target_user_id'] = fkTargetUserId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data["last_message_status"] = lastMessageStatus;
    data["last_message"] = lastMessage;
    data['is_friend'] = isFriend;
    return data;
  }
}
