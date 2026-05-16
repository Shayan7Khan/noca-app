import 'package:flutter/material.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/date_time_service.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/locator.dart';
// import 'package:noca/locator.dart';
import 'package:hive/hive.dart';
part 'post_model.g.dart'; // Required for generated code

@HiveType(typeId: 0) // Ensure typeId is unique
class PostModel {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? description;
  @HiveField(2)
  int? fkUserId;
  @HiveField(3)
  int? fkPostTypeId;
  @HiveField(4)
  int? fkPostLocationId;
  @HiveField(5)
  int? fkPostVisibilityOptionId;
  @HiveField(6)
  int? fkConversationId;
  @HiveField(7)
  String? expireAt;
  @HiveField(8)
  String? createdAt;
  @HiveField(9)
  int? updatedAt;
  @HiveField(10)
  late TargetUser user;
  @HiveField(11)
  PostLocations? postLocation;
  @HiveField(12)
  PostType? postType;
  @HiveField(13)
  PostVisibilityOption? postVisibilityOption;
  @HiveField(14)
  dynamic timeAgo;
  @HiveField(15)
  List<PostResponses>? postResponseList;
  @HiveField(16)
  late int postResponse;
  @HiveField(17)
  bool? isArchived;
  @HiveField(18)
  bool? alreadyJoined;
  @HiveField(19)
  String? image;
  @HiveField(20)
  String? eventTitle;
  @HiveField(21)
  bool isShowMore = false;
  @HiveField(22)
  bool? isInterested;
  @HiveField(23)
  List<PostResponses> eventInterestList = [];
  @HiveField(24)
  List<TargetUser> interestedUsers = [];
  @HiveField(25)
  bool isReached = false;

  GlobalKey globalKey = GlobalKey();

  PostModel({
    this.id,
    this.description,
    this.fkUserId,
    this.fkPostTypeId,
    this.fkPostLocationId,
    this.fkPostVisibilityOptionId,
    this.expireAt,
    this.createdAt,
    this.updatedAt,
    required this.user,
    this.postLocation,
    this.postType,
    this.timeAgo,
    this.postVisibilityOption,
    this.postResponse = 0,
    this.fkConversationId,
    this.isArchived,
    this.alreadyJoined,
    this.image,
    this.eventTitle,
    this.isShowMore = false,
    this.isInterested = false,
    this.eventInterestList = const [],
    this.interestedUsers = const [],
    this.isReached = false,
  });

  PostModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'] ?? "";
    image = json['image'] ?? '';
    eventTitle = json['title'] ?? '';
    fkUserId = json['fk_user_id'];
    isReached = json['is_reached'] == "true" ? true : false;
    fkPostTypeId = json['fk_post_type_id'];
    fkPostLocationId = json['fk_post_location_id'];
    fkConversationId = json["fk_conversation_id"];
    alreadyJoined = json['already_joined'] == "true" ? true : false;
    isInterested = json['is_interested'] == "true" ? true : false;
    fkPostVisibilityOptionId = json['fk_post_visibility_option_id'];

    if (json['expireAt'] != null) {
      expireAt = DateFormat("dd MMM, yyyy hh:mm a").format(
        DateTime.fromMillisecondsSinceEpoch(json['expireAt'] * 1000),
      );
    }
    isArchived = json['is_archived'] ?? false;

    ///
    if (json['createdAt'] != null) {
      if (json['createdAt'] is int) {
        createdAt = DateFormat("dd MMM, yy hh:mm:ss a").format(
          DateTime.fromMillisecondsSinceEpoch(json['createdAt'] * 1000),
        );
      } else {
        // Already a formatted string (from cache)
        createdAt = json['createdAt'].toString();
      }
    }
    if (createdAt != null) {
      timeAgo = DateTimeService()
          .timeAgoSinceDate(createdAt.toString(), fromPost: true);
    }

    updatedAt = json['updatedAt'];

    user = json['user'] != null
        ? TargetUser.fromJson(json['user'])
        : TargetUser.dummyUser();

    ///
    postLocation = json['post_location'] != null
        ? PostLocations.fromJson(json['post_location'])
        : PostLocations.dummyLocation();

    // ///
    postType = json['post_type'] != null
        ? PostType.fromJson(json['post_type'])
        : PostType.dummyPostType();

    ///visibility
    postVisibilityOption = json['post_visibility_option'] != null
        ? PostVisibilityOption.fromJson(json['post_visibility_option'])
        : PostVisibilityOption.dummyVisibilityOptions();

    postResponseList = <PostResponses>[];

    ///list of responses
    if (json['post_responses'] != null) {
      postResponseList = (json['post_responses'] as List)
          .map((v) => PostResponses.fromJson(v))
          .toList();
    }

    ///count
    postResponse = postResponseList.validateNull.length;

    eventInterestList = <PostResponses>[];

    ///list of responses
    if (json['eventInterests'] != null) {
      eventInterestList = (json['eventInterests'] as List)
          .map((v) => PostResponses.fromJson(v))
          .toList();
    }
    interestedUsers = [];

    for (var response in eventInterestList.validateNull) {
      if (response.user != null) {
        interestedUsers.add(response.user!);
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['description'] = description;
    data['image'] = image;
    data['title'] = eventTitle;
    data['fk_user_id'] = fkUserId;
    data['fk_post_type_id'] = fkPostTypeId;
    data['fk_post_location_id'] = fkPostLocationId;
    data['fk_post_visibility_option_id'] = fkPostVisibilityOptionId;
    data["fk_conversation_id"] = fkConversationId;
    data['already_joined'] = (alreadyJoined ?? false) ? "true" : "false";
    data['is_reached'] = (isReached) ? "true" : "false";

    // Define the format that matches your date string
    try {
      if (expireAt != null && expireAt!.isNotEmpty) {
        // If it looks like a formatted string, try to parse it
        if (expireAt!.contains(',')) {
          DateFormat dateFormat = DateFormat("d MMM, yyyy h:mm a");
          DateTime dateTime = dateFormat.parse(expireAt!);
          data['expireAt'] = dateTime.millisecondsSinceEpoch ~/ 1000;
        } else {
          data['expireAt'] = expireAt;
        }
      }
    } catch (e) {
      debugPrint("Error in PostModel.toJson expireAt: $e");
      data['expireAt'] = expireAt;
    }

    try {
      if (createdAt != null && createdAt!.isNotEmpty) {
        if (createdAt!.contains(',')) {
          DateTime dateTime =
              DateFormat("dd MMM, yy hh:mm:ss a").parse(createdAt!);
          data['createdAt'] = dateTime.millisecondsSinceEpoch ~/ 1000;
        } else {
          data['createdAt'] = createdAt;
        }
      }
    } catch (e) {
      debugPrint("Error in PostModel.toJson createdAt: $e");
      data['createdAt'] = createdAt;
    }

    data['updatedAt'] = updatedAt;
    data['is_archived'] = isArchived;
    data['is_interested'] = (isInterested ?? false) ? "true" : "false";
    // data['is_friend'] = isFriend;
    // data['is_best_friend'] = isBestFriend;
    // data['is_friend_of_friend'] = isFriendOfFriend;
    data['user'] = user.toJson();
    if (postLocation != null) {
      data['post_location'] = postLocation?.toJson();
    }
    if (postType != null) {
      data['post_type'] = postType?.toJson();
    }
    if (postVisibilityOption != null) {
      data['post_visibility_option'] = postVisibilityOption?.toJson();
    }
    if (postResponseList != null) {
      data['post_responses'] =
          postResponseList!.map((v) => v.toJson()).toList();
    }
    data['eventInterests'] = eventInterestList.map((v) => v.toJson()).toList();
    return data;
  }

  PostModel.fromJson1(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    fkUserId = json['fk_user_id'];
    fkPostTypeId = json['fk_post_type_id'];
    fkPostLocationId = json['fk_post_location_id'];
    fkPostVisibilityOptionId = json['fk_post_visibility_option_id'];
    expireAt = json['expireAt'];
    createdAt = DateFormat("dd MMM, yy hh:mm:ss a")
        .format(DateTime.fromMillisecondsSinceEpoch(json['createdAt']! * 1000));
    if (createdAt != null) {
      timeAgo = DateTimeService().timeAgoSinceDate(createdAt.toString());
    }
    updatedAt = json['updatedAt'];

    user =
        json.isNotEmpty ? TargetUser.fromJson1(json) : TargetUser.dummyUser();

    ///location
    postLocation = json.isNotEmpty
        ? PostLocations.fromJson1(json)
        : PostLocations.dummyLocation();

    ///type
    postType =
        json.isNotEmpty ? PostType.fromJson1(json) : PostType.dummyPostType();

    ///visibility
    postVisibilityOption = json.isNotEmpty
        ? PostVisibilityOption.fromJson1(json)
        : PostVisibilityOption.dummyVisibilityOptions();

    ///response
    postResponse = json['responses'];
  }

  PostModel.dummyPost() {
    id = 0;
    description =
        "Weekend ski trip to Park City, looking for 1-2people to join on June 21st-23rd. Anyone on Pearl Street who wants to meet mefor Happy hour?";
    fkUserId = 0;
    fkPostTypeId = 0;
    fkPostLocationId = 0;
    fkPostVisibilityOptionId = 0;
    expireAt = '';
    createdAt = '';
    updatedAt = 0;
    user = TargetUser.dummyUser();
    postLocation = PostLocations.dummyLocation();
    postVisibilityOption = PostVisibilityOption.dummyVisibilityOptions();
    postType = PostType.dummyPostType();
    timeAgo = "5 min ago .  ";
    postResponseList = [
      PostResponses.dummyResponse(),
      PostResponses.dummyResponse(),
      PostResponses.dummyResponse(),
      PostResponses.dummyResponse(),
      PostResponses.dummyResponse(),
    ];
    postResponse = 5;
  }
}

class PostFiltersModel {
  int? page;
  String? filter;
  String? postType;
  String? sort;

  PostFiltersModel({this.page, this.filter, this.postType, this.sort});
  PostFiltersModel.fromJson(Map<String, dynamic> json) {
    page = json['page'];
    filter = json['filter'];
    postType = json['postType'];
    sort = json['sort'];
  }

  PostFiltersModel.dummyObject() {
    page = 0;
    filter = "friends";
    postType = "1";
    sort = "nearest";
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['page'] = page;
    data['filter'] = filter;
    data['postType'] = postType;
    data['sort'] = sort;
    return data;
  }
}

@HiveType(typeId: 1) // Assign a unique typeId
class TargetUser {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? firstName;

  @HiveField(2)
  String? lastName;

  @HiveField(3)
  String? userName;

  @HiveField(4)
  String? email;

  @HiveField(5)
  String? imageUrl;

  @HiveField(6)
  String? mobile;

  @HiveField(7)
  bool? isPhoneVerified;

  @HiveField(8)
  bool? userInfoAdded;

  @HiveField(9)
  bool? userInterestAdded;

  @HiveField(10)
  bool? isOnline;

  @HiveField(11)
  bool? isSocialAuth;

  @HiveField(12)
  String? gender;

  @HiveField(13)
  int? createdAt;

  @HiveField(14)
  dynamic updatedAt;

  @HiveField(15)
  bool? isFriend;

  @HiveField(16)
  bool? isBestFriend;

  @HiveField(17)
  bool? isFriendOfFriend;

  @HiveField(18)
  BusinessProfile? businessProfile;

  @HiveField(19)
  bool? requestSent;

  @HiveField(20)
  bool? requestReceived;

  TargetUser({
    this.id,
    this.firstName,
    this.lastName,
    this.userName,
    this.imageUrl,
    this.email,
    this.mobile,
    this.isPhoneVerified,
    this.userInfoAdded,
    this.userInterestAdded,
    this.gender,
    this.createdAt,
    this.updatedAt,
    this.isFriend,
    this.isBestFriend,
    this.isFriendOfFriend,
    this.isOnline,
    this.isSocialAuth,
    this.businessProfile,
    this.requestSent,
    this.requestReceived,
  });

  TargetUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'] ?? "Anonymous";
    lastName = json['last_name'] ?? "User";
    userName = json['user_name'] ?? "@user";
    imageUrl = json['image_url'] ?? "";
    email = json['email'];
    gender = json['gender'];
    mobile = json['mobile'];
    isPhoneVerified = json['phone_verfied'];
    userInfoAdded = json['user_info_added'];
    userInterestAdded = json['user_interest_added'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    isOnline = json['is_online'];
    imageUrl = json['image_url'];
    isSocialAuth = json['is_social_auth'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    isFriend = json['is_friend'] is bool
        ? json['is_friend']
        : json['is_friend'] == "true"
            ? true
            : json['is_Friend'] != null
                ? json['is_Friend'] is bool
                    ? json['is_Friend']
                    : json['is_Friend'] == "true"
                        ? true
                        : false
                : false;
    isBestFriend = json['is_best_friend'] is bool
        ? json['is_best_friend']
        : json['is_best_friend'] == "true"
            ? true
            : false;
    businessProfile = json['business_profile'] != null
        ? BusinessProfile.fromJson(json['business_profile'])
        : null;

    //
    requestSent = json['requestSent'] == "true" ? true : false;
    requestReceived = json['requestReceived'] == "true" ? true : false;
  }

  TargetUser.fromJson1(Map<String, dynamic> json) {
    id = json['userId'];
    firstName = json['first_name'] ?? "Anonymous";
    lastName = json['last_name'] ?? "User";
    userName = json['user_name'] ?? "@user";
    imageUrl = json['image_url'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['user_name'] = userName;
    data['image_url'] = imageUrl;
    data['is_friend'] = isFriend;
    data['is_best_friend'] = isBestFriend;
    data['is_friend_of_friend'] = isFriendOfFriend;
    if (businessProfile != null) {
      data['business_profile'] = businessProfile!.toJson();
    }
    data['request_sent'] = requestSent;
    data['request_received'] = requestReceived;
    return data;
  }

  TargetUser.dummyUser() {
    id = null;
    firstName = '';
    lastName = '';
    imageUrl = '';
    isPhoneVerified = false;
    isOnline = false;
    isSocialAuth = false;
    mobile = '';
    gender = '';
    userInfoAdded = false;
    userInterestAdded = false;
    email = "";
  }
}

@HiveType(typeId: 2) // Use a unique typeId
class PostLocations {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  int? googleMapId;

  @HiveField(3)
  int? createdAt;

  @HiveField(4)
  int? updatedAt;

  @HiveField(5)
  double? latitude;

  @HiveField(6)
  double? longitude;

  PostLocations(
      {this.id, this.name, this.googleMapId, this.createdAt, this.updatedAt});

  PostLocations.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    googleMapId = json['google_map_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    latitude = json['latitude'] != null
        ? double.parse(json['latitude'].toString())
        : null; //json['latitude'];
    longitude = json['longitude'] != null
        ? double.parse(json['longitude'].toString())
        : null; //json['longitude'];
  }

  PostLocations.fromJson1(Map<String, dynamic> json) {
    id = json['location_id'];
    name = json['location'];
    googleMapId = json['google_map_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['google_map_id'] = googleMapId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }

  PostLocations.dummyLocation() {
    googleMapId = 1;
    name = "Boulder, Co";
  }
}

@HiveType(typeId: 3) // Ensure a unique typeId
class PostType {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  PostType({this.id, this.name});

  PostType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  PostType.fromJson1(Map<String, dynamic> json) {
    id = json['post_type_id'];
    name = json['post_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }

  PostType.dummyPostType() {
    id = 1;
    name = "dummy type";
  }
}

@HiveType(typeId: 4) // Ensure a unique typeId
class PostVisibilityOption {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? icon;

  PostVisibilityOption({this.id, this.name, this.icon});

  PostVisibilityOption.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    icon = json['icon'];
  }

  PostVisibilityOption.fromJson1(Map<String, dynamic> json) {
    id = json['post_visibility_option_id'];
    name = json['visibility'];
    icon = json['icon'];
  }

  PostVisibilityOption.dummyVisibilityOptions() {
    name = "dummy";
    icon = "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['icon'] = icon;
    return data;
  }
}

// import 'package:hive/hive.dart';

@HiveType(typeId: 5) // Ensure a unique typeId
class PostResponses {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int? fkUserId;

  @HiveField(2)
  int? fkPostId;

  @HiveField(3)
  dynamic createdAt;

  @HiveField(4)
  dynamic updatedAt;

  @HiveField(5)
  TargetUser? user; // Ensure TargetUser is also registered as Hive type

  PostResponses({this.id, this.fkUserId, this.fkPostId, user});

  PostResponses.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['"fk_user_id"'];
    fkPostId = json['fk_post_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];

    if (json['user'] != null) {
      user = TargetUser.fromJson(json['user']);
      user?.isBestFriend = json['is_best_friend'] == "true" ? true : false;
      if (json['is_Friend'] != null) {
        user?.isFriend = json['is_Friend'] is bool
            ? json['is_Friend']
            : json['is_Friend'] == "true"
                ? true
                : false;
      }
    } else {
      user = TargetUser.dummyUser();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_post_id'] = fkPostId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['user'] = user?.toJson();
    data['is_best_friend'] = (user?.isBestFriend ?? false) ? "true" : "false";
    data['is_Friend'] = (user?.isFriend ?? false) ? "true" : "false";
    return data;
  }

  PostResponses.fromMutualFriendList(ListOfMutualFriends listOfMutualFriends) {
    id = listOfMutualFriends.id;
    fkUserId =
        listOfMutualFriends.fkSourceId == locator<AuthService>().userProfile?.id
            ? listOfMutualFriends.fkSourceId
            : listOfMutualFriends.fkTargetId;

    createdAt = listOfMutualFriends.createdAt;
    updatedAt = listOfMutualFriends.updatedAt;

    user = TargetUser(
      id: listOfMutualFriends.target.id,
      firstName: listOfMutualFriends.target.firstName,
      lastName: listOfMutualFriends.target.lastName,
      imageUrl: listOfMutualFriends.target.imageUrl,
    );
  }

  PostResponses.dummyResponse() {
    id = 0;
    fkPostId = 0;
    fkUserId = 0;
    createdAt = 0;
    updatedAt = 0;
    user = TargetUser.dummyUser();
  }
}

@HiveType(typeId: 25) // Ensure typeId is unique
class BusinessProfile {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? businessName;
  @HiveField(2)
  String? tagline;
  @HiveField(3)
  String? description;
  @HiveField(4)
  String? country;
  @HiveField(5)
  String? stateProvince;
  @HiveField(6)
  String? address;
  @HiveField(7)
  bool? profileCompleted;
  @HiveField(8)
  String? status;
  @HiveField(9)
  int? fkUserId;
  @HiveField(10)
  String? createdAt;
  @HiveField(11)
  String? updatedAt;

  BusinessProfile(
      {this.id,
      this.businessName,
      this.tagline,
      this.description,
      this.country,
      this.stateProvince,
      this.address,
      this.profileCompleted,
      this.status,
      this.fkUserId,
      this.createdAt,
      this.updatedAt});

  BusinessProfile.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    businessName = json['business_name'];
    tagline = json['tagline'];
    description = json['description'];
    country = json['country'];
    stateProvince = json['state_province'];
    address = json['address'];
    profileCompleted = json['profile_completed'];
    status = json['status'];
    fkUserId = json['fk_user_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['business_name'] = businessName;
    data['tagline'] = tagline;
    data['description'] = description;
    data['country'] = country;
    data['state_province'] = stateProvince;
    data['address'] = address;
    data['profile_completed'] = profileCompleted;
    data['status'] = status;
    data['fk_user_id'] = fkUserId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

@HiveType(typeId: 26) // Ensure typeId is unique
class EventInterests {
  @HiveField(0)
  int? id;
  int? fkUserId;
  @HiveField(1)
  int? fkPostId;
  @HiveField(2)
  String? createdAt;
  @HiveField(3)
  String? updatedAt;
  @HiveField(4)
  String? deletedAt;
  @HiveField(5)
  User? user;

  EventInterests(
      {this.id,
      this.fkUserId,
      this.fkPostId,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.user});

  EventInterests.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkPostId = json['fk_post_id'];
    // createdAt = json['createdAt'];
    // updatedAt = json['updatedAt'];
    // deletedAt = json['deletRedAt'];
    if (json['user'] != null) {
      user = User.fromJson(json['user']);
      // user = TargetUser.fromJson(json['user']);
      // user?.isBestFriend = json['is_best_friend'] == "true" ? true : false;
      // user?.isFriend = json['is_Friend'] == "true" ? true : false;
    } else {
      user = User.emptyObject();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_post_id'] = fkPostId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['deletedAt'] = deletedAt;

    if (user != null) {
      data['user'] = user!.toJson();
      // data['is_best_friend'] = (user?.isBestFriend ?? false) ? "true" : "false";
      // data['is_Friend'] = (user?.isFriend ?? false) ? "true" : "false";
    }
    return data;
  }
}
