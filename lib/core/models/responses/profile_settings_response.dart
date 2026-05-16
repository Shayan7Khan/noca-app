import 'base_responses/base_response.dart';

class SettingsResponseModel extends BaseResponse {
  final SettingsModel? body;

  SettingsResponseModel(super.success, super.error, {this.body});

  factory SettingsResponseModel.fromJson(Map<String, dynamic> json) {
    return SettingsResponseModel(
      json['success'] ?? false,
      json['error'],
      body: json['body'] != null ? SettingsModel.fromJson(json['body']) : null,
    );
  }
}

class SettingsModel {
  final SettingsCommonModel? distanceUnit;
  final SettingsCommonModel? messagePrivacy;
  final SettingsCommonModel? profileVisibility;
  final SettingsCommonModel? locationSetting;

  SettingsModel({
    this.distanceUnit,
    this.messagePrivacy,
    this.profileVisibility,
    this.locationSetting,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      distanceUnit: json['distanceUnit'] != null
          ? SettingsCommonModel.fromJson(json['distanceUnit'])
          : null,
      messagePrivacy: json['messagePrivacy'] != null
          ? SettingsCommonModel.fromJson(json['messagePrivacy'])
          : null,
      profileVisibility: json['profileVisibility'] != null
          ? SettingsCommonModel.fromJson(json['profileVisibility'])
          : null,
      locationSetting: json['locationSetting'] != null
          ? SettingsCommonModel.fromJson(json['locationSetting'])
          : null,
    );
  }
}

class SettingsCommonModel {
  final int id;
  final int fkUserId;
  String? unit; // Specific to distanceUnit
  bool? public; // Specific to privacy settings
  bool? friend; // Shared by privacy and location settings
  bool? friendOfFriend; // Shared by privacy and location settings
  DateTime createdAt;
  DateTime updatedAt;
  String? shortUnit;

  SettingsCommonModel({
    required this.id,
    required this.fkUserId,
    this.unit,
    this.shortUnit,
    this.public,
    this.friend,
    this.friendOfFriend,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SettingsCommonModel.fromJson(Map<String, dynamic> json) {
    return SettingsCommonModel(
      id: json['id'],
      fkUserId: json['fk_user_id'],
      unit: json['unit'],
      shortUnit: json['unit'] == "miles" ? "mi" : "km",
      public: json['public'],
      friend: json['friend'],
      friendOfFriend: json['friendOfFriend'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['unit'] = unit;
    data['public'] = public;
    data['friend'] = friend;
    data['friendOfFriend'] = friendOfFriend;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }

  factory SettingsCommonModel.dummyObject() {
    return SettingsCommonModel(
      id: 1,
      fkUserId: 1,
      unit: 'miles',
      public: true,
      friend: true,
      friendOfFriend: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
