import 'package:hive/hive.dart';

part 'user_work_model.g.dart';

@HiveType(typeId: 15) // Assign a unique typeId for the FriendsModelUser
class UserWorkObject {
  @HiveField(0)
  int? id;
  @HiveField(1)
  int fkUserId;
  @HiveField(2)
  String placeName;
  @HiveField(3)
  String job;
  @HiveField(4)
  String company;
  @HiveField(5)
  dynamic createdAt;
  @HiveField(6)
  dynamic updatedAt;

  UserWorkObject({
    this.id,
    required this.fkUserId,
    required this.placeName,
    required this.job,
    required this.company,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserWorkObject.fromJson(Map<String, dynamic> json) {
    return UserWorkObject(
      id: json['id'],
      fkUserId: json['fk_user_id'],
      placeName: json['place_name'] ?? "",
      job: json['job'] ?? "",
      // company: json['company'] ?? "",
      company: json['place_name'] ?? "",
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }
  factory UserWorkObject.dummyPlace() {
    return UserWorkObject(
      id: 0,
      fkUserId: 0,
      placeName: "",
      job: "",
      company: "",
      createdAt: "",
      updatedAt: "",
    );
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['place_name'] = placeName;
    data['job'] = job;
    data['place_name'] = company;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
