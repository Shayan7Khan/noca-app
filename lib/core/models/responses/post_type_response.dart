import 'package:hive/hive.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';
part 'post_type_response.g.dart'; // Required for generated code

class PostTypeResponse extends BaseResponse {
  List<PostTypeModel>? postType = [];

  PostTypeResponse(success, error) : super(success, error);

  PostTypeResponse.fromJson(json) : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    if (json['body'] != null) {
      postType = <PostTypeModel>[];
      json['body'].forEach((v) {
        postType!.add(PostTypeModel.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (postType != null) {
      data['body'] = postType!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

@HiveType(typeId: 6)
class PostTypeModel {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? imageUrl;

  @HiveField(3)
  int? createdAt;

  @HiveField(4)
  int? updatedAt;

  @HiveField(5)
  bool isSelect = false;

  PostTypeModel({
    this.id,
    this.name,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  PostTypeModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageUrl = json['image_url'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image_url'] = imageUrl;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
