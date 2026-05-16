import 'package:noca/core/models/responses/base_responses/base_response.dart';

class InterestUpdateResponse extends BaseResponse {
  UpdateInterest? body;

  InterestUpdateResponse(success, error) : super(success, error);

  InterestUpdateResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? UpdateInterest.fromJson(json['body']) : null;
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

class UpdateInterest {
  String? message;

  UpdateInterest({this.message});

  UpdateInterest.fromJson(Map<String, dynamic> json) {
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    return data;
  }
}
