import 'package:noca/core/models/other_models/post_model.dart';

class ArchivePostResponse {
  bool? success;
  String? error;
  List<PostModel>? posts;

  ArchivePostResponse({this.success, this.error, this.posts});

  ArchivePostResponse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    if (json['body'] != null) {
      posts = <PostModel>[];
      json['body'].forEach((v) {
        posts!.add(PostModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (posts != null) {
      data['body'] = posts!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
