import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/otp_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';
import 'package:noca/core/models/responses/otp_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';

class OtpViewModel extends BaseViewModel {
  Logger log = CustomLogger(className: 'Otp view Model');
  final DatabaseService _dbService = locator<DatabaseService>();
  final AuthService _authService = locator<AuthService>();
  TextEditingController otpController = TextEditingController();
  FocusNode focusNode = FocusNode();

  String? mobileNumber;
  bool isPhoneUpdated = false;
  int? phoneId;
  int time = 59;
  String? pin;
  Timer? timer;
  int? signUpId;
  late BuildContext context;
  bool invalidOtp = false;

  ///constructor
  OtpViewModel(this.mobileNumber, this.signUpId, this.isPhoneUpdated,
      this.phoneId, this.context) {
    initialize();
  }

  void initialize() {
    logParams();
    focusField();
    startTimer();
  }

  void logParams() {
    log.w(signUpId);
    log.w(mobileNumber);
    log.d("phone update ======> $isPhoneUpdated");
  }

  void focusField() {
    focusNode.canRequestFocus = true;
    focusNode.requestFocus();
    notifyListeners();
  }

  void onPinChanged(pin) {
    this.pin = pin;
    notifyListeners();
  }

  void startTimer() {
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        time--;
        notifyListeners();
        if (time == 0) {
          timer.cancel();
        }
      },
    );
  }

  void resetTimer() {
    time = 59;
    startTimer();
    notifyListeners();
  }

  ///verify otp
  void verifyOtp() async {
    invalidOtp = false;
    log.w("@verify");
    log.w(isPhoneUpdated);
    if (isPinEmpty()) return;
    setState(ViewState.busy);
    try {
      final VerifyOtpResponse response = await _authService.verifyOtp(
        isPhoneUpdate: isPhoneUpdated,
        pin.validateNull,
        OtpType.verifySignup,
        id: signUpId,
        phoneId: phoneId,
      );
      if (response.success ?? false) {
        routeToNextScreen();
      } else {
        invalidOtp = true;
        // getErrorDialog(response.error.validateNull);
      }
    } catch (e, s) {
      invalidOtp = true;
      log.e('@OtpViewModel verify Otp Exceptions : $e');
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  void getErrorDialog(msg) {
    otpController.clear();

    showDialog(
        context: context,
        builder: (context) => AuthDialog(
              title: 'Error',
              message: msg,
              onTap: () {},
            ));
  }

  void routeToNextScreen() {
    if (isPhoneUpdated) {
      GoRouter.of(context).go(AppRoutes.profilePath);
      // Get.offAll(const RootView(index: 4));
    } else {
      GoRouter.of(context).go(AppRoutes.userInfoPath);
      // Get.offAll(const UserInformationView(),
      //     transition: Transition.rightToLeft);
    }
  }

  bool isPinEmpty() {
    if (pin == null) {
      getOtpDialog();
      return true;
    } else {
      return false;
    }
  }

  void getOtpDialog() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Error"),
              content: const Text("Please enter otp"),
              actions: [
                TextButton(
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.all(kCoralColor),
                  ),
                  onPressed: () => GoRouter.of(context).pop(),
                  child: const Text("Ok"),
                ),
              ],
            ));
  }

  void resendOtp() async {
    resetTimer();
    try {
      setState(ViewState.busy);
      final BaseResponse response = await _dbService.sendOtp(
          signUpId.validateNull, mobileNumber.validateNull);
      if (!response.success) {
        showDialog(
            context: context,
            builder: (context) => AuthDialog(
                  title: 'Error',
                  message: response.error.validateNull,
                  onTap: () {},
                ));
      } else {
        // showDialog(context: context, builder: (context) => AuthDialog(
        //   title: 'Error',
        //   message: "Successfully resend otp",
        //   onTap: () {},
        // ));
      }
    } catch (e, s) {
      log.e('@OtpViewModel resend Otp Exceptions : $e');
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  @override
  void dispose() {
    timer?.cancel();
    focusNode.dispose();
    super.dispose();
  }
}
