class EventPreferencesResponse {
  final bool success;
  final String? error;
  final EventPreferencesBody? body;

  EventPreferencesResponse({
    required this.success,
    this.error,
    this.body,
  });

  factory EventPreferencesResponse.fromJson(Map<String, dynamic> json) {
    try {
      return EventPreferencesResponse(
        success: json['success'] ?? false,
        error: json['error'],
        body: json['body'] != null
            ? EventPreferencesBody.fromJson(json['body'])
            : null,
      );
    } catch (e) {
      // Return a default object if parsing fails
      return EventPreferencesResponse(
        success: json['success'] ?? false,
        error: json['error']?.toString(),
        body: null,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'body': body?.toJson(),
    };
  }
}

class EventPreferencesBody {
  final List<EventPreference>? preferences;
  final int? totalCount;
  final String? message;

  EventPreferencesBody({
    this.preferences,
    this.totalCount,
    this.message,
  });

  factory EventPreferencesBody.fromJson(Map<String, dynamic> json) {
    try {
      return EventPreferencesBody(
        preferences: json['preferences'] != null
            ? List<EventPreference>.from(
                json['preferences'].map((x) => EventPreference.fromJson(x)))
            : null,
        totalCount: json['totalCount'] is int
            ? json['totalCount']
            : int.tryParse(json['totalCount']?.toString() ?? ''),
        message: json['message'],
      );
    } catch (e) {
      // Return a default object if parsing fails
      return EventPreferencesBody(
        preferences: null,
        totalCount: null,
        message: json['message']?.toString(),
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'preferences': preferences?.map((x) => x.toJson()).toList(),
      'totalCount': totalCount,
      'message': message,
    };
  }
}

class EventPreferencesData {
  final List<EventPreference>? preferences;
  final int? totalCount;

  EventPreferencesData({
    this.preferences,
    this.totalCount,
  });

  factory EventPreferencesData.fromJson(Map<String, dynamic> json) {
    return EventPreferencesData(
      preferences: json['preferences'] != null
          ? List<EventPreference>.from(
              json['preferences'].map((x) => EventPreference.fromJson(x)))
          : null,
      totalCount: json['totalCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'preferences': preferences?.map((x) => x.toJson()).toList(),
      'totalCount': totalCount,
    };
  }
}

class EventPreference {
  final int? id;
  final int? eventId;
  final String? eventTitle;
  final String? eventDescription;
  final String? eventImage;
  final String? preferenceType; // 'not_interested', 'interested', etc.
  final String? reason;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  EventPreference({
    this.id,
    this.eventId,
    this.eventTitle,
    this.eventDescription,
    this.eventImage,
    this.preferenceType,
    this.reason,
    this.createdAt,
    this.updatedAt,
  });

  factory EventPreference.fromJson(Map<String, dynamic> json) {
    return EventPreference(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      eventId: json['eventId'] is int
          ? json['eventId']
          : int.tryParse(json['eventId']?.toString() ?? ''),
      eventTitle: json['eventTitle'],
      eventDescription: json['eventDescription'],
      eventImage: json['eventImage'],
      preferenceType: json['preferenceType'],
      reason: json['reason'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'eventDescription': eventDescription,
      'eventImage': eventImage,
      'preferenceType': preferenceType,
      'reason': reason,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class MarkEventNotInterestedRequest {
  final String reason;

  MarkEventNotInterestedRequest({
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'reason': reason,
    };
  }
}

class MarkEventNotInterestedResponse {
  final bool success;
  final String? error;
  final MarkEventNotInterestedBody? body;

  MarkEventNotInterestedResponse({
    required this.success,
    this.error,
    this.body,
  });

  factory MarkEventNotInterestedResponse.fromJson(Map<String, dynamic> json) {
    try {
      return MarkEventNotInterestedResponse(
        success: json['success'] ?? false,
        error: json['error'],
        body: json['body'] != null
            ? MarkEventNotInterestedBody.fromJson(json['body'])
            : null,
      );
    } catch (e) {
      // Return a default object if parsing fails
      return MarkEventNotInterestedResponse(
        success: json['success'] ?? false,
        error: json['error']?.toString(),
        body: null,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'body': body?.toJson(),
    };
  }
}

class MarkEventNotInterestedBody {
  final String? message;
  final EventPreferenceData? preference;
  final bool? created;

  MarkEventNotInterestedBody({
    this.message,
    this.preference,
    this.created,
  });

  factory MarkEventNotInterestedBody.fromJson(Map<String, dynamic> json) {
    try {
      return MarkEventNotInterestedBody(
        message: json['message'],
        preference: json['preference'] != null
            ? EventPreferenceData.fromJson(json['preference'])
            : null,
        created: json['created'],
      );
    } catch (e) {
      // Return a default object if parsing fails
      return MarkEventNotInterestedBody(
        message: json['message']?.toString(),
        preference: null,
        created: json['created'],
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'preference': preference?.toJson(),
      'created': created,
    };
  }
}

class EventPreferenceData {
  final int? id;
  final int? fkUserId;
  final int? fkPostId;
  final String? preferenceType;
  final String? reason;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  EventPreferenceData({
    this.id,
    this.fkUserId,
    this.fkPostId,
    this.preferenceType,
    this.reason,
    this.createdAt,
    this.updatedAt,
  });

  factory EventPreferenceData.fromJson(Map<String, dynamic> json) {
    try {
      return EventPreferenceData(
        id: json['id'] is int
            ? json['id']
            : int.tryParse(json['id']?.toString() ?? ''),
        fkUserId: json['fk_user_id'] is int
            ? json['fk_user_id']
            : int.tryParse(json['fk_user_id']?.toString() ?? ''),
        fkPostId: json['fk_post_id'] is int
            ? json['fk_post_id']
            : int.tryParse(json['fk_post_id']?.toString() ?? ''),
        preferenceType: json['preference_type'],
        reason: json['reason'],
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'])
            : null,
      );
    } catch (e) {
      // Return a default object if parsing fails
      return EventPreferenceData(
        id: null,
        fkUserId: null,
        fkPostId: null,
        preferenceType: json['preference_type']?.toString(),
        reason: json['reason']?.toString(),
        createdAt: null,
        updatedAt: null,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fk_user_id': fkUserId,
      'post_id': fkPostId,
      'preference_type': preferenceType,
      'reason': reason,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
