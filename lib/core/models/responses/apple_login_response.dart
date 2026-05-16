import 'package:noca/core/models/responses/base_responses/base_response.dart';

class AppleLoginResponse extends BaseResponse {
  AppleLogin? body;

  AppleLoginResponse(super.success, super.error, this.body);

  AppleLoginResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? AppleLogin.fromJson(json['body']) : null;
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

class AppleLogin {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  bool? isSocialAuth;
  bool? phoneVerfiedAt;
  bool? userInfoAdded;
  bool? userInterestAdded;
  String? accessToken;

  AppleLogin(
      {this.id,
      this.firstName,
      this.lastName,
      this.email,
      this.mobile,
      this.isSocialAuth,
      this.phoneVerfiedAt,
      this.userInfoAdded,
      this.userInterestAdded,
      this.accessToken});

  AppleLogin.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    mobile = json['mobile'];
    isSocialAuth = json['is_social_auth'];
    phoneVerfiedAt = json['phone_verfied'];
    userInfoAdded = json['user_info_added'];
    userInterestAdded = json['user_interest_added'];
    accessToken = json['access_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['mobile'] = mobile;
    data['is_social_auth'] = isSocialAuth;
    data['phone_verfied_at'] = phoneVerfiedAt;
    data['user_info_added'] = userInfoAdded;
    data['user_interest_added'] = userInterestAdded;
    data['access_token'] = accessToken;
    return data;
  }
}
