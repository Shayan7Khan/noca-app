import 'package:noca/core/models/other_models/nearby_friends_model.dart';

class PostResponseList {
  bool? success;
  String? error;
  Body? body;

  PostResponseList({this.success, this.error, this.body});

  PostResponseList.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? Body.fromJson(json['body']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = body!.toJson();
    }
    return data;
  }
}

class Body {
  int? postResponse;
  List<Responses>? responses;

  Body({this.postResponse, this.responses});

  Body.fromJson(Map<String, dynamic> json) {
    postResponse = json['postResponse'];
    if (json['responses'] != null) {
      responses = <Responses>[];
      json['responses'].forEach((v) {
        responses!.add(Responses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['postResponse'] = postResponse;
    if (responses != null) {
      data['responses'] = responses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Responses {
  int? id;
  int? fkUserId;
  int? fkPostId;
  int? createdAt;
  int? updatedAt;
  User? user;
  List<ListOfMutualFriends>? listOfMutualFriends;

  Responses(
      {this.id,
      this.fkUserId,
      this.fkPostId,
      this.createdAt,
      this.updatedAt,
      this.user,
      this.listOfMutualFriends});

  Responses.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkPostId = json['fk_post_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    listOfMutualFriends = <ListOfMutualFriends>[];
    if (json['listOfMutualFriends'] != null) {
      json['listOfMutualFriends'].forEach((v) {
        listOfMutualFriends!.add(ListOfMutualFriends.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_post_id'] = fkPostId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    if (listOfMutualFriends != null) {
      data['listOfMutualFriends'] =
          listOfMutualFriends!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class User {
  int? id;
  dynamic appleUserId;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  String? imageUrl;
  bool? phoneVerfied;
  bool? userInfoAdded;
  bool? userInterestAdded;
  bool? isOnline;
  bool? isSocialAuth;
  String? gender;
  int? createdAt;
  String? updatedAt;

  User(
      {this.id,
      this.appleUserId,
      this.firstName,
      this.lastName,
      this.email,
      this.mobile,
      this.imageUrl,
      this.phoneVerfied,
      this.userInfoAdded,
      this.userInterestAdded,
      this.isOnline,
      this.isSocialAuth,
      this.gender,
      this.createdAt,
      this.updatedAt});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    appleUserId = json['apple_user_id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    mobile = json['mobile'];
    imageUrl = json['image_url'];
    phoneVerfied = json['phone_verfied'];
    userInfoAdded = json['user_info_added'];
    userInterestAdded = json['user_interest_added'];
    isOnline = json['is_online'];
    isSocialAuth = json['is_social_auth'];
    gender = json['gender'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  User.dummyUser() {
    id = 0;
    firstName = "";
    lastName = "";
    email = "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['apple_user_id'] = appleUserId;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['mobile'] = mobile;
    data['image_url'] = imageUrl;
    data['phone_verfied'] = phoneVerfied;
    data['user_info_added'] = userInfoAdded;
    data['user_interest_added'] = userInterestAdded;
    data['is_online'] = isOnline;
    data['is_social_auth'] = isSocialAuth;
    data['gender'] = gender;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
