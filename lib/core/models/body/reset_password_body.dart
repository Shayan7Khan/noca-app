class ResetPasswordBody {
  String? email;
  String? phone;
  String? password;
  String? countryCode;
  String? completePhone;
  String? type;
  int? userId;

  ResetPasswordBody({
    this.email,
    this.phone,
    this.password,
    this.countryCode,
    this.completePhone,
    this.type,
    this.userId,
  });

  toJsonEmail() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['email_or_phone_number'] = email;
    data['type'] = type;
    return data;
  }

  toJsonPhone() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['email_or_phone_number'] =
        countryCode == null ? completePhone : "$countryCode$phone";
    data['type'] = type;
    return data;
  }

  toJsonNewPassword() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['newPassword'] = password;
    data['userId'] = userId;
    return data;
  }
}
