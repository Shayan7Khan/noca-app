import 'package:noca/core/models/other_models/approval_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class ApprovalResponse extends BaseResponse {
  Approval? approval;

  ApprovalResponse(super.success, super.error);

  ApprovalResponse.fromJson(json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    approval = json['body'] != null ? Approval.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (approval != null) {
      data['body'] = approval!.toJson();
    }
    return data;
  }
}
