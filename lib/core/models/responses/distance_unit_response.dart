import 'package:noca/core/models/responses/base_responses/base_response.dart';

class DistanceUnitResponse extends BaseResponse {
  DistanceUnits? distanceUnit;

  DistanceUnitResponse(super.success, super.error, this.distanceUnit);

  DistanceUnitResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    distanceUnit =
        json['body'] != null ? DistanceUnits.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (distanceUnit != null) {
      data['body'] = distanceUnit!.toJson();
    }
    return data;
  }
}

class DistanceUnits {
  int? id;
  int? fkUserId;
  String? unit;
  String? createdAt;
  String? updatedAt;

  DistanceUnits(
      {this.id, this.fkUserId, this.unit, this.createdAt, this.updatedAt});

  DistanceUnits.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    fkUserId = json['fk_user_id'] ?? 0;
    unit = json['unit'] ?? "Miles";
    createdAt = json['createdAt'] ?? '';
    updatedAt = json['updatedAt'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['unit'] = unit;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
