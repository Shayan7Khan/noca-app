import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

import '../other_models/conversation_model.dart';

class ChatResponse extends BaseResponse {
  Body? body;
  ChatResponse({success, error}) : super(success, error);

  ChatResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    if (json['body'] != null) {
      body = json['body'] != null ? Body.fromJson(json['body']) : null;
    }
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
  bool? isRestricted;
  List<Chat>? chat;

  Body({this.isRestricted, this.chat});

  Body.fromJson(Map<String, dynamic> json) {
    isRestricted = json['isRestricted'];
    if (json['chat'] != null) {
      chat = <Chat>[];
      json['chat'].forEach((v) {
        chat!.add(Chat.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isRestricted'] = isRestricted;
    if (chat != null) {
      data['chat'] = chat!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Chat {
  int? id;
  int? fkFromUserId;
  int? fkConversationId;
  String? type;
  String? message;
  String? status;
  int? createdAt;
  int? updatedAt;
  PostModel? post;
  ConversationUserModel? conversationUsers;

  Chat(
      {this.id,
      this.fkFromUserId,
      this.fkConversationId,
      this.type,
      this.message,
      this.status,
      this.createdAt,
      this.post,
      this.conversationUsers,
      this.updatedAt});

  Chat.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkFromUserId = json['fk_user_id'] ?? json['fk_from_user_id'];
    fkConversationId = json['fk_conversation_id'];
    type = json['type'];
    message = json['message'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    post = json['post'] != null ? PostModel.fromJson(json['post']) : null;
    conversationUsers = json['conversation_user'] != null
        ? ConversationUserModel.fromJson(json['conversation_user'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkFromUserId;
    data['fk_conversation_id'] = fkConversationId;
    data['type'] = type;
    data['message'] = message;
    data['status'] = status;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    if (post != null) {
      data['post'] = post!.toJson();
    }
    return data;
  }
}
