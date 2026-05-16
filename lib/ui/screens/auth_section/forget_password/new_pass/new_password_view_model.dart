import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/enums/password_field_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/body/reset_password_body.dart';
import 'package:noca/core/models/responses/auth_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';

class NewPasswordViewModel extends BaseViewModel {
  late AuthResponse _authResponse;

  final AuthService _authService = locator<AuthService>();
  bool passwordVisibility = true;
  bool confirmPasswordVisibility = true;
  final formKey = GlobalKey<FormState>();
  ResetPasswordBody resetPasswordBody = ResetPasswordBody();
  final _log = CustomLogger(className: 'NewPaswordViewModel');
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  late BuildContext context;
  NewPasswordViewModel(this.context);

  ///
  togglePasswordVisibility(
      //T0d0: rename 'no' to a better name with better context
      PasswordType password) {
    setState(ViewState.busy);
    if (password == PasswordType.confirmPassword) {
      confirmPasswordVisibility = !confirmPasswordVisibility;
    } else {
      passwordVisibility = !passwordVisibility;
    }
    setState(ViewState.idle);
    notifyListeners();
  }

// T0d0: rename [newPassword] to a verb as it's a function
  requestChangePassword(userId) async {
    setState(ViewState.busy);
    try {
      resetPasswordBody.userId = userId;
      _authResponse = await _authService.newPassword(resetPasswordBody);
      if (!_authResponse.success) {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "New password required",
          "subTitle": _authResponse.error ?? "",
          "icon": "$kFriendsUrl/warning1.png",
          "okButtonText": "Ok",
          "isIncludeCancelButton": false,
          // "cancelButtonText": "No",
          "normalPadding": true,
          "onPressed": () async {
            GoRouter.of(context).pop();
          }
        });
      } else {
        getSuccessDialog();
      }
    } catch (e, s) {
      _log.e('@NewPasswordViewModel newPassword exception $e');
      _log.e(s);
    }
    setState(ViewState.idle);
  }

  getSuccessDialog() {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': kPasswordChanged,
      'subTitle': kPasswordSuccess,
      'imageUrl': kSuccessPasswordImage,
      'buttonText': kContinueToAccount,
      'onPressed': () {
        GoRouter.of(context).go(AppRoutes.loginPath);
      },
      'isLottie': false
    });
  }
}
