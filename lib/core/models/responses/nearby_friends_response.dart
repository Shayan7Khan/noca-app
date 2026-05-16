import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class NearbyFriendsResponse extends BaseResponse {
  List<NearbyFriend> nearbyUsersList = [];
  List<PostModel> nearbyEventsList = [];

  NearbyFriendsResponse(success, error) : super(success, error);

  NearbyFriendsResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    if (json['body'] != null) {
      if (json['body']['users'] != null) {
        nearbyUsersList = <NearbyFriend>[];
        json['body']['users'].forEach((v) {
          nearbyUsersList.add(NearbyFriend.fromJson(v));
        });
      }

      if (json['body']['events'] != null) {
        nearbyEventsList = <PostModel>[];
        json['body']['events'].forEach((v) {
          nearbyEventsList.add(PostModel.fromJson(v));
        });
      }
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = nearbyUsersList.map((v) => v.toJson()).toList();
    return data;
  }
}
