import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/password_field_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/body/signup_body.dart';
import 'package:noca/core/models/responses/sign_up_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';

class SignUpViewModel extends BaseViewModel {
  //log
  final log = CustomLogger(className: 'SignUpViewModel');

  //services
  final AuthService _authService = locator<AuthService>();
  AuthService get authService => _authService;

  //controllers
  TextEditingController firstNameCtrl = TextEditingController();
  TextEditingController lastNameCtrl = TextEditingController();
  TextEditingController userNameCtrl = TextEditingController();
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController passwordCtrl = TextEditingController();
  TextEditingController mobileCtrl = TextEditingController();
  TextEditingController confirmPassCtrl = TextEditingController();

  //password visible
  bool isPasswordTextVisible = true;
  bool isConfirmPassTextVisible = true;

  //form key
  final _formKey = GlobalKey<FormState>();
  GlobalKey<FormState> get formKey => _formKey;

  ///node
  FocusNode countryCodeFocusNode = FocusNode();
  FocusNode phoneFocusNode = FocusNode();

  ///string
  String localCountryCode = "";

  ///bool
  bool allFieldsChecked = false;
  bool checkBoxValue = false;

  ///obj
  late SignUpRes signupResponse;
  late BuildContext context;

  ///constructor
  SignUpViewModel(this.context) {
    localCountryCode = authService.countryCode;
  }

  onCheckBoxChanged(bool? value) {
    checkBoxValue = value ?? false;
    notifyListeners();
  }

  void togglePasswordVisibility(PasswordType passwordType) {
    passwordType == PasswordType.password
        ? isPasswordTextVisible = !isPasswordTextVisible
        : isConfirmPassTextVisible = !isConfirmPassTextVisible;
    notifyListeners();
  }

  void requestSignUp() async {
    try {
      setState(ViewState.busy);
      signupResponse = await _authService
          .signupWithEmailAndPassword(_authService.signUpBody);
      if (signupResponse.success ?? false) {
        handleSignupResponse();
        authService.signUpBody = SignUpBody();
        //clear controllers data
        clearControllers();
      } else {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "Authentication error",
          "subTitle": signupResponse.error,
          "icon": "$kLoginUrl/incorrect_credentials.png",
          "okButtonText": "Ok",
          "cancelButtonText": "No",
          "isIncludeCancelButton": false,
          "onPressed": () {
            // GoRouter.of(context).pop();
          }
        });
      }
    } catch (e, stackTrace) {
      log.e('@SignUpViewModel/requestSignUp Exceptions : $e');
      log.e(stackTrace);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  clearControllers() {
    firstNameCtrl.clear();
    lastNameCtrl.clear();
    userNameCtrl.clear();
    emailCtrl.clear();
    passwordCtrl.clear();
    mobileCtrl.clear();
    confirmPassCtrl.clear();
  }

  void handleSignupResponse() {
    signupResponse.success.isTrue && signupResponse.body != null
        ? goToOtpScreen(
            signupResponse.body!.id.validateNull,
            signupResponse.body!.mobile.validateNull,
          )
        : showErrorDialog();
  }

  void goToOtpScreen(int id, String mobile) {
    GoRouter.of(context).push(AppRoutes.otpPath, extra: {
      "id": id,
      "phone": mobile,
      'isPhoneUpdate': false,
      'phone_id': 0,
    });
    // Get.to(OtpView(id: id, phone: mobile), transition: Transition.leftToRight);
  }

  void showErrorDialog() {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': 'Auth Error',
      'subTitle': signupResponse.error,
      'imageUrl': kLottieFailure,
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': true
    });
  }

  void checkingTextFields() {
    bool allFieldsNotEmpty = firstNameCtrl.text.isNotEmpty &&
        lastNameCtrl.text.isNotEmpty &&
        emailCtrl.text.isNotEmpty &&
        mobileCtrl.text.isNotEmpty &&
        passwordCtrl.text.isNotEmpty &&
        confirmPassCtrl.text.isNotEmpty;

    allFieldsChecked = allFieldsNotEmpty;

    notifyListeners();
  }
}
