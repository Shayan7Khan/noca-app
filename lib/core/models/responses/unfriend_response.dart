import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UnfriendResponse extends BaseResponse {
  String? body;

  UnfriendResponse(success, error) : super(success, error);

  UnfriendResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'];
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = body;
    return data;
  }
}
