import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/body/signup_body.dart';
import 'package:noca/core/models/responses/apple_login_response.dart';
import 'package:noca/core/models/responses/login_google_response.dart';
import 'package:noca/core/models/responses/login_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';

class LoginViewModel extends BaseViewModel {
  //T0d0: instead of logger use CustomLogger
  //T0d0: make the variables private if they are not used anywhere else

  final _log = CustomLogger(className: "LoginViewModel");
  final authService = locator<AuthService>();
  late LoginResponse loginResponse = LoginResponse(true, '');
  GoogleLoginResponse? googleLoginResponse;

  ///
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  ////
  FocusNode passwordFocusNode = FocusNode();
  FocusNode phoneFocusNode = FocusNode();

  ///
  bool _passwordVisibility = true;
  bool get passwordVisibility => _passwordVisibility;
  bool _isRememberMe = false;
  bool isLoadingLogin = false;

  String currentCountryIsoCode = "";
  late GoogleLoginResponse response;
  late BuildContext context;
  String errorMessage = '';

  LoginViewModel(this.context) {
    print('🔍 LoginViewModel - Constructor called');
    currentCountryIsoCode = authService.countryCode;
    print('🔍 LoginViewModel - Constructor completed');
  }

  void togglePasswordVisibility() {
    _passwordVisibility = !_passwordVisibility;
    notifyListeners();
  }

  ///request login
  void requestLogin() async {
    _cancelTextFieldFocus();
    setState(ViewState.busy);
    _log.d("request Login");
    try {
      loginResponse =
          await authService.loginWithPhoneAndPassword(authService.signUpBody);
      _log.d("request Response: $loginResponse");
      setState(ViewState.idle);
      if (loginResponse.success) {
        _log.d("request success: ${loginResponse.success}");
        authService.signUpBody = SignUpBody();
        _chooseRoute(
            mobile: loginResponse.body!.mobile.validateNull,
            isPhonVerified: loginResponse.body!.phoneVerifiedAt ?? false,
            id: loginResponse.body!.id.validateNull);
      } else {
        _log.d("request error: ${loginResponse.error}");
        errorMessage =
            loginResponse.error ?? 'An error occurred. Please try again.';
        notifyListeners();
      }
    } catch (e, s) {
      _log.e('@LoginViewModel requestLogin Exceptions : $e');
      _log.e(s);
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  _errorDialog(String error) {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': 'Error',
      'subTitle': error,
      'imageUrl': kLottieFailure,
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': true
    });
  }

  void _cancelTextFieldFocus() {
    passwordFocusNode.unfocus();
    passwordFocusNode.canRequestFocus = false;
    phoneFocusNode.unfocus();
    phoneFocusNode.canRequestFocus = false;
    notifyListeners();
  }

  ///login google
  void loginWithGoogle() async {
    try {
      setState(ViewState.busy);
      googleLoginResponse = await authService.loginWithGoogle();
      if (googleLoginResponse != null) {
        if (googleLoginResponse!.success) {
          Users user = googleLoginResponse!.body!;
          _log.w(user.id);

          ///route
          _chooseRoute(
              mobile: user.mobile.validateNull,
              isPhonVerified: user.phoneVerfiedAt ?? false,
              id: user.id);
        } else {
          _errorDialog(googleLoginResponse!.error.validateNull);
        }
        _log.d(googleLoginResponse?.toJson());
      }
    } catch (e, s) {
      _log.e("exception loginWithGoogle $e");
      _log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  ///login apple
  void loginWithApple() async {
    try {
      setState(ViewState.busy);
      final AppleLoginResponse response = await authService.loginWithApple();
      response.success && response.body != null
          ? _chooseRoute(
              mobile: response.body!.mobile.validateNull,
              isPhonVerified: response.body!.phoneVerfiedAt.isTrue,
              id: response.body!.id.validateNull)
          : _errorDialog(response.error.validateNull);

      // _log.d(response);
    } catch (e) {
      _log.e("exception loginWithGoogle $e");
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  ///check for route where to go
  _chooseRoute(
      {required String mobile, required bool isPhonVerified, required int id}) {
    if (mobile.isEmpty) {
      //print(id);
      GoRouter.of(context).go(AppRoutes.regPhonePath, extra: {"userId": id});
      // Get.offAll(() => RegisterPhoneView(userId: id));
    } else if (isPhonVerified == false) {
      GoRouter.of(context).go(AppRoutes.otpPath, extra: {
        "phone": mobile,
        "id": id,
        'isPhoneUpdate': false,
        'phone_id': 0,
      });
      // Get.offAll(() => OtpView(phone: mobile, id: id));
    } else if (mobile.isNotEmpty && isPhonVerified) {
      GoRouter.of(context).go(AppRoutes.feedPath);
      // Get.offAll(() => const RootView());
    }
  }

  toggleIsRememberMe() {
    _isRememberMe = !_isRememberMe;
    notifyListeners();
  }

  @override
  void dispose() {
    phoneFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  String excludeNonNumericCharacters(String inputString) {
    String outputString = "";
    for (int i = 0; i < inputString.length; i++) {
      if (isNumeric(inputString[i])) {
        outputString += inputString[i];
      }
    }
    return outputString;
  }

  bool isNumeric(String? s) {
    if (s == null) {
      return false;
    }
    return double.tryParse(s) != null;
  }
}
