//T0d0: Fix linter issues (camelCase and spellings)

import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class SinglePostResponse extends BaseResponse {
  late PostModel post;

  SinglePostResponse(success, error) : super(success, error);

  SinglePostResponse.fromJson(json) : super.fromJson(json) {
    post = PostModel.fromJson(json['body']);
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = post;
    return data;
  }
}
