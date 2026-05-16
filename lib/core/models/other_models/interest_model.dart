import 'package:hive/hive.dart';
part 'interest_model.g.dart';

@HiveType(typeId: 18) // Assign a unique typeId for the FriendsModelUser
class InterestModel {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? title;
  @HiveField(2)
  String? imageUrl;
  @HiveField(3)
  int? createdAt;
  @HiveField(4)
  int? updatedAt;
  @HiveField(5)
  bool itemSelect = false;

  InterestModel(
      {this.id, this.title, this.imageUrl, this.createdAt, this.updatedAt});

  InterestModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    imageUrl = json['image_url'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['image_url'] = imageUrl;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }

  ///create a copy method here
  InterestModel copy(InterestModel interests) {
    return InterestModel(
        id: interests.id,
        title: interests.title,
        imageUrl: interests.imageUrl,
        createdAt: interests.createdAt,
        updatedAt: interests.updatedAt);
  }
}
