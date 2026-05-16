import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:noca/core/enums/input_field.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/body/reset_password_body.dart';
import 'package:noca/core/models/responses/auth_response.dart';
import 'package:noca/core/models/responses/reset_password_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class ForgotPasswordViewModel extends BaseViewModel {
  final AuthService _authService = locator<AuthService>();
  // final DatabaseService _dbService = locator<DatabaseService>();
  ResetPasswordBody resetPasswordBody = ResetPasswordBody();
  late AuthResponse response;
  Logger log = CustomLogger(className: 'Forgot Password View Model');
  // SignUpBody signUpBody = SignUpBody();
  AuthService get authService => _authService;
  String? type;
  TextEditingController phoneController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool userNotExist = false;
// T0d0: rename the below two variables to make them noun e.g emailSelected
  Field field = Field.number;
  late BuildContext context;

  ForgotPasswordViewModel(this.context) {
    setPhoneAndEmail();
  }

//T0d0: Rename the below function to make it camelCase
  setPhoneAndEmail() {
    ///
    resetPasswordBody.completePhone = authService.signUpBody.completePhone;
    resetPasswordBody.email = authService.signUpBody.email;
    resetPasswordBody.phone = authService.signUpBody.mobile;
    resetPasswordBody.countryCode = authService.signUpBody.countryCode;
    phoneController.text = authService.signUpBody.mobile.validateNull;
    notifyListeners();
  }

  toggleFields(Field field) {
    this.field = field;
    notifyListeners();
  }

  ///request reset
  void resetPassword() async {
    resetPasswordBody.type = 'mobile';
    setState(ViewState.busy);
    userNotExist = false;
    try {
      ResetPasswordRes response =
          await _authService.resetPassword(resetPasswordBody);
      if (!response.success) {
        userNotExist = true;
        // showDialog(
        //     context: context,
        //     builder: (context) => AuthDialog(
        //         title: 'Title', message: '${response.error}', onTap: () {}));
      } else {
        GoRouter.of(context)
            .go(AppRoutes.otpForgotPath, extra: {"id": response.body?.userId});
        // Get.offAll(OtpVerificationView(id: response.body?.userId),
        // transition: Transition.leftToRight);
      }
    } catch (s) {
      userNotExist = true;
      log.e('@ForgotPasswordViewModel resetPassword exception');
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  //set type
  setType() {
    resetPasswordBody.type = field == Field.email ? 'email' : 'mobile';
    notifyListeners();
  }

  void handleSubmit() async {
    log.d("clicked");
    if (resetPasswordBody.phone.isNotEmpty) {
      if (formKey.currentState!.validate()) {
        formKey.currentState!.save();
        resetPassword();
      }
    }
  }

  void updateCountryCode(Country code) {
    resetPasswordBody.countryCode = "+${code.dialCode}";
    authService.signUpBody.countryCode = "+${code.dialCode}";
    notifyListeners();
  }

  void updatePhoneNumber(PhoneNumber phone) {
    resetPasswordBody.phone = phone.number;
    authService.signUpBody.mobile = phone.number;
    resetPasswordBody.completePhone = phone.completeNumber;
    authService.signUpBody.countryCode = phone.countryCode;
    authService.signUpBody.completePhone = phone.completeNumber;
    notifyListeners();
  }
}
