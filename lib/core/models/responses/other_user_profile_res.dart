import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class FriendsUserProfileResponse extends BaseResponse {
  FriendsProfileModel? userProfile;

  FriendsUserProfileResponse(success, error) : super(success, error);

  FriendsUserProfileResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    userProfile = json['body'] != null
        ? FriendsProfileModel.fromJson(json['body'])
        : FriendsProfileModel.emptyObj();
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = userProfile?.toJson();

    return data;
  }
}
