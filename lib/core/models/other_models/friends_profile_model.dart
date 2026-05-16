import 'package:hive/hive.dart';
import 'package:noca/core/models/other_models/friends_model.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/models/other_models/user_school_model.dart';
import 'package:noca/core/models/other_models/user_work_model.dart';

part 'friends_profile_model.g.dart';

@HiveType(typeId: 10)
class FriendsProfileModel {
  @HiveField(0)
  late bool isMyFriend;

  @HiveField(1)
  late bool isBestFriend;

  @HiveField(2)
  FriendsModel? friend;

  @HiveField(3)
  late FriendsUserDataModel userData;

  @HiveField(4)
  late List<MutualFriendModel> listOfMutualFriends;

  @HiveField(5)
  FriendsLocationModel? location;

  FriendsProfileModel({
    required this.isMyFriend,
    required this.isBestFriend,
    required this.userData,
    required this.listOfMutualFriends,
    this.location,
    this.friend,
  });

  factory FriendsProfileModel.fromJson(Map<String, dynamic> json) {
    return FriendsProfileModel(
      isMyFriend: json['isMyFriend'] ?? false,
      isBestFriend: json['isBestFriend'] ?? false,
      friend:
          json['friend'] != null ? FriendsModel.fromJson(json['friend']) : null,
      userData: json['userData'] != null
          ? FriendsUserDataModel.fromJson(json['userData'])
          : FriendsUserDataModel.emptyObject(),
      listOfMutualFriends: (json['listOfMutualFriends'] as List?)
              ?.map((v) => MutualFriendModel.fromJson(v))
              .toList() ??
          [],
      location: json['lastLocation'] != null
          ? FriendsLocationModel.fromJson(json['lastLocation'])
          : FriendsLocationModel.dummyLocation(),
    );
  }

  factory FriendsProfileModel.emptyObj() {
    return FriendsProfileModel(
      isMyFriend: false,
      isBestFriend: false,
      userData: FriendsUserDataModel.emptyObject(),
      listOfMutualFriends: [],
      location: FriendsLocationModel.dummyLocation(),
      friend: null,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'isMyFriend': isMyFriend,
      'isBestFriend': isBestFriend,
      'friend': friend?.toJson(),
      'userData': userData.toJson(),
      'listOfMutualFriends':
          listOfMutualFriends.map((v) => v.toJson()).toList(),
      'lastLocation': location?.toJson(),
    };
    return data;
  }
}

@HiveType(typeId: 11)
class FriendModel {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int? fkSourceId;

  @HiveField(2)
  int? fkTargetId;

  @HiveField(3)
  bool? isBestFriend;

  @HiveField(4)
  int? createdAt;

  @HiveField(5)
  int? updatedAt;

  FriendModel({
    this.id,
    this.fkSourceId,
    this.fkTargetId,
    this.isBestFriend,
    this.createdAt,
    this.updatedAt,
  });

  factory FriendModel.fromJson(Map<String, dynamic> json) {
    return FriendModel(
      id: json['id'],
      fkSourceId: json['fk_source_id'],
      fkTargetId: json['fk_target_id'],
      isBestFriend: json['is_best_friend'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fk_source_id': fkSourceId,
        'fk_target_id': fkTargetId,
        'is_best_friend': isBestFriend,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}

@HiveType(typeId: 12)
class FriendsUserDataModel {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? firstName;

  @HiveField(2)
  String? lastName;

  @HiveField(3)
  String? email;

  @HiveField(4)
  String? imageUrl;

  @HiveField(5)
  String? userName;

  @HiveField(6)
  String? mobile;

  @HiveField(7)
  UserPlace? livesIn;

  @HiveField(8)
  List<UserWorkObject> works;

  @HiveField(9)
  List<UserPlace>? hometowns;

  @HiveField(10)
  List<UserSchoolObject>? schools;

  @HiveField(11)
  late List<InterestModel> interests;

  @HiveField(12)
  late List<PostModel> posts;

  @HiveField(13)
  String? dateOfBirth;

  @HiveField(14)
  bool? requestSent;

  @HiveField(15)
  bool? requestReceived;

  FriendsUserDataModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.imageUrl,
    this.userName,
    this.mobile,
    this.dateOfBirth,
    this.livesIn,
    this.hometowns,
    this.schools,
    this.works = const [],
    required this.interests,
    required this.posts,
    this.requestSent,
    this.requestReceived,
  });

  factory FriendsUserDataModel.fromJson(Map<String, dynamic> json) {
    return FriendsUserDataModel(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      userName: json['user_name'],
      email: json['email'],
      imageUrl: json['image_url'],
      mobile: json['mobile'],
      dateOfBirth: json['date_of_birth'],
      hometowns: (json['home_towns'] as List?)
              ?.map((v) => UserPlace.fromJson(v))
              .toList() ??
          [],
      schools: (json['schools'] as List?)
              ?.map((v) => UserSchoolObject.fromJson(v))
              .toList() ??
          [],
      works: (json['works'] as List?)
              ?.map((v) => UserWorkObject.fromJson(v))
              .toList() ??
          [],
      livesIn:
          json['live_in'] != null ? UserPlace.fromJson(json['live_in']) : null,
      interests: (json['interests'] as List?)
              ?.map((v) => InterestModel.fromJson(v))
              .toList() ??
          [],
      posts: (json['posts'] as List?)
              ?.map((v) => PostModel.fromJson(v))
              .toList() ??
          [],
      requestSent: json['requestSent'] == "true" ? true : false,
      requestReceived: json['requestReceived'] == "true" ? true : false,
    );
  }

  factory FriendsUserDataModel.emptyObject() {
    return FriendsUserDataModel(
      id: 0,
      firstName: '',
      lastName: '',
      userName: '',
      email: '',
      imageUrl: '',
      mobile: '',
      dateOfBirth: 'not added',
      hometowns: [],
      schools: [],
      works: [],
      livesIn: null,
      interests: [],
      posts: [],
      requestSent: false,
      requestReceived: false,
    );
  }
  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'image_url': imageUrl,
        'mobile': mobile,
        'date_of_birth': dateOfBirth,
        'home_towns': hometowns?.map((v) => v.toJson()).toList(),
        'schools': schools?.map((v) => v.toJson()).toList(),
        'works': works.map((v) => v.toJson()).toList(),
        'live_in': livesIn?.toJson(),
        'interests': interests.map((v) => v.toJson()).toList(),
        'posts': posts.map((v) => v.toJson()).toList(),
      };
}

@HiveType(typeId: 13)
class FriendsTargetModel {
  @HiveField(0)
  int? id;

  @HiveField(1)
  late String firstName;

  @HiveField(2)
  late String lastName;

  @HiveField(3)
  late String imageUrl;

  FriendsTargetModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.imageUrl,
  });

  factory FriendsTargetModel.fromJson(Map<String, dynamic> json) {
    return FriendsTargetModel(
      id: json['id'],
      firstName: json['first_name'] ?? 'Unknown',
      lastName: json['last_name'] ?? 'User',
      imageUrl: json['image_url'] ?? '',
    );
  }

  factory FriendsTargetModel.emptyObj() {
    return FriendsTargetModel(
      id: 0,
      firstName: 'Unknown',
      lastName: 'User',
      imageUrl:
          'https://www.seekpng.com/png/detail/258-2585262_girl-with-laptop-png.png',
    );
  }
  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'image_url': imageUrl,
      };
}

@HiveType(typeId: 14) // Assign a unique typeId for the FriendsModelUser
class FriendsLocationModel {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? name;
  @HiveField(2)
  double? latitude;
  @HiveField(3)
  double? longitude;
  FriendsLocationModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });
  factory FriendsLocationModel.fromJson(Map<String, dynamic> json) {
    return FriendsLocationModel(
      id: json['id'] ?? 0,
      name: "",
      latitude: json['latitude'] != null
          ? double.parse(json['latitude'].toString())
          : 0.0,
      longitude: json['longitude'] != null
          ? double.parse(json['longitude'].toString())
          : 0.0,
    );
  }

  factory FriendsLocationModel.dummyLocation() {
    return FriendsLocationModel(
      id: 0,
      name: "dummy Location",
      latitude: 0.0,
      longitude: 0.0,
    );
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}
