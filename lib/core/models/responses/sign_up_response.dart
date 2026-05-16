class SignUpRes {
  bool? success;
  String? error;
  SignUp? body;

  SignUpRes({this.success, this.error, this.body});

  SignUpRes.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? SignUp.fromJson(json['body']) : null;
  }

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

class SignUp {
  String? otp;
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;

  SignUp(
      {this.otp,
      this.id,
      this.firstName,
      this.lastName,
      this.email,
      this.mobile});

  SignUp.fromJson(Map<String, dynamic> json) {
    otp = json['otp'];
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    mobile = json['mobile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['otp'] = otp;
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['mobile'] = mobile;
    return data;
  }
}
