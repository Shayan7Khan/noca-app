import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UpdatePasswordResponse extends BaseResponse {
  UpdatePwd? updatePwd;

  UpdatePasswordResponse(
    success,
    error,
  ) : super(success, error);

  UpdatePasswordResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    updatePwd = json['body'] != null ? UpdatePwd.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (updatePwd != null) {
      data['body'] = updatePwd!.toJson();
    }
    return data;
  }
}

class UpdatePwd {
  String? message;

  UpdatePwd({this.message});

  UpdatePwd.fromJson(Map<String, dynamic> json) {
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    return data;
  }
}
