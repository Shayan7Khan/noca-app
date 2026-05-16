import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

import '../other_models/user_profile_model.dart';

class GroupChatResponse extends BaseResponse {
  GroupChatResponse({success, error, this.body = const <GroupChatObject>[]})
      : super(success, error);
  List<GroupChatObject>? body;
  List<ConversationUserModel> conversationUsers = [];

  GroupChatResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'] ?? false;
    error = null;

    body = (json['body'] != null)
        ? List.from(json['body'])
            .map((e) => GroupChatObject.fromJson(e))
            .toList()
        : [];
    conversationUsers = [];
    if (json['usersInGroup'] != null) {
      conversationUsers = <ConversationUserModel>[];
      json['usersInGroup'].forEach((v) {
        if (v['user'] == null) return;
        conversationUsers.add(ConversationUserModel.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = body?.map((e) => e.toJson()).toList();
    return data;
  }
}

class GroupChatObject {
  GroupChatObject({
    required this.id,
    required this.message,
    required this.senderId,
    required this.groupId,
    required this.createdAt,
    required this.updatedAt,
    required this.chatGroup,
    required this.plainMessage,
    this.conversationUsers = const [],
    this.user,
    this.post,
  });

  late final int id;
  late final String message;
  late final String plainMessage;
  late final int senderId;
  late final int groupId;
  late final String createdAt;
  late final String updatedAt;
  late final ChatGroup chatGroup;
  final PostModel? post;
  List<ConversationUserModel> conversationUsers = [];
  User? user;

  factory GroupChatObject.fromJson(Map<String, dynamic> json) {
    List<ConversationUserModel> conversationUsers = [];
    if (json['conversation_users'] != null) {
      json['conversation_users'].forEach((v) {
        conversationUsers.add(ConversationUserModel.fromJson(v));
      });
    }

    return GroupChatObject(
      id: json['id'] ?? 0,
      message: json['message'] ?? "",
      plainMessage: json['plain_message'] ?? "",
      senderId: json['sender_id'] ?? 0,
      groupId: json['group_id'] ?? 0,
      createdAt: (json['createdAt'] ?? "").toString(),
      updatedAt: (json['updatedAt'] ?? "").toString(),
      conversationUsers: conversationUsers,
      chatGroup: json['Conversation'] != null
          ? ChatGroup.fromJson(json['Conversation'])
          : ChatGroup.fromJson({}),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      post: json['post'] != null ? PostModel.fromJson(json['post']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['message'] = message;
    data['plain_message'] = plainMessage;
    data['sender_id'] = senderId;
    data['group_id'] = groupId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['chat_group'] = chatGroup.toJson();
    data['user'] = user?.toJson();
    data['conversation_users'] =
        conversationUsers.map((v) => v.toJson()).toList();
    return data;
  }
}

class ChatGroup {
  ChatGroup({
    required this.id,
    required this.adminId,
    required this.groupName,
    required this.description,
    required this.profilePicture,
    required this.createdAt,
    required this.updatedAt,
  });
  late final int id;
  late final int adminId;
  late final String groupName;
  late final String description;
  late final String profilePicture;
  late final String createdAt;
  late final String updatedAt;

  ChatGroup.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    adminId = json['admin_id'] ?? 0;
    groupName = json['group_name'] ?? "";
    description = json['description'] ?? "";
    profilePicture = json['profile_picture'] ?? "";
    createdAt = (json['createdAt'] ?? "").toString();
    updatedAt = (json['updatedAt'] ?? "").toString();
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['admin_id'] = adminId;
    data['group_name'] = groupName;
    data['description'] = description;
    data['profile_picture'] = profilePicture;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
