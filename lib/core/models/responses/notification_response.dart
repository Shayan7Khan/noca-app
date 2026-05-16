import 'package:noca/core/models/other_models/notification_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class NotificationResponse extends BaseResponse {
  List<NotificationModel>? notification;

  NotificationResponse(success, error) : super(success, error);

  NotificationResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    if (json['body'] != null) {
      notification = <NotificationModel>[];
      json['body'].forEach((v) {
        notification!.add(NotificationModel.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (notification != null) {
      data['body'] = notification!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
