import 'package:noca/core/models/responses/base_responses/base_response.dart';

class FeedBackResponse extends BaseResponse {
  Feedback? body;

  FeedBackResponse(super.success, super.error, this.body);

  FeedBackResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? Feedback.fromJson(json['body']) : null;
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

class Feedback {
  int? id;
  int? fkUserId;
  String? title;
  int? rating;
  int? updatedAt;
  int? createdAt;

  Feedback(
      {this.id,
      this.fkUserId,
      this.title,
      this.rating,
      this.updatedAt,
      this.createdAt});

  Feedback.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    title = json['title'];
    rating = json['rating'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['title'] = title;
    data['rating'] = rating;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    return data;
  }
}
