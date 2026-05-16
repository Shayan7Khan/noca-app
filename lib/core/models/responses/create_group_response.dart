import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class CreateGroupResponse extends BaseResponse {
  GroupModel? body;

  // CreateGroupResponse(success, error, this.body) : super(success, error);
  CreateGroupResponse(super.success, super.error, this.body);

  CreateGroupResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    body = json['body'] != null ? GroupModel.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = body?.toJson();
    }
    return data;
  }
}

class GroupModel {
  int id;
  String groupName;
  String description;
  int adminId;
  String updatedAt;
  String createdAt;
  String profilePicture;
  List<ConversationUserModel> conversationUsers;

  GroupModel(
      {required this.id,
      required this.groupName,
      required this.description,
      required this.adminId,
      required this.updatedAt,
      required this.profilePicture,
      required this.createdAt,
      this.conversationUsers = const []});

  factory GroupModel.fromJson(Map<String, dynamic> json) => GroupModel(
      id: json['id'] ?? 0,
      groupName: json['name'] ?? json['group_name'] ?? "",
      description: json['description'] ?? "",
      adminId: json['admin_id'] ?? 0,
      profilePicture: json['profile_picture'] ?? "",
      conversationUsers: json['conversation_users'] != null
          ? (json['conversation_users'] as List)
              .map((e) => ConversationUserModel.fromJson(e))
              .toList()
          : [],
      updatedAt: (json['updatedAt'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString());

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['group_name'] = groupName;
    data['description'] = description;
    data['admin_id'] = adminId;
    data['updatedAt'] = updatedAt;
    data['profile_picture'] = profilePicture;
    data['createdAt'] = createdAt;
    data['conversation_users'] =
        conversationUsers.map((v) => v.toJson()).toList();
    return data;
  }
}
