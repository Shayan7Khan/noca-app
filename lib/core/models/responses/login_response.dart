import 'package:noca/core/models/responses/base_responses/base_response.dart';

class LoginResponse extends BaseResponse {
  Login? body;

  LoginResponse(success, error) : super(success, error);

  LoginResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    body = json['body'] != null ? Login.fromJson(json['body']) : null;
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

class Login {
  int? id;
  String? email;
  String? firstName;
  String? lastName;
  String? mobile;
  String? accessToken;
  bool? phoneVerifiedAt;

  Login({
    this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.mobile,
    this.accessToken,
    this.phoneVerifiedAt,
  });

  Login.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    mobile = json['mobile'];
    accessToken = json['access_token'];
    phoneVerifiedAt = json['phone_verfied'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['email'] = email;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['mobile'] = mobile;
    data['access_token'] = accessToken;
    data['phone_verified'] = phoneVerifiedAt;
    return data;
  }
}
