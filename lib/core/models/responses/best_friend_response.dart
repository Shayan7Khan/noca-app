import 'package:noca/core/models/responses/base_responses/base_response.dart';

class BestFriendResponse extends BaseResponse {
  MyBestFriend? body;

  BestFriendResponse(
    success,
    error,
  ) : super(error, success);

  BestFriendResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? MyBestFriend.fromJson(json['body']) : null;
  }

  @override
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

class MyBestFriend {
  String? message;

  MyBestFriend({this.message});

  MyBestFriend.fromJson(Map<String, dynamic> json) {
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    return data;
  }
}
