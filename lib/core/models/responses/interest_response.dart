import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class InterestResponse extends BaseResponse {
  List<InterestModel> interestList = [];
  InterestResponse(success, error) : super(success, error);
  InterestResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    if (json['body'] != null) {
      interestList = <InterestModel>[];
      json['body'].forEach((v) {
        interestList.add(InterestModel.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['body'] = interestList.map((v) => v.toJson()).toList();
    return data;
  }
}
