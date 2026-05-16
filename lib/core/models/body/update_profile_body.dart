import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';

class UpdateProfileBody {
  String? firstName;
  String? lastName;
  String? userName;
  String? email;
  String? mobile;
  String? countryCode;
  Gender? gender;
  int? genderId;
  String? imageUrl;
  String? dateOfBirth;
  List<Place> homeTowns = [];
  List<Place> schools = [];
  List<Place> works = [];
  // List<String>? homeTown = [];
  // List<String>? school = [];
  // List<String>? work = [];
  List<int>? interestId;
  // List<UserPlace>? homeTowns = [];
  // List<UserPlace>? schools = [];
  // List<UserPlace>? works = [];
  UserPlace? livesIn;
  int? livesInId;

  UpdateProfileBody(
      {this.firstName,
      this.lastName,
      this.userName,
      this.email,
      this.mobile,
      this.countryCode,
      this.gender,
      this.genderId,
      this.imageUrl,
      this.dateOfBirth,
      // this.homeTown,
      // this.school,
      // this.work,
      required this.homeTowns,
      required this.schools,
      required this.works,
      this.livesInId,
      this.interestId});

  UpdateProfileBody.fromJson(Map<String, dynamic> json) {
    firstName = json['first_name'];
    lastName = json['last_name'];
    lastName = json['user_name'];
    email = json['email'];
    genderId = json['fk_gender_id'];
    mobile = json['mobile'];
    if (json['gender']) {
      gender = Gender.fromJson(json['gender']);
    }
    imageUrl = json['image_url'];
    dateOfBirth = json['date_of_birth'];
    livesInId = json['fk_live_in_id'];
    // homeTown = json['home_town'];
    // school = json['school'];
    // work = json['work'];

    ///hometown
    // if (json['home_towns'] != null) {
    //   homeTowns = <UserPlace>[];
    //   json['home_towns'].forEach((v) {
    //     homeTowns?.add(UserPlace.fromJson(v));
    //   });
    // }
    // if (json['schools'] != null) {
    //   schools = <UserPlace>[];
    //   json['schools'].forEach((v) {
    //     schools?.add(UserPlace.fromJson(v));
    //   });
    // }
    // if (json['works'] != null) {
    //   works = <UserPlace>[];
    //   json['works'].forEach((v) {
    //     works?.add(UserPlace.fromJson(v));
    //   });
    // }
    if (json['live_in'] != null) {
      livesIn = UserPlace.fromJson(json['live_in']);
    }
    interestId = json['interest_id'].cast<int>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['user_name'] = userName;
    data['email'] = email;
    data['fk_gender_id'] = genderId;
    data['mobile'] = "$countryCode$mobile";
    // data['gender'] = gender;
    // data['image_url'] = imageUrl;
    data['date_of_birth'] = dateOfBirth;
    // data['fk_live_in_id'] = livesInId;
    // data['interest_id'] = interestId;
    // data['home_towns'] = homeTowns.map((v) => v.toJson()).toList();
    // data['schools'] = schools.map((v) => v.toJson()).toList();
    // data['works'] = works.map((v) => v.toJson()).toList();

    ///hometown
    // if (homeTowns != null) {
    //   data['home_towns'] = homeTowns?.map((v) => v.toJson()).toList();
    // }
    // if (schools != null) {
    //   data['schools'] = schools?.map((v) => v.toJson()).toList();
    // }
    // if (homeTowns != null) {
    //   data['works'] = works?.map((v) => v.toJson()).toList();
    // }
    // if (livesIn != null) {
    //   data['lives_in'] = livesIn?.toJson();
    // }

    return data;
  }

  Map<String, dynamic> toJsonPersonalDataUpdate() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (firstName != null) data['first_name'] = firstName;
    if (lastName != null) data['last_name'] = lastName;
    if (userName != null) data['user_name'] = userName;
    if (email != null) data['email'] = email;
    if (genderId != null) data['fk_gender_id'] = genderId;
    if (mobile != null) data['mobile'] = "$countryCode$mobile";
    if (dateOfBirth != null) data['date_of_birth'] = dateOfBirth;
    return data;
  }

  Map<String, dynamic> toJsonHomeSchoolWork() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['home_towns'] = homeTowns.map((v) => v.toJson()).toList();
    data['schools'] = schools.map((v) => v.toJson()).toList();
    data['works'] = works.map((v) => v.toJson()).toList();
    return data;
  }

  UpdateProfileBody.fromUserObj(User user, List<int> selectedInterestIdsList) {
    firstName = user.firstName.validateNull;
    lastName = user.lastName.validateNull;
    userName = user.userName.validateNull;
    email = user.email.validateNull;
    gender = user.gender;
    mobile =
        separateCountryCodeAndNumber(user.mobile.validateNull)?.phoneNumber;
    countryCode =
        separateCountryCodeAndNumber(user.mobile.validateNull)?.countryCode;
    imageUrl = user.imageUrl.validateNull;
    interestId = selectedInterestIdsList;
    dateOfBirth = user.dateOfBirth.validateNull;
    livesIn = user.livesIn;
    if (user.livesIn != null) livesInId = user.livesIn?.id;
    homeTowns = [];
    works = [];
    schools = [];
    user.homeTowns?.forEach((element) {
      homeTowns.add(Place(name: element.placeName, id: element.id));
    });
    for (var element in user.works) {
      works.add(Place(name: element.placeName, id: element.id));
    }
    user.schools?.forEach((element) {
      schools.add(Place(name: element.placeName, id: element.id));
    });

    // if (user.homeTowns != null) {
    //   user.homeTowns?.forEach((element) {
    //     // homeTown?.add(element.placeName);
    //     homeTowns?.add(element);
    //   });
    // }
    // if (user.works.isNotEmpty) {
    //   // ignore: avoid_function_literals_in_foreach_calls
    //   user.works.forEach((element) {
    //     // work?.add(element.placeName);
    //     works?.add(element);
    //   });
    // }
    // if (user.schools != null) {
    //   user.schools?.forEach((element) {
    //     // school?.add(element.placeName);
    //     schools?.add(element);
    //   });
    // }
    ///
    // if (user.userInfo != null) {
    // homeTown = user.homeTowns;
    // school = user.schools.validateNull;
    // work = user.works.validateNull;
    // user.dateOfBirth != null
    //     ? DateFormat('yyyy-MM-dd')
    //         .format(DateTime.parse(user.dateOfBirth.validateNull))
    //     : "";
    // }
  }
}

class Place {
  int? id;
  late String name;

  Place({this.id, required this.name});

  Place.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] ?? "";
  }
  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}
