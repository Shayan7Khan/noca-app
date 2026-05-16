import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/other_models/user_work_model.dart';
import 'package:noca/core/services/date_time_service.dart';
import 'package:hive/hive.dart';

part 'nearby_friends_model.g.dart';

@HiveType(typeId: 27) // Use a unique typeId
class NearbyFriend {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? firstName;
  @HiveField(2)
  String? lastName;
  @HiveField(3)
  String? imageUrl;
  @HiveField(4)
  Uint8List? imageBytes;
  @HiveField(5)
  bool? isOnline;
  @HiveField(6)
  String? updatedAt;
  @HiveField(7)
  String? isFriend;
  @HiveField(8)
  String? isBestFriend;
  @HiveField(9)
  double? distance;
  @HiveField(10)
  String? unit;
  @HiveField(11)
  Location? nearbyLocation;
  @HiveField(12)
  UsersInfo? usersInfo;
  @HiveField(13)
  dynamic timeAgo;
  @HiveField(14)
  List<Interests>? interests;
  @HiveField(15)
  List<ListOfMutualFriends>? listOfMutualFriends;
  @HiveField(16)
  List<UserWorkObject> works = [];
  GlobalKey globalKey = GlobalKey();

  NearbyFriend(this.works,
      {this.id,
      this.firstName,
      this.lastName,
      this.imageUrl,
      this.isOnline,
      this.updatedAt,
      this.isFriend,
      this.isBestFriend,
      this.nearbyLocation,
      this.timeAgo,
      this.distance,
      this.unit,
      // required this.imageBytes,
      this.usersInfo,
      this.interests,
      this.listOfMutualFriends});

  // @override
  LatLng get location =>
      LatLng(nearbyLocation?.latitude ?? 0.0, nearbyLocation?.longitude ?? 0.0);

  NearbyFriend.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    imageUrl = json['image_url'];
    distance = double.tryParse(json['distance']?.toString() ?? '0') ?? 0.0;

    unit = json['unit'] ?? 'Miles';

    works = <UserWorkObject>[];
    if (json['works'] != null) {
      json['works'].forEach((v) {
        works.add(UserWorkObject.fromJson(v));
      });
    }

    // imageBytes = getImageBytes();

    isOnline = json['is_online'];
    // Handle updatedAt parsing safely (can be ISO string from API or custom format from Cache)
    try {
      if (json['updatedAt'] != null) {
        String rawDate = json['updatedAt'].toString();
        // If it already looks like our formatted date, use it directly
        if (rawDate.contains(',') && rawDate.contains(':')) {
          updatedAt = rawDate;
        } else {
          updatedAt =
              DateTimeHelper().convertTimeToLocal(DateTime.parse(rawDate));
        }
      }
    } catch (e) {
      debugPrint("Error parsing updatedAt: $e. Value: ${json['updatedAt']}");
      // Fallback to now if parsing fails
      updatedAt = DateTimeHelper().formatLocalDateTime(DateTime.now());
    }

    if (updatedAt != null) {
      timeAgo = DateTimeService().timeAgoSinceDate(updatedAt.toString());
    }

    isFriend = json['isFriend'];
    isBestFriend = json['isBestFriend'];
    nearbyLocation =
        json['location'] != null ? Location.fromJson(json['location']) : null;
    usersInfo = json['users_info'] != null
        ? UsersInfo.fromJson(json['users_info'])
        : UsersInfo.emptyObject();

    if (json['interests'] != null) {
      interests = <Interests>[];
      json['interests'].forEach((v) {
        interests!.add(Interests.fromJson(v));
      });
    }
    if (json['listOfMutualFriends'] != null) {
      listOfMutualFriends = <ListOfMutualFriends>[];
      json['listOfMutualFriends'].forEach((v) {
        listOfMutualFriends!.add(ListOfMutualFriends.fromJson(v));
      });
    }
  }

  NearbyFriend.fromUserObject(User user) {
    id = user.id;
    firstName = user.firstName;
    lastName = user.lastName;
    imageUrl = user.imageUrl;
    works = user.works;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['image_url'] = imageUrl;
    data['is_online'] = isOnline;
    data['updatedAt'] = updatedAt;
    data['isFriend'] = isFriend;
    data['works'] = works.map((v) => v.toJson()).toList();
    data['isBestFriend'] = isBestFriend;
    data['distance'] = distance;
    data['unit'] = unit;
    if (nearbyLocation != null) {
      data['location'] = nearbyLocation!.toJson();
    }
    if (usersInfo != null) {
      data['users_info'] = usersInfo!.toJson();
    }
    if (interests != null) {
      data['interests'] = interests!.map((v) => v.toJson()).toList();
    }
    if (listOfMutualFriends != null) {
      data['listOfMutualFriends'] =
          listOfMutualFriends!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Location {
  int? id;
  int? fkUserId;
  double? latitude;
  double? longitude;
  double? distance;
  String? unit;

  Location(
      {this.id,
      this.fkUserId,
      this.latitude,
      this.longitude,
      this.distance,
      this.unit});

  Location.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];

    if (json['latitude'] != null) {
      latitude = double.parse(json['latitude'].toString());
    }
    if (json['longitude'] != null) {
      longitude = double.parse(json['longitude'].toString());
    }
    distance = json['distance'] != null
        ? double.parse(json['distance'].toString())
        : null;

    if (json['unit'] != null) {
      unit = json['unit'];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['distance'] = distance;
    data['unit'] = unit;
    return data;
  }
}

class UsersInfo {
  int? id;
  int? fkUserId;
  String? dateOfBirth;
  List<String>? homeTowns;
  List<String>? schools;
  // List<String>? works;
  UserPlace? work;
  int? createdAt;
  int? updatedAt;

  UsersInfo(
      {this.id,
      this.fkUserId,
      this.dateOfBirth,
      this.homeTowns,
      this.work,
      this.schools,
      // this.works,
      this.createdAt,
      this.updatedAt});

  UsersInfo.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    dateOfBirth = json['date_of_birth'];
    if (json['works'] != null) {
      work = UserPlace.fromJson(json['works']);
    }
    homeTowns =
        json['home_towns'] != null ? List<String>.from(json['home_towns']) : [];
    schools = json['schools'] != null ? List<String>.from(json['schools']) : [];
    // works = json['works'].cast<String>();
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['date_of_birth'] = dateOfBirth;
    data['home_towns'] = homeTowns;
    data['schools'] = schools;
    data['works'] = work;
    // data['works'] = works;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }

  UsersInfo.emptyObject() {
    dateOfBirth = 'not added';
    schools = [];
    // works = [];
    work = null;
    homeTowns = [];
  }
}

class Interests {
  int? id;
  String? title;
  String? imageUrl;
  dynamic createdAt;
  dynamic updatedAt;
  UsersInterests? usersInterests;

  Interests(
      {this.id,
      this.title,
      this.imageUrl,
      this.createdAt,
      this.updatedAt,
      this.usersInterests});

  Interests.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    imageUrl = json['image_url'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    usersInterests = json['users_interests'] != null
        ? UsersInterests.fromJson(json['users_interests'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['image_url'] = imageUrl;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    if (usersInterests != null) {
      data['users_interests'] = usersInterests!.toJson();
    }
    return data;
  }
}

class UsersInterests {
  int? id;
  int? fkUserId;
  int? fkInterestId;
  int? createdAt;
  int? updatedAt;

  UsersInterests(
      {this.id,
      this.fkUserId,
      this.fkInterestId,
      this.createdAt,
      this.updatedAt});

  UsersInterests.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkInterestId = json['fk_interest_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_interest_id'] = fkInterestId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class ListOfMutualFriends {
  int? id;
  int? fkSourceId;
  int? fkTargetId;
  bool? isBestFriend;
  int? createdAt;
  int? updatedAt;
  late Target target;
  late Target source;
  List<ListOfMutualFriendsOfFriend>? listOfMutualFriendsOfFriend;

  ListOfMutualFriends(
      {this.id,
      this.fkSourceId,
      this.fkTargetId,
      this.isBestFriend,
      this.createdAt,
      this.updatedAt,
      required this.target,
      required this.source,
      this.listOfMutualFriendsOfFriend});

  ListOfMutualFriends.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkSourceId = json['fk_source_id'];
    fkTargetId = json['fk_target_id'];
    isBestFriend = json['is_best_friend'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    target = json['target'] != null
        ? Target.fromJson(json['target'])
        : Target.dummyUser();
    source = json['source'] != null
        ? Target.fromJson(json['source'])
        : Target.dummyUser();

    if (json['listOfMutualFriendsOfFriend'] != null) {
      listOfMutualFriendsOfFriend = <ListOfMutualFriendsOfFriend>[];
      json['listOfMutualFriendsOfFriend'].forEach((v) {
        listOfMutualFriendsOfFriend!
            .add(ListOfMutualFriendsOfFriend.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_id'] = fkSourceId;
    data['fk_target_id'] = fkTargetId;
    data['is_best_friend'] = isBestFriend;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['target'] = target.toJson();
    data['source'] = source.toJson();
    if (listOfMutualFriendsOfFriend != null) {
      data['listOfMutualFriendsOfFriend'] =
          listOfMutualFriendsOfFriend!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Target {
  int? id;
  String? firstName;
  String? lastName;
  String? imageUrl;

  Target({this.id, this.firstName, this.lastName, this.imageUrl});

  Target.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['image_url'] = imageUrl;
    return data;
  }

  Target.dummyUser() {
    id = 0;
    firstName = "";
    lastName = "";
    imageUrl = "";
  }
}

class ListOfMutualFriendsOfFriend {
  int? id;
  int? fkSourceId;
  int? fkTargetId;
  bool? isBestFriend;
  int? createdAt;
  int? updatedAt;
  Target? target;

  ListOfMutualFriendsOfFriend(
      {this.id,
      this.fkSourceId,
      this.fkTargetId,
      this.isBestFriend,
      this.createdAt,
      this.updatedAt,
      this.target});

  ListOfMutualFriendsOfFriend.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkSourceId = json['fk_source_id'];
    fkTargetId = json['fk_target_id'];
    isBestFriend = json['is_best_friend'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    target = json['target'] != null ? Target.fromJson(json['target']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_id'] = fkSourceId;
    data['fk_target_id'] = fkTargetId;
    data['is_best_friend'] = isBestFriend;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    if (target != null) {
      data['target'] = target!.toJson();
    }
    return data;
  }
}

class DateTimeHelper {
  // Create a DateTime object
  // DateTime utcDateTime = DateTime.utc(2023, 1, 1, 12, 0, 0);

  convertTimeToLocal(DateTime utcDateTime) {
    // Convert the DateTime to the local time zone
    DateTime localDateTime = utcToLocal(utcDateTime);

    // Format the local DateTime
    String formattedTime = formatLocalDateTime(localDateTime);
    return formattedTime;
  }

  DateTime utcToLocal(DateTime utcDateTime) {
    // Create a TZDateTime object using the UTC DateTime and the local time zone
    final local = utcDateTime.toLocal();
    return DateTime(local.year, local.month, local.day, local.hour,
        local.minute, local.second, local.millisecond, local.microsecond);
  }

  String formatLocalDateTime(DateTime localDateTime) {
    // Format the DateTime using the desired pattern
    final formatter = DateFormat('dd MMM, yy hh:mm:ss a');
    return formatter.format(localDateTime);
  }

  differenceLessThanTwoMinutes(DateTime utcDateTime1) {
    // Create two DateTime objects

    // Convert UTC DateTime to local DateTime
    DateTime localDateTime1 = utcToLocal(utcDateTime1);
    DateTime localDateTime2 = DateTime.now();

    // Find the difference between the two DateTime objects
    Duration difference = localDateTime2.difference(localDateTime1);

    // Check if the difference is less than two minutes
    if (difference.inMinutes < 2) {
      // Perform the action (replace this with your actual action)
      return true;
    } else {
      return false;
    }
  }
}
