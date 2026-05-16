import 'package:noca/core/models/responses/base_responses/base_response.dart';

class PostVisibilityResponse extends BaseResponse {
  List<PostVisibilityOptions>? options = [];

  PostVisibilityResponse(success, error) : super(success, error);

  PostVisibilityResponse.fromJson(json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    if (json['body'] != null) {
      options = <PostVisibilityOptions>[];
      json['body'].forEach((v) {
        options!.add(PostVisibilityOptions.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (options != null) {
      data['body'] = options!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PostVisibilityOptions {
  int? id;
  String? name;
  String? icon;
  bool isSelect = false;
  int? createdAt;
  int? updatedAt;

  PostVisibilityOptions(
      {this.id, this.name, this.icon, this.createdAt, this.updatedAt});

  PostVisibilityOptions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    icon = json['icon'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['icon'] = icon;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
