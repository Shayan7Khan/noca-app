import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class GenderResponse extends BaseResponse {
  Body? body;

  GenderResponse(success, error, {this.body}) : super(success, error);

  GenderResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    // ignore: unnecessary_new
    body = json['body'] != null ? new Body.fromJson(json['body']) : null;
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

class Body {
  List<Gender> genders = [];

  Body({required this.genders});

  Body.fromJson(Map<String, dynamic> json) {
    if (json['genders'] != null) {
      genders = <Gender>[];
      json['genders'].forEach((v) {
        genders.add(Gender.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['genders'] = genders.map((v) => v.toJson()).toList();
    return data;
  }
}
