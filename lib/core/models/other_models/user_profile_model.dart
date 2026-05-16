import 'package:hive/hive.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
// import 'package:noca/core/models/other_models/user_place_model.dart';

import 'package:noca/core/models/other_models/user_school_model.dart';
import 'package:noca/core/models/other_models/user_work_model.dart';

part 'user_profile_model.g.dart';

//T0d0: Fix linter issues (camelCase and spellings)
@HiveType(typeId: 19) // Assign a unique typeId for the FriendsModelUser
class User {
  @HiveField(0)
  late int id;
  @HiveField(1)
  String? firstName;
  @HiveField(2)
  String? fullName;
  @HiveField(3)
  String? lastName;
  @HiveField(4)
  String? userName;
  @HiveField(5)
  String? aboutMe;
  @HiveField(6)
  String? email;
  @HiveField(7)
  Gender? gender;
  @HiveField(8)
  String? mobile;
  @HiveField(9)
  bool? isPhoneVerified;
  @HiveField(10)
  bool? userInfoAdded;
  @HiveField(11)
  bool? userInterestAdded;
  @HiveField(12)
  int? createdAt;
  @HiveField(13)
  dynamic updatedAt;
  @HiveField(14)
  dynamic timeAgo;
  @HiveField(15)
  String? imageUrl;
  @HiveField(16)
  bool? isOnline;
  @HiveField(17)
  String? fcmToken;
  @HiveField(18)
  bool? isSocialAuth;
  @HiveField(19)
  List<InterestModel>? interests;
  @HiveField(20)
  List<PostModel>? posts;
  @HiveField(21)
  List<UserPlace>? homeTowns;
  @HiveField(22)
  List<UserSchoolObject>? schools;
  @HiveField(23)
  List<UserWorkObject> works = [];
  @HiveField(24)
  UserPlace? livesIn;
  @HiveField(25)
  int? chatId;
  @HiveField(26)
  int? fkLiveInId;
  @HiveField(27)
  String? message;
  @HiveField(28)
  String? dateOfBirth;
  @HiveField(29)
  FriendsRelation relation = FriendsRelation.unknown;
  @HiveField(30)
  List<MutualFriendModel> listOfMutualFriends = [];
  @HiveField(31)
  String? isbestFriend;
  @HiveField(32)
  bool? isFriend;
  @HiveField(33)
  bool? isFriendOfFriend;

  User(this.works,
      {this.id = 0,
      this.firstName,
      this.fkLiveInId,
      this.lastName,
      this.fullName,
      this.userName,
      this.aboutMe,
      this.email,
      this.mobile,
      this.isPhoneVerified,
      this.userInfoAdded,
      this.userInterestAdded,
      this.gender,
      this.createdAt,
      this.updatedAt,
      this.isOnline,
      this.interests,
      this.livesIn,
      this.fcmToken,
      this.imageUrl,
      this.isSocialAuth,
      this.posts,
      this.timeAgo,
      this.chatId,
      this.message,
      this.homeTowns,
      this.schools,
      this.dateOfBirth,
      this.relation = FriendsRelation.unknown,
      this.isbestFriend,
      this.isFriend,
      this.isFriendOfFriend,
      this.listOfMutualFriends = const <MutualFriendModel>[]});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'] ?? '';
    lastName = json['last_name'] ?? '';
    fullName = '${(firstName ?? '').trim()} ${(lastName ?? '').trim()}';
    userName = json['user_name'];
    aboutMe = json['about_me'];
    email = json['email'];
    if (json['gender'] != null) {
      gender = Gender.fromJson(json['gender']);
    }
    mobile = json['mobile'];
    isPhoneVerified = json['phone_verfied'];
    userInfoAdded = json['user_info_added'];
    userInterestAdded = json['user_interest_added'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    isOnline = json['is_online'];
    imageUrl = json['image_url'];
    chatId = json['chatId'];
    message = json['message'];
    dateOfBirth = json['date_of_birth'];
    isSocialAuth = json['is_social_auth'] ?? false;
    interests = <InterestModel>[];
    if (json['interests'] != null) {
      json['interests'].forEach((v) {
        interests?.add(InterestModel.fromJson(v));
      });
    }
    posts = <PostModel>[];
    if (json['posts'] != null) {
      json['posts'].forEach((v) {
        posts?.add(PostModel.fromJson(v));
      });
    }

    fkLiveInId = json['fk_live_in_id'];

    ///hometown
    homeTowns = <UserPlace>[];
    if (json['home_towns'] != null) {
      json['home_towns'].forEach((v) {
        homeTowns?.add(UserPlace.fromJson(v));
      });
    }
    schools = <UserSchoolObject>[];
    if (json['schools'] != null) {
      json['schools'].forEach((v) {
        schools?.add(UserSchoolObject.fromJson(v));
      });
    }
    works = <UserWorkObject>[];
    if (json['works'] != null) {
      json['works'].forEach((v) {
        works.add(UserWorkObject.fromJson(v));
      });
    }
    if (json['live_in'] != null) {
      livesIn = UserPlace.fromJson(json['live_in']);
    }
    isFriend = json['is_Friend'] == "true" ? true : false;

    if (json['is_friend'] != null) {
      if (json['is_friend'] == "true") {
        relation = FriendsRelation.friend;
      }
    }

    if (json['isBestFriend'] != null) {
      isbestFriend = (json['isBestFriend'] == true) ? 'true' : 'false';
      if (json['isBestFriend'] == true || json['isBestFriend'] == "true") {
        relation = FriendsRelation.bestFriend;
      }
    } else {
      if (json['is_best_friend'] != null) {
        isbestFriend = json['is_best_friend'] ?? 'false';
        if (json['is_best_friend'] == true ||
            json['is_best_friend'] == "true") {
          relation = FriendsRelation.bestFriend;
        }
      }
    }

    listOfMutualFriends = <MutualFriendModel>[];
    if (json['listOfMutualFriends'] != null) {
      json['listOfMutualFriends'].forEach((v) {
        listOfMutualFriends.add(MutualFriendModel.fromJson(v));
      });
    }
  }
  User.fromTargetUser(TargetUser user) {
    id = user.id!;
    firstName = user.firstName;
    lastName = user.lastName;
    email = user.email;
    mobile = user.mobile;
    imageUrl = user.imageUrl;
    isbestFriend = user.isBestFriend.toString();
    isFriend = user.isFriend;
    isFriendOfFriend = user.isFriendOfFriend;
    userName = user.userName;
    isPhoneVerified = user.isPhoneVerified;
    userInfoAdded = user.userInfoAdded;
    userInterestAdded = user.userInterestAdded;
    isOnline = user.isOnline;
    isSocialAuth = user.isSocialAuth;
    createdAt = user.createdAt;
    updatedAt = user.updatedAt;
    isbestFriend = (user.isBestFriend ?? false) ? "true" : "false";
    isFriend = user.isFriend;
    isFriendOfFriend = user.isFriendOfFriend;
    relation = (user.isBestFriend ?? false)
        ? FriendsRelation.bestFriend
        : (user.isFriend ?? false)
            ? FriendsRelation.friend
            : FriendsRelation.friendOfFriend;
    fullName = '${(firstName ?? '').trim()} ${(lastName ?? '').trim()}';
  }

  User.emptyObject() {
    id = 0;
    firstName = "Unknown";
    lastName = "user";
    userName = "@user";
    fullName = "Unknown user";
    aboutMe = "about me";
    email = "";
    // gender = ;
    mobile = "";
    isSocialAuth = false;
    isOnline = false;
    isPhoneVerified = false;
    imageUrl = "";
    homeTowns = [];
    schools = [];
    works = [];
    relation = FriendsRelation.unknown;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['user_name'] = userName;
    data['about_me'] = aboutMe;
    data['fullName'] = fullName;
    data['email'] = email;
    data['gender'] = gender;
    data['mobile'] = mobile;
    data['fk_live_in_id'] = fkLiveInId;
    data['phone_verfied'] = isPhoneVerified;
    data['user_info_added'] = userInfoAdded;
    data['user_interest_added'] = userInterestAdded;
    data['createdAt'] = createdAt;
    data['is_online'] = isOnline;
    data['image_url'] = imageUrl;
    data['is_social_auth'] = isSocialAuth;
    data['date_of_birth'] = dateOfBirth;
    if (interests.isNotEmpty) {
      data['interests'] = interests?.map((v) => v.toJson()).toList();
    }
    if (posts.isNotEmpty) {
      data['posts'] = posts?.map((v) => v.toJson()).toList();
    }
    if (gender != null) {
      data['gender'] = gender?.toJson();
    }

    data['fk_live_in_id'] = fkLiveInId;

    ///hometown
    if (homeTowns != null) {
      data['home_towns'] = homeTowns?.map((v) => v.toJson()).toList();
    }
    if (schools != null) {
      data['schools'] = schools?.map((v) => v.toJson()).toList();
    }
    data['works'] = works.map((v) => v.toJson()).toList();
    if (livesIn != null) {
      data['live_in'] = livesIn?.toJson();
    }
    data['is_friend'] = isFriend;
    data['is_best_friend'] = isbestFriend;
    data['is_friend_of_friend'] = isFriendOfFriend;
    return data;
  }
}
