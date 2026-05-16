import 'package:hive/hive.dart';
part 'gender_model.g.dart';

@HiveType(typeId: 20) // Assign a unique typeId for the FriendsModelUser
class Gender {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? type;
  // You can include createdAt and updatedAt if needed

  Gender({this.id, this.type});

  factory Gender.fromJson(Map<String, dynamic> json) {
    return Gender(
      id: json['id'],
      type: json['type'],
      // Add createdAt and updatedAt if they exist in the JSON
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type'] = type;
    // Add createdAt and updatedAt if needed
    return data;
  }
}
