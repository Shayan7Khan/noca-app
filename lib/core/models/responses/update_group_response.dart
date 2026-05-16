import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UpdateGroupResponse extends BaseResponse {
  UpdateGroup? body;

  UpdateGroupResponse(success, error, this.body) : super(success, error);

  UpdateGroupResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? UpdateGroup.fromJson(json['body']) : null;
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

class UpdateGroup {
  int? id;
  String? lastMessage;
  int? lastMessageFrom;
  bool? lastMessageStatus;
  bool? isFriend;
  String? type;
  int? adminId;
  String? name;
  String? description;
  String? profilePicture;
  int? createdAt;
  int? updatedAt;

  UpdateGroup(
      {this.id,
      this.lastMessage,
      this.lastMessageFrom,
      this.lastMessageStatus,
      this.isFriend,
      this.type,
      this.adminId,
      this.name,
      this.description,
      this.profilePicture,
      this.createdAt,
      this.updatedAt});

  UpdateGroup.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    lastMessage = json['last_message'] ?? "";
    lastMessageFrom = json['last_message_from'];
    lastMessageStatus = json['last_message_status'];
    isFriend = json['is_friend'] ?? false;
    type = json['type'] ?? "";
    adminId = json['admin_id'];
    name = json['name'] ?? "";
    description = json['description'] ?? "";
    profilePicture = json['profile_picture'] ?? "";
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['last_message'] = lastMessage;
    data['last_message_from'] = lastMessageFrom;
    data['last_message_status'] = lastMessageStatus;
    data['is_friend'] = isFriend;
    data['type'] = type;
    data['admin_id'] = adminId;
    data['name'] = name;
    data['description'] = description;
    data['profile_picture'] = profilePicture;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
