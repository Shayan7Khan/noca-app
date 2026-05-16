import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/functions/custom_functions.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/file_picker_service.dart';
import 'package:noca/locator.dart';

class CreateGroupChatViewModel extends BaseViewModel {
  final DatabaseService _databaseService = locator<DatabaseService>();
  final FilePickerService _filePickerService = locator<FilePickerService>();
  final log = CustomLogger(className: 'CreateGroupChatViewModel');
  final formKey = GlobalKey<FormState>();

  TextEditingController groupNameController = TextEditingController();
  TextEditingController groupDescriptionController = TextEditingController();

  File? profileImageFile;
  File? imageFile;

  ///
  List<User> selectedUsers = [];
  int? postId;

  ///
  CreateGroupChatViewModel(
    this.selectedUsers,
    this.context,
    this.postId,
  ) {
    log.w("selectedUsers.length ${selectedUsers.length}");
  }
  final BuildContext context;

  /// Get image from Gallery
  void getImageFromGallery() async {
    try {
      File? pickedFile = await _filePickerService.pickImage();
      if (pickedFile != null) {
        profileImageFile = null;
        imageFile = null;
        notifyListeners();
        imageFile = File(pickedFile.path);
        profileImageFile = imageFile;
      }
    } catch (e) {
      log.d(e);
    }
    notifyListeners();
  }

  /// Get image from Camera
  void getImageFromCamera() async {
    File? pickedFile = await _filePickerService.pickImageFromCamera();
    if (pickedFile != null) {
      profileImageFile = null;
      imageFile = null;
      notifyListeners();
      imageFile = pickedFile;
      profileImageFile = imageFile;
    }
    notifyListeners();
  }

  Future<void> createGroupChat() async {
    setState(ViewState.busy);
    log.w(selectedUsers);
    log.w(groupNameController.text);
    log.w(profileImageFile);
    log.w(postId);

    CreateGroupResponse res = await _databaseService.createGroupChat(
        groupNameController.text,
        groupDescriptionController.text,
        profileImageFile,
        selectedUsers.map((e) => e.id).toList(),
        postId);

    if (res.success) {
      GoRouter.of(context).go(
          "${AppRoutes.conversationPath}${AppRoutes.groupChatPath}",
          extra: {"group": res.body});
    } else {
      showAuthDialog("Error", res.error ?? "Something went wrong", context);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  getRequestSuccessDialogue(String desc, String title) {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': title,
      'subTitle': desc,
      'imageUrl': kLottieSuccess,
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': true
    });
  }
}
