import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/otp_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class OtpVerificationViewModel extends BaseViewModel {
  ///log
  Logger log = CustomLogger(className: 'otp view model');

  ///services
  AuthService get authService => _authService;
  final AuthService _authService = locator<AuthService>();
  final DatabaseService _dbService = locator<DatabaseService>();

  ///int
  int counter = 59;

  ///string
  String? otpCode;

  ///timer
  Timer? timer;
  late BuildContext context;

  bool invalidOtp = false;

  ///constructor
  OtpVerificationViewModel(this.context) {
    startCountDown();
  }

  void startCountDown() {
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (counter > 0) {
          counter--;
          notifyListeners();
          if (counter == 0) {
            timer.cancel();
            notifyListeners();
          }
        }
      },
    );
  }

  void resetCounter() {
    counter = 59;
    startCountDown();
    notifyListeners();
  }

  Future<void> verifyOtp(String id) async {
    invalidOtp = false;
    if (otpCode == null) return;
    setState(ViewState.busy);
    try {
      final response = await _authService.verifyOtp(
          otpCode ?? "", OtpType.verifyResetPassword,
          id: int.parse(id));
      if (!(response.success ?? false)) {
        invalidOtp = true;
      } else {
        GoRouter.of(context)
            .go(AppRoutes.newPasswordPath, extra: {"userId": int.parse(id)});
      }
    } catch (e, s) {
      invalidOtp = true;
      log.e('@OtpForgotViewModel verifyOtp exception $e');
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> resendOtp() async {
    try {
      BaseResponse response = await _dbService.reSendOtp(
          _authService.signUpBody.completePhone.validateNull.toString(),
          'mobile');
      if (!response.success) {
        showDialog(
            context: context,
            builder: (context) => AuthDialog(
                title: 'Title', message: response.error ?? "", onTap: () {}));
      }
    } catch (e, s) {
      log.e('@OtpForgotViewModel resendOtp exception @e');
      log.e(s);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (timer != null) timer?.cancel();
    super.dispose();
  }
}
