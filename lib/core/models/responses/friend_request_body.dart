import 'package:noca/core/models/responses/base_responses/base_response.dart';

class AddFriendResponse extends BaseResponse {
  AddFriends? body;

  AddFriendResponse(super.success, super.error, this.body);

  AddFriendResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? AddFriends.fromJson(json['body']) : null;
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

class AddFriends {
  String? status;
  int? id;
  String? fkTargetId;
  int? fkSourceId;
  String? note;
  int? updatedAt;
  int? createdAt;

  AddFriends(
      {this.status,
      this.id,
      this.fkTargetId,
      this.fkSourceId,
      this.note,
      this.updatedAt,
      this.createdAt});

  AddFriends.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    id = json['id'];
    fkTargetId = json['fk_target_id'];
    fkSourceId = json['fk_source_id'];
    note = json['note'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['id'] = id;
    data['fk_target_id'] = fkTargetId;
    data['fk_source_id'] = fkSourceId;
    data['note'] = note;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    return data;
  }
}
