import 'package:noca/core/models/responses/base_responses/base_response.dart';

class AuthResponse extends BaseResponse {
  String? accessToken;

  /// Default constructor
  AuthResponse(super.success, super.error, this.accessToken);

  /// Named Constructor
  AuthResponse.fromJson(json) : super.fromJson(json) {
    if (json['data'] != null) accessToken = json['data']['token'];
  }
}
