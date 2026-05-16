import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UserInterestResponse extends BaseResponse {
  List<SetInterests>? body;

  UserInterestResponse(success, error) : super(success, error);

  UserInterestResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    if (json['body'] != null) {
      body = <SetInterests>[];
      json['body'].forEach((v) {
        body!.add(SetInterests.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = body!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SetInterests {
  int? id;
  int? fkUserId;
  dynamic fkInterestId;
  String? createdAt;
  String? updatedAt;

  SetInterests(
      {this.id,
      this.fkUserId,
      this.fkInterestId,
      this.createdAt,
      this.updatedAt});

  SetInterests.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkInterestId = json['fk_interest_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_interest_id'] = fkInterestId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
