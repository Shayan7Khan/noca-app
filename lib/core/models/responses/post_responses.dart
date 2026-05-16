//T0d0: Fix linter issues (camelCase and spellings)

import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class PostResponse extends BaseResponse {
  List<PostModel> postList = [];

  PostResponse(success, error) : super(success, error);

  PostResponse.fromJson(json) : super.fromJson(json) {
    postList = <PostModel>[];
    if (json['body'] != null) {
      ///dummy list
      // postList.add(PostModel.dummyPost());
      json['body'].forEach((v) {
        postList.add(PostModel.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = postList.map((v) => v.toJson()).toList();
    return data;
  }
}
