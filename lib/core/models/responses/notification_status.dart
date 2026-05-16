import 'package:noca/core/models/responses/base_responses/base_response.dart';

class NotificationStatusResponse extends BaseResponse {
  NotificationStatus? body;

  NotificationStatusResponse(success, error) : super(success, error);

  NotificationStatusResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body =
        json['body'] != null ? NotificationStatus.fromJson(json['body']) : null;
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

class NotificationStatus {
  int? id;
  int? fkUserId;
  bool? isNotificationOn;
  bool? isGeographicLocationOn;
  bool? isProfileVisibilityOn;
  ProfileRes? profileVisibility;
  MessageRes? messageRes;
  int? createdAt;
  int? updatedAt;
  String? deletedAt;

  NotificationStatus({
    this.id,
    this.fkUserId,
    this.isNotificationOn,
    this.isGeographicLocationOn,
    this.isProfileVisibilityOn,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.profileVisibility,
    this.messageRes,
  });

  NotificationStatus.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    isNotificationOn = json['is_notification_on'];
    isGeographicLocationOn = json['is_geographic_location_on'];
    isProfileVisibilityOn = json['is_profile_visibility_on'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    // profileVisibility = ProfileRes.fromJson(json['profile_visibility']);
    // messageRes = MessageRes.fromJson(json['message_received']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['is_notification_on'] = isNotificationOn;
    data['is_geographic_location_on'] = isGeographicLocationOn;
    data['is_profile_visibility_on'] = isProfileVisibilityOn;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['deletedAt'] = deletedAt;
    return data;
  }
}

class ProfileRes {
  bool? public;
  bool? fof;
  bool? friend;

  ProfileRes({this.public, this.fof, this.friend});

  ProfileRes.fromJson(Map<String, dynamic> json) {
    public = json['public'];
    fof = json['fof'];
    friend = json['friend'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['public'] = public;
    data['fof'] = fof;
    data['friend'] = friend;
    return data;
  }
}

class MessageRes {
  bool? public;
  bool? fof;
  bool? friend;

  MessageRes({this.public, this.fof, this.friend});

  MessageRes.fromJson(Map<String, dynamic> json) {
    public = json['public'];
    fof = json['fof'];
    friend = json['friend'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['public'] = public;
    data['fof'] = fof;
    data['friend'] = friend;
    return data;
  }
}
