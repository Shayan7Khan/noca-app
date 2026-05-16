import 'package:noca/core/models/responses/base_responses/base_response.dart';

class ResetPasswordRes extends BaseResponse {
  Reset? body;

  /// Default constructor
  ResetPasswordRes(success, error, this.body) : super(success, error);

  ResetPasswordRes.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? Reset.fromJson(json['body']) : null;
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

class Reset {
  int? userId;
  ResetPassword? resetPassword;
  String? otp;

  Reset({this.userId, this.resetPassword, this.otp});

  Reset.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    resetPassword = json['resetPassword'] != null
        ? ResetPassword.fromJson(json['resetPassword'])
        : null;
    otp = json['otp'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    if (resetPassword != null) {
      data['resetPassword'] = resetPassword!.toJson();
    }
    data['otp'] = otp;
    return data;
  }
}

class ResetPassword {
  bool? passwordChanged;
  bool? verified;
  int? id;
  int? fkUserId;
  String? token;
  bool? sent;
  String? sentBy;
  int? updatedAt;
  int? createdAt;
  int? expireAt;

  ResetPassword(
      {this.passwordChanged,
      this.verified,
      this.id,
      this.fkUserId,
      this.token,
      this.sent,
      this.sentBy,
      this.updatedAt,
      this.createdAt,
      this.expireAt});

  ResetPassword.fromJson(Map<String, dynamic> json) {
    passwordChanged = json['passwordChanged'];
    verified = json['verified'];
    id = json['id'];
    fkUserId = json['fk_user_id'];
    token = json['token'];
    sent = json['sent'];
    sentBy = json['sent_by'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
    expireAt = json['expireAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['passwordChanged'] = passwordChanged;
    data['verified'] = verified;
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['token'] = token;
    data['sent'] = sent;
    data['sent_by'] = sentBy;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    data['expireAt'] = expireAt;
    return data;
  }
}
