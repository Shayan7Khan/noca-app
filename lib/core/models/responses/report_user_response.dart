import 'package:noca/core/models/responses/base_responses/base_response.dart';

class ReportResponse extends BaseResponse {
  Report? body;

  ReportResponse(
    success,
    error,
  ) : super(success, error);

  ReportResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? Report.fromJson(json['body']) : null;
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

class Report {
  int? id;
  int? fkUserId;
  int? fkReportedUserId;
  int? updatedAt;
  int? createdAt;

  Report(
      {this.id,
      this.fkUserId,
      this.fkReportedUserId,
      this.updatedAt,
      this.createdAt});

  Report.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkReportedUserId = json['fk_reported_user_id'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_reported_user_id'] = fkReportedUserId;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    return data;
  }
}
