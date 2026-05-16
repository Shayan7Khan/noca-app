import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UserProfileResponse extends BaseResponse {
  User? profile;

  UserProfileResponse(success, error) : super(success, error);

  UserProfileResponse.fromJson(json) : super.fromJson(json) {
    if (json['body'] != null) {
      profile = User.fromJson(json['body']);
    }
  }
}
