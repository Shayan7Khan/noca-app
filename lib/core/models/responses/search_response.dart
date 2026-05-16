import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class SearchResponse extends BaseResponse {
  Search? search;

  SearchResponse(success, error, this.search) : super(success, error);

  SearchResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    search = json['body'] != null ? Search.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (search != null) {
      data['body'] = search!.toJson();
    }
    return data;
  }
}

class Search {
  List<Users> users = [];
  List<PostModel> posts = [];
  List<PostModel> events = [];

  Search(this.users, this.posts, this.events);

  Search.fromJson(Map<String, dynamic> json) {
    users = <Users>[];
    if (json['users'] != null) {
      json['users'].forEach((v) {
        users.add(Users.fromJson(v));
      });
    }
    posts = <PostModel>[];
    if (json['posts'] != null) {
      json['posts'].forEach((v) {
        posts.add(PostModel.fromJson(v));
      });
    }
    events = <PostModel>[];
    if (json['events'] != null) {
      json['events'].forEach((v) {
        events.add(PostModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['users'] = users.map((v) => v.toJson()).toList();
    data['posts'] = posts.map((v) => v.toJson()).toList();
    data['events'] = events.map((v) => v.toJson()).toList();
    return data;
  }
}

class Users {
  int? id;
  String? firstName;
  String? lastName;
  String? imageUrl;
  String? userName;
  String? requestSent;
  String? requestReceived;
  String? friends;
  String? isBestFriend;
  int? profileVisibilityPublic;
  int? profileVisibilityFriend;
  int? profileVisibilityFriendOfFriend;
  List<MutualFriendModel>? listOfMutualFriends;
  bool? friendOfFriend;

  Users(
      {this.id,
      this.firstName,
      this.lastName,
      this.userName,
      this.imageUrl,
      this.requestSent,
      this.requestReceived,
      this.friends,
      this.isBestFriend,
      this.profileVisibilityPublic,
      this.profileVisibilityFriend,
      this.profileVisibilityFriendOfFriend,
      this.listOfMutualFriends,
      this.friendOfFriend});

  Users.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    imageUrl = json['image_url'];
    userName = json['user_name'];
    requestSent = json['requestSent'];
    requestReceived = json['requestReceived'];
    friends = json['friends'];
    isBestFriend = json['isBestFriend'];
    profileVisibilityPublic = json['profileVisibility.public'];
    profileVisibilityFriend = json['profileVisibility.friend'];
    profileVisibilityFriendOfFriend = json['profileVisibility.friendOfFriend'];
    if (json['listOfMutualFriends'] != null) {
      listOfMutualFriends = <MutualFriendModel>[];
      json['listOfMutualFriends'].forEach((v) {
        listOfMutualFriends!.add(MutualFriendModel.fromJson(v));
      });
    }
    friendOfFriend = json['friendOfFriend'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['image_url'] = imageUrl;
    data['user_name'] = userName;
    data['requestSent'] = requestSent;
    data['requestReceived'] = requestReceived;
    data['friends'] = friends;
    data['isBestFriend'] = isBestFriend;
    data['profileVisibility.public'] = profileVisibilityPublic;
    data['profileVisibility.friend'] = profileVisibilityFriend;
    data['profileVisibility.friendOfFriend'] = profileVisibilityFriendOfFriend;
    if (listOfMutualFriends != null) {
      data['listOfMutualFriends'] =
          listOfMutualFriends!.map((v) => v.toJson()).toList();
    }
    data['friendOfFriend'] = friendOfFriend;
    return data;
  }
}
