import 'package:hive/hive.dart';

part 'user_place_model.g.dart';

@HiveType(typeId: 16) // Assign a unique typeId for the FriendsModelUser
class UserPlace {
  @HiveField(0)
  int? id;
  @HiveField(1)
  int fkUserId;
  @HiveField(2)
  String placeName;
  @HiveField(3)
  dynamic createdAt;
  @HiveField(4)
  dynamic updatedAt;

  UserPlace({
    this.id,
    required this.fkUserId,
    required this.placeName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserPlace.fromJson(Map<String, dynamic> json) {
    return UserPlace(
      id: json['id'],
      fkUserId: json['fk_user_id'],
      placeName: json['place_name'] ?? "",
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }
  factory UserPlace.dummyPlace() {
    return UserPlace(
      id: 0,
      fkUserId: 0,
      placeName: "",
      createdAt: "",
      updatedAt: "",
    );
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['place_name'] = placeName;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
