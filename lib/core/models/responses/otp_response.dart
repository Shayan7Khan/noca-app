class VerifyOtpResponse {
  bool? success;
  String? error;
  String? message;
  OtpModel? body;

  VerifyOtpResponse({this.success, this.error, this.message, this.body});

  VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    message = json['message'];
    body = json['body'] != null ? OtpModel.fromJson(json['body']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['message'] = message;
    if (body != null) {
      data['body'] = body!.toJson();
    }
    return data;
  }
}

class OtpModel {
  String? token;

  OtpModel({this.token});

  OtpModel.fromJson(Map<String, dynamic> json) {
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token'] = token;
    return data;
  }
}
