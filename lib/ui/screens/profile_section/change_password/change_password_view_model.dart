import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/password_field_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/update_pwd_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

class ChangePasswordViewModel extends BaseViewModel {
  final log = CustomLogger(className: "ChangePasswordViewModel");
  final DatabaseService _dbService = locator<DatabaseService>();
  final currentPasswordCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final verifyPasswordCtrl = TextEditingController();
  bool fieldsChecked = false;
  bool cPasswordVisibility = true;
  bool nPasswordVisibility = true;
  FocusNode? myFocusNode = FocusNode();

  checkFields() {
    fieldsChecked = currentPasswordCtrl.text.isNotEmpty &&
            newPasswordCtrl.text.isNotEmpty &&
            verifyPasswordCtrl.text.isNotEmpty
        ? true
        : false;
    notifyListeners();
  }

  togglePasswordVisibility(PasswordType passwordType) {
    if (passwordType == PasswordType.currentPassword) {
      cPasswordVisibility = !cPasswordVisibility;
    } else {
      nPasswordVisibility = !nPasswordVisibility;
    }
    notifyListeners();
  }

  updatePassword(BuildContext context) async {
    myFocusNode!.unfocus();
    myFocusNode!.canRequestFocus = false;
    setState(ViewState.busy);
    try {
      final UpdatePasswordResponse response = await _dbService.updatePassword(
          currentPasswordCtrl.text.trim(), newPasswordCtrl.text.trim());
      if (response.success) {
        GoRouter.of(context).push("/responseDialog", extra: {
          "title": "Password changed",
          'subTitle':
              "Great news! Your password has been changed successfully.",
          'imageUrl': kSuccessPasswordImage,
          'buttonText': "Continue to account",
          'onPressed': () {
            GoRouter.of(context).pop();
            GoRouter.of(context).pop();
          },
          'isLottie': false
        });
      } else {
        GoRouter.of(context).push("/responseDialog", extra: {
          "title": "Update Failure",
          'subTitle': response.error,
          'imageUrl': kLottieFailure,
          'buttonText': "Ok",
          'onPressed': () {
            GoRouter.of(context).pop();
          },
          'isLottie': true,
        });
      }
      log.d(response);
    } catch (e) {
      log.e("Exception caught in ChangePasswordViewModel/changePassword");
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  @override
  void dispose() {
    if (myFocusNode != null) {
      myFocusNode?.dispose();
    }
    super.dispose();
  }
}
