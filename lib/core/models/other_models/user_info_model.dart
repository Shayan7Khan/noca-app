class UserInfo {
  int? id;
  int? fkUserId;
  int? createdAt;
  int? updatedAt;
  List<String>? school;
  List<String>? work;
  List<String>? homeTown;
  String? dateOfBirth;

  UserInfo(
      {this.id,
      this.fkUserId,
      this.dateOfBirth,
      this.homeTown,
      this.school,
      this.work,
      this.createdAt,
      this.updatedAt});

  UserInfo.fromJson(Map<String, dynamic> json) {
    // id = json['id'];
    // fkUserId = json['fk_user_id'];
    dateOfBirth = json['date_of_birth'];
    homeTown =
        json['home_towns'] != null ? json['home_towns'].cast<String>() : [];
    school = json['schools'] != null ? json['schools'].cast<String>() : [];
    work = json['schools'] != null ? json['works'].cast<String>() : [];
    // createdAt = json['createdAt'];
    // updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    // data['id'] = id;
    // data['fk_user_id'] = fkUserId;
    data['date_of_birth'] = dateOfBirth;
    data['home_towns'] = homeTown;
    data['schools'] = school;
    data['works'] = work;
    // data['createdAt'] = createdAt;
    // data['updatedAt'] = updatedAt;
    return data;
  }

  UserInfo.emptyObject() {
    dateOfBirth = 'not added';
    school = [];
    work = [];
    homeTown = [];
  }
}
