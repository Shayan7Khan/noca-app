import 'friends_model.dart';
import 'friends_request_model.dart';

class FriendAndRequests {
  List<FriendsModel>? friendsList;
  List<FriendRequest>? friendRequest;

  FriendAndRequests({this.friendsList, this.friendRequest});

  FriendAndRequests.fromJson(Map<String, dynamic> json) {
    if (json['frindsList'] != null) {
      friendsList = <FriendsModel>[];
      json['frindsList'].forEach((v) {
        friendsList!.add(FriendsModel.fromJson(v));
      });
    }
    if (json['friendRequest'] != null) {
      friendRequest = <FriendRequest>[];
      json['friendRequest'].forEach((v) {
        friendRequest!.add(FriendRequest.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (friendsList != null) {
      data['frindsList'] = friendsList?.map((v) => v.toJson()).toList();
    }
    if (friendRequest != null) {
      data['friendRequest'] = friendRequest?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
