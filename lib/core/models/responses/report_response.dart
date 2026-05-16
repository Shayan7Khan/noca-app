import 'package:noca/core/models/other_models/report_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class ReportResponse extends BaseResponse {
  Report? report;

  ReportResponse(success, error) : super(success, error);

  ReportResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    report = json['body'] != null ? Report.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (report != null) {
      data['body'] = report!.toJson();
    }
    return data;
  }
}
