import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/register_phone.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

class RegisterPhoneViewModel extends BaseViewModel {
  ///log
  final _log = CustomLogger(className: "RegisterPhoneViewModel");

  ///ctrl
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController countryCodeCtrl = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController userNameCtrl = TextEditingController();

  ///services
  final authService = locator<AuthService>();
  final _dbService = locator<DatabaseService>();

  ///key
  final formKey = GlobalKey<FormState>();

  ///node
  final codeFocusNode = FocusNode();
  final mobileFocusNode = FocusNode();

  ///string
  String currentCountryIsoCode = "";

  ///int
  late int myId;
  late BuildContext context;

  ///constructor
  RegisterPhoneViewModel(this.myId, this.context) {
    initialize();
  }

  ///initialize
  void initialize() {
    currentCountryIsoCode = authService.countryCode;
    codeFocusNode.requestFocus();
    codeFocusNode.canRequestFocus = true;
    notifyListeners();
  }

  ///add focus listener
  void focusListener() {
    codeFocusNode.addListener(() {
      _log.d("focus");
      if (countryCodeCtrl.text.length == 3) {
        codeFocusNode.canRequestFocus = false;
        codeFocusNode.dispose();

        mobileFocusNode.canRequestFocus = true;
        mobileFocusNode.requestFocus();
      }
    });
  }

  ///register phone
  Future<void> registerPhone() async {
    try {
      setState(ViewState.busy);

      RegisterPhoneResponse response = await _dbService.registerPhone(
          myId, phoneCtrl.text, userNameCtrl.text);
      _log.w(response.toJson());

      if (response.success) {
        GoRouter.of(context).go(AppRoutes.otpPath, extra: {
          "phone": phoneCtrl.text,
          "id": myId,
          "isPhoneUpdate": false,
          'phone_id': 0,
        });
        // Get.offAll(OtpView(phone: phoneCtrl.text, id: myId.validateNull));
      } else {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "Error",
          "subTitle": "${response.error}",
          "icon": "$kLoginUrl/incorrect_credentials.png",
          "okButtonText": "Ok",
          "cancelButtonText": "No",
          "isIncludeCancelButton": false,
          "onPressed": () {
            if (GoRouter.of(context).canPop()) {
              GoRouter.of(context).pop();
            }
          }
        });
        // showDialog(
        //     context: context,
        //     builder: (context) => AlertDialog(
        //           title: const Text("Error"),
        //           content: Text("${response.error}",
        //               style: Theme.of(context).textTheme.bodyMedium),
        //           actions: [
        //             TextButton(
        //                 onPressed: () {
        //                   if (GoRouter.of(context).canPop()) {
        //                     GoRouter.of(context).pop();
        //                   }
        //                 },
        //                 child: const Text("Ok"))
        //           ],
        //         ));
      }
      _log.d(response);
    } catch (e, s) {
      _log.e("exception RegisterPhoneViewModel/registerPhone $e");
      _log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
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
