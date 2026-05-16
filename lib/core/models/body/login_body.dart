class LoginBody {
  String? mobile;
  String? password;

  LoginBody({this.mobile, this.password});

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['mobile'] = mobile;
    data['password'] = password;
    return data;
  }
}
