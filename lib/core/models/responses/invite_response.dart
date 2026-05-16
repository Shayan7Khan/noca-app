import 'package:noca/core/models/responses/base_responses/base_response.dart';

class InviteResponse extends BaseResponse {
  Invite? body;

  InviteResponse(success, error) : super(success, error);

  InviteResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? Invite.fromJson(json['body']) : null;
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

class Invite {
  int? id;
  int? fkUserId;
  String? description;
  int? fkPostTypeId;
  int? fkPostVisibilityOptionId;
  int? fkPostLocationId;
  String? expireAt;
  int? updatedAt;
  int? createdAt;

  Invite(
      {this.id,
      this.fkUserId,
      this.description,
      this.fkPostTypeId,
      this.fkPostVisibilityOptionId,
      this.fkPostLocationId,
      this.expireAt,
      this.updatedAt,
      this.createdAt});

  Invite.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    description = json['description'];
    fkPostTypeId = json['fk_post_type_id'];
    fkPostVisibilityOptionId = json['fk_post_visibility_option_id'];
    fkPostLocationId = json['fk_post_location_id'];
    expireAt = json['expireAt'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['description'] = description;
    data['fk_post_type_id'] = fkPostTypeId;
    data['fk_post_visibility_option_id'] = fkPostVisibilityOptionId;
    data['fk_post_location_id'] = fkPostLocationId;
    data['expireAt'] = expireAt;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    return data;
  }
}
