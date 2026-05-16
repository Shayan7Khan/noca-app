import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/core/models/responses/gender_response.dart';
import 'package:noca/core/others/functions/custom_functions.dart';
import 'package:noca/core/models/body/signup_body.dart';
import 'package:noca/core/models/responses/user_info_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/file_picker_service.dart';
import 'package:noca/locator.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class UserInfoViewModel extends BaseViewModel {
  ///log
  Logger log = CustomLogger(className: 'UserViewModel');

  ///services
  final AuthService _authService = locator<AuthService>();
  final DatabaseService _dbService = locator<DatabaseService>();

  AuthService get authService => _authService;

  ///obj
  SignUpBody signUpBody = SignUpBody(
    school: UserSchool(school: "", degree: ""),
    work: UserWork(job: "", company: ""),
  );

  ///key
  final formKey = GlobalKey<FormState>();

  ///ctrl
  TextEditingController dobCtrl = TextEditingController();
  TextEditingController townCtrl = TextEditingController();

  TextEditingController educationCtrl = TextEditingController();
  TextEditingController schoolCtrl = TextEditingController();
  TextEditingController degreeCtrl = TextEditingController();

  TextEditingController workCtrl = TextEditingController();
  TextEditingController jobCtrl = TextEditingController();
  TextEditingController companyCtrl = TextEditingController();

  TextEditingController aboutMeCtrl = TextEditingController();
  late BuildContext context;
  UserInfoViewModel(this.context) {
    getGenders();
  }

  ///set info
  Future<void> setUserInfo() async {
    // log.d(signUpBody.toJsonUserInfo());
    setState(ViewState.busy);
    try {
      final UserInfoResponse response =
          await _dbService.addUserInformation(signUpBody, imageFile);

      if (response.success) {
        GoRouter.of(context).go(AppRoutes.interestPath);
      } else {
        ///error dialog
        showAuthDialog("User Info", response.error.validateNull, context);
      }
    } catch (e, s) {
      log.e('@UserInfoViewModel setUserInfo Exceptions : $e');
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  List<Gender> genders = [];
  //

  ///set info
  Future<void> getGenders() async {
    setState(ViewState.busy);

    final GenderResponse genderResponse = await _dbService.fetchGenders();
    if (genderResponse.success) {
      genders = genderResponse.body?.genders ?? [];
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  File? profileImageFile;
  final FilePickerService _filePickerService = locator<FilePickerService>();
  File? imageFile;

  /// Get image from Gallery
  getImageFromGallery() async {
    try {
      File? pickedFile = await _filePickerService.pickImage();
      if (pickedFile != null) {
        // imageFile = null;
        imageFile = File(pickedFile.path);
      }
    } catch (e) {
      log.d(e);
    }
    notifyListeners();
  }

  /// Get image from Camera
  getImageFromCamera() async {
    File? pickedFile = await _filePickerService.pickImageFromCamera();
    if (pickedFile != null) {
      imageFile = null;
      imageFile = pickedFile;
    }
    notifyListeners();
  }
}
