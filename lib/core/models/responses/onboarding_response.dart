import 'package:noca/core/models/other_models/onboarding_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class OnboardingResponse extends BaseResponse {
  late List<Onboarding> onboardingsList = [];

  /// Default constructor
  OnboardingResponse(success, error) : super(success, error);

  /// Named Constructor
  OnboardingResponse.fromJson(json) : super.fromJson(json) {
    if (json['body'] != null) {
      json['body']?['boarding']?.forEach((onboardingJson) {
        onboardingsList.add(Onboarding.fromJson(onboardingJson));
      });
    }
  }
}
