import 'package:hive/hive.dart';
part 'user_school_model.g.dart';

@HiveType(typeId: 17) // Assign a unique typeId for the FriendsModelUser
class UserSchoolObject {
  @HiveField(0)
  int? id;
  @HiveField(1)
  int fkUserId;
  @HiveField(2)
  String placeName;
  @HiveField(3)
  String schoolName;
  @HiveField(4)
  String degree;
  @HiveField(5)
  dynamic createdAt;
  @HiveField(6)
  dynamic updatedAt;

  UserSchoolObject({
    this.id,
    required this.fkUserId,
    required this.placeName,
    required this.schoolName,
    required this.degree,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserSchoolObject.fromJson(Map<String, dynamic> json) {
    return UserSchoolObject(
      id: json['id'],
      fkUserId: json['fk_user_id'],
      placeName: json['place_name'] ?? "",
      schoolName: json['place_name'] ?? "",
      degree: json['degree'] ?? "",
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }
  factory UserSchoolObject.dummyPlace() {
    return UserSchoolObject(
      id: 0,
      fkUserId: 0,
      placeName: "",
      schoolName: "",
      degree: "",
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
