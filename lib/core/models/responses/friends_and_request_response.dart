//T0d0: Fix linter issues (camelCase and spellings)

import 'package:noca/core/models/other_models/friends_and_requests_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class FriendsResponse extends BaseResponse {
  FriendAndRequests? friendsAndRequests;
  FriendsResponse(super.success, super.error, this.friendsAndRequests);
  FriendsResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    friendsAndRequests =
        json['body'] != null ? FriendAndRequests.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (friendsAndRequests != null) {
      data['body'] = friendsAndRequests?.toJson();
    }
    return data;
  }
}
