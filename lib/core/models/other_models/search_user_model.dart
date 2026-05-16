import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/other_models/user_info_model.dart';

//T0d0: Fix linter issues (camelCase and spellings)

class SearchUser {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  bool? isPhoneVerified;
  bool? userInfoAdded;
  bool? userInterestAdded;
  int? createdAt;
  int? updatedAt;
  String? imageUrl;
  UserInfo? userInfo;
  bool? isOnline;
  String? fcmToken;
  bool? isSocialAuth;
  List<InterestModel>? interests;
  bool? requestSent;
  FriendsRelation? relation;

  SearchUser({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.isPhoneVerified,
    this.userInfoAdded,
    this.userInterestAdded,
    this.createdAt,
    this.updatedAt,
    this.userInfo,
    this.isOnline,
    this.interests,
    this.fcmToken,
    this.imageUrl,
    this.isSocialAuth,
    this.requestSent = false,
    this.relation = FriendsRelation.unknown,
  });

  SearchUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    mobile = json['mobile'];
    isPhoneVerified = json['phone_verfied_at'];
    userInfoAdded = json['user_info_added'];
    userInterestAdded = json['user_interest_added'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    isOnline = json['is_online'];
    imageUrl = json['image_url'];
    isSocialAuth = json['is_social_auth'];
    userInfo =
        json['user_info'] != null ? UserInfo.fromJson(json['user_info']) : null;
    if (json['interests'] != null) {
      interests = <InterestModel>[];
      json['interests'].forEach((v) {
        interests!.add(InterestModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['mobile'] = mobile;
    data['phone_verfied_at'] = isPhoneVerified;
    data['user_info_added'] = userInfoAdded;
    data['user_interest_added'] = userInterestAdded;
    data['createdAt'] = createdAt;
    data['is_online'] = isOnline;
    data['image_url'] = imageUrl;
    data['is_social_auth'] = isSocialAuth;
    if (userInfo != null) {
      data['user_info'] = userInfo!.toJson();
    }
    if (interests != null) {
      data['interests'] = interests!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
