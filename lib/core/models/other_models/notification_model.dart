import 'package:intl/intl.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/services/date_time_service.dart';

class NotificationModel {
  int? id;
  int? fkUserId;
  int? fkTargetId;
  String? title;
  String? content;
  String? notificationType;
  dynamic createdAt;
  dynamic updatedAt;
  User? source;
  dynamic timeAgo;
  int? chatId;
  String? message;

  NotificationModel(
      {this.id,
      this.fkUserId,
      this.fkTargetId,
      this.title,
      this.content,
      this.notificationType,
      this.createdAt,
      this.updatedAt,
      this.timeAgo,
      this.chatId,
      this.message,
      this.source});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkTargetId = json['fk_target_id'];
    title = json['title'];
    content = json['content'];
    notificationType = json['notification_type'];
    createdAt = DateFormat("dd MMM, yy hh:mm:ss a").format(
      DateTime.fromMillisecondsSinceEpoch(json['createdAt']! * 1000),
    );
    if (createdAt != null) {
      timeAgo = DateTimeService().timeAgoSinceDate(createdAt.toString());
    }
    updatedAt = json['updated_at'];
    source = json['source'] != null ? User.fromJson(json['source']) : null;
    chatId = json['chat_id'];
    message = json['message'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_target_id'] = fkTargetId;
    data['title'] = title;
    data['content'] = content;
    data['notification_type'] = notificationType;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (source != null) {
      data['source'] = source!.toJson();
    }
    data['chatId'] = chatId;
    data['message'] = message;
    return data;
  }
}
