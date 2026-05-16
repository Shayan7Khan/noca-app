import 'package:noca/core/models/body/signup_body.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UserInfoResponse extends BaseResponse {
  UserInformationUpdate? body;

  UserInfoResponse(
    success,
    error,
  ) : super(error, success);

  UserInfoResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null
        ? UserInformationUpdate.fromJson(json['body'])
        : null;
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

class UserInformationUpdate {
  int? id;
  int? fkUserId;
  String? dateOfBirth;
  String? homeTown;
  UserSchool? school;
  UserWork? work;
  dynamic updatedAt;
  dynamic createdAt;

  UserInformationUpdate(
      {this.id,
      this.fkUserId,
      this.dateOfBirth,
      this.homeTown,
      this.school,
      this.work,
      this.updatedAt,
      this.createdAt});

  UserInformationUpdate.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    dateOfBirth = json['date_of_birth'];
    homeTown = json['home_town'];
    if (json['school'] != null) {
      school = UserSchool.fromJson(json['school']);
    }
    if (json['work'] != null) {
      work = UserWork.fromJson(json['work']);
    }
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['date_of_birth'] = dateOfBirth;
    data['home_town'] = homeTown;
    data['school'] = school?.toJson();
    data['work'] = work?.toString();
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    return data;
  }
}
