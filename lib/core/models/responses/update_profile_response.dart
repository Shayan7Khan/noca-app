import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UpdateProfileResponse extends BaseResponse {
  UpdateProfile? body;

  UpdateProfileResponse(success, error) : super(success, error);

  UpdateProfileResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    body = json['body'] != null ? UpdateProfile.fromJson(json['body']) : null;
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

class UpdateProfile {
  String? token;
  bool? isPhoneNumberUpdated;
  User? user;
  NewPhoneNumber? newPhoneNumber;

  UpdateProfile({this.isPhoneNumberUpdated, this.newPhoneNumber, this.user});

  UpdateProfile.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    isPhoneNumberUpdated = json['isPhoneNumberUpdated'];
    user = User.fromJson(json['userData']);
    newPhoneNumber = json['new_phone_number'] != null
        ? NewPhoneNumber.fromJson(json['new_phone_number'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token'] = token;
    data['isPhoneNumberUpdated'] = isPhoneNumberUpdated;
    data['updatedUser'] = user?.toJson();
    if (newPhoneNumber != null) {
      data['new_phone_number'] = newPhoneNumber?.toJson();
    }
    return data;
  }
}

class NewPhoneNumber {
  int? id;
  int? fkUserId;
  String? phoneNumber;
  String? updatedAt;
  String? createdAt;

  NewPhoneNumber(
      {this.id,
      this.fkUserId,
      this.phoneNumber,
      this.updatedAt,
      this.createdAt});

  NewPhoneNumber.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    phoneNumber = json['phone_number'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['phone_number'] = phoneNumber;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    return data;
  }
}
