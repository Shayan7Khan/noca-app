import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/group_info_response.dart';
import 'package:noca/core/models/responses/update_group_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';

import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/functions/custom_functions.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/file_picker_service.dart';
import 'package:noca/locator.dart';

class GroupChatDetailViewModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final log = CustomLogger(className: 'GroupChatDetailViewModel');
  final FilePickerService _filePickerService = locator<FilePickerService>();
  final AuthService authService = locator<AuthService>();

  late GroupModel group;

  final int groupId;
  List<User> groupMembers = [];
  TextEditingController groupNameCtrl = TextEditingController();
  TextEditingController groupDescriptionCtrl = TextEditingController();
  File? imageFile;
  final BuildContext context;

  bool editGroup = false;
  bool isAddNewMembers = false;

  GroupChatDetailViewModel(this.groupId, this.group, this.context,
      {this.editGroup = false, this.isAddNewMembers = false}) {
    getGroupInfo();
  }

  ///edit view
  navigateToEditView() async {
    groupNameCtrl.text = group.groupName;
    groupDescriptionCtrl.text = group.description;
    await GoRouter.of(context)
        .push("/update_group_details_dialog", extra: {"viewModel": this});
    groupNameCtrl.clear();
    groupDescriptionCtrl.clear();

    notifyListeners();
  }

  ///contacts view
  navigateToContactsView() async {
    // log.w(groupMembers.length);
    for (var element in groupMembers) {
      log.w(element.id);
    }
    List<User> newUsers = await GoRouter.of(context).push(
            "${AppRoutes.conversationPath}${AppRoutes.contactsPath}",
            extra: {"addNewMembers": true, "alreadyMembers": groupMembers})
        as List<User>;

    if (newUsers.isNotEmpty) {
      // Merge the two lists
      List<User> mergedChats = mergeGroupChats(groupMembers, newUsers);

      // groupMembers.addAll(mergedChats);
      groupMembers = mergedChats;
      notifyListeners();
      addNewMembers(newUsers);
    }
  }

  List<User> mergeGroupChats(List<User> existingUsers, List<User> newUsers) {
    List<User> mergedList =
        List.from(existingUsers); // Start with existing chats

    for (var newUser in newUsers) {
      bool exists = false;
      for (var existingChat in existingUsers) {
        if (newUser.id == existingChat.id) {
          exists = true;
          break;
        }
      }
      if (!exists) {
        mergedList.add(newUser); // Add if not already in the list
      }
    }

    return mergedList;
  }

  ///get group info
  Future<void> getGroupInfo() async {
    setState(ViewState.busy);
    GroupInfoResponse res = await _dbService.getGroupInfo(groupId);
    if (res.success) {
      ///
      for (UsersInGroup element in res.body?.usersInGroup ?? []) {
        if (element.user != null) {
          groupMembers.add(element.user!);
        }
      }

      ///
      Future.delayed(const Duration(milliseconds: 300), () {
        ///
        notifyListeners();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ///edit dialogue
          if (editGroup) navigateToEditView();

          ///contacts view
          if (isAddNewMembers) navigateToContactsView();
        });
      });
    } else {
      ///
      showAuthDialog("Error", res.error ?? "", context);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  File? profileImageFile;

  /// Get image from Gallery
  getImageFromGallery() async {
    try {
      File? pickedFile = await _filePickerService.pickImage();
      if (pickedFile != null) {
        imageFile = null;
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

  Future<void> updateGroupDetails() async {
    // setState(ViewState.busy);
    UpdateGroupResponse res = await _dbService.updateGroupDetails(
        groupNameCtrl.text.trim(),
        groupDescriptionCtrl.text.trim(),
        imageFile,
        groupId);
    if (res.success) {
      group.groupName = res.body?.name ?? "";
      group.description = res.body?.description ?? "";
      if (imageFile != null) {
        group.profilePicture = res.body?.profilePicture ?? "";
      }
      log.w(group.toJson());
      GoRouter.of(context).push("/error_dialog", extra: {
        "title": "Group info updated successfully",
        "subTitle":
            "Your group information has been updated. The new details are now visible to all group members.",
        "icon": "$kStaticIconsUrl/group_chat/info_update.png",
        "okButtonText": "Ok",
        "cancelButtonText": "No",
        "isIncludeCancelButton": false,
        "onPressed": () {
          GoRouter.of(context).pop();
        }
      });
    } else {}
    // setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> removeMember(int userId) async {
    setState(ViewState.busy);
    final res = await _dbService.removeMembersFromGroup(groupId, userId);
    if (res.success) {
      await successDialog("Success", res.data['body']);
      groupMembers.removeWhere((element) => element.id == userId);
    } else {
      showAuthDialog("Error", res.data['error'], context);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> addNewMembers(List<User> newUsers) async {
    setState(ViewState.busy);
    List<int> selectedUsers = newUsers.map((e) => e.id).toList();
    try {
      final res = await _dbService.addMembersToGroup(groupId, selectedUsers);
      if (res.success) {
        await successDialog("Success", res.data['body']['message']);
        // GoRouter.of(context).pop();
      } else {
        showAuthDialog("Error", res.data['error'], context);
      }
    } catch (e) {
      setState(ViewState.idle);
      showAuthDialog("Error", e.toString(), context);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  successDialog(String title, String msg) async {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': title,
      'subTitle': msg,
      'imageUrl': "$kFriendsUrl/remove_user.png",
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': false
    });
  }

  ///friends profile
  void navigateToFriendsProfile(BuildContext context, userId) {
    GoRouter.of(context).push(
        AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
        extra: {"userId": userId});
  }
}
