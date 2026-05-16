import 'dart:io';

class SignUpBody {
  String? email;
  String? password;
  String? firstName;
  String? userName;
  String? location;
  String? mobile;
  String? lastName;
  File? image;
  String? fcmToken;
  String? dob;
  String? hometown;
  UserSchool? school;
  UserWork? work;
  String? aboutMe;
  String? countryCode;
  String? completePhone;
  String? imageUrl;
  String? gender;
  int? genderId;

  /// Other fields to be added as well.

  SignUpBody({
    this.email,
    this.password,
    this.location,
    this.firstName,
    this.userName,
    this.lastName,
    this.aboutMe,
    this.mobile,
    this.countryCode,
    this.image,
    this.dob,
    this.hometown,
    this.school,
    this.work,
    this.completePhone,
    this.imageUrl,
    this.gender,
    this.genderId,
    // this.fcmToken,
  });

  toJsonSignup() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['user_name'] = userName;
    data['email'] = email;
    data['mobile'] =
        countryCode == null ? completePhone : "$countryCode$mobile";
    data['password'] = password;
    // data['gender'] = gender;
    data['fk_gender_id'] = genderId;
    return data;
  }

  toJsonUserInfo() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['date_of_birth'] = dob;
    data['city_name'] = hometown;
    // "works": (body.work?.company == "" && body.work?.job == "")
    //       ? null
    //       : body.work?.toJson(),
    //   "schools": (body.school?.degree == "" && body.school?.school == "")
    //       ? null
    //       : body.school?.toJson(),
    data['schools'] = (school?.degree == "" && school?.school == "")
        ? null
        : school?.toJson();
    //  school?.toJson();
    data['works'] =
        (work?.company == "" && work?.job == "") ? null : work?.toJson();
    //  work?.toJson();
    data['about_me'] = aboutMe;
    // data['gender'] = gender;
    data['fk_gender_id'] = genderId;
    return data;
  }

  ///with Image
  toJsonUserInfoWithImage() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['date_of_birth'] = dob;
    data['city_name'] = hometown;
    data['schools'] = school?.toJson();
    data['works'] = work?.toJson();
    data['about_me'] = aboutMe;
    // data['file'] = image;
    data['fk_gender_id'] = genderId;
    return data;
  }

  toJsonLogin() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['mobile'] =
        countryCode == null ? completePhone : "$countryCode$mobile";
    data['password'] = password;
    return data;
  }

  toJsonGoogleAuth() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['image_url'] = imageUrl;
    return data;
  }
}

class UserWork {
  String job;
  String company;

  UserWork({required this.job, required this.company});

  factory UserWork.fromJson(Map<String, dynamic> json) {
    return UserWork(
      job: json['job'],
      // company: json['company'],
      company: json['place_name'],
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['job'] = job.trim();
    data['place_name'] = company.trim();
    return data;
  }
}

class UserSchool {
  String school;
  String degree;

  UserSchool({required this.school, required this.degree});

  factory UserSchool.fromJson(Map<String, dynamic> json) {
    return UserSchool(
      school: json['place_name'],
      degree: json['degree'],
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['place_name'] = school.trim();
    data['degree'] = degree.trim();
    return data;
  }
}
