import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/notification_status.dart';
import 'package:noca/core/models/responses/user_profile_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

import '../../../../core/models/responses/profile_settings_response.dart';

class ProfileSettingViewModel extends BaseViewModel {
  ///log
  final log = CustomLogger(className: "ProfileSettingViewModel");

  ///services
  final _dbService = locator<DatabaseService>();
  final _authService = locator<AuthService>();
  final _chatService = locator<ChatService>();

  ///obj
  late NotificationStatusResponse notificationStatusResponse;

  late SettingsCommonModel profileVisibility;
  late SettingsCommonModel messagePrivacy;
  late SettingsCommonModel geographicPrivacy;
  late SettingsCommonModel selectedUnit;

  ///bool
  bool isDataLoaded = false;
  bool isProfileVisibilityLoaded = false;
  bool isLocationLoading = false;
  bool locationStatusSwitch = true;

  /// int
  int selectedLanguageIndex = 0;
  late BuildContext context;

  // lists
  final List<Map<String, String>> unitsList = [
    {
      'unit': 'miles',
    },
    {
      'unit': 'kilometers',
    }
  ];

////////////////////////////////////////////////////////////////////////////////
  ///constructor
  ProfileSettingViewModel(this.context) {
    initializeSettings();
  }

  void initializeSettings() async {
    ///
    initializeDummyData();

    getProfileSettings();
  }

  initializeDummyData() {
    profileVisibility = SettingsCommonModel.dummyObject();
    messagePrivacy = SettingsCommonModel.dummyObject();
    geographicPrivacy = SettingsCommonModel.dummyObject();
    selectedUnit = SettingsCommonModel.dummyObject();
    notifyListeners();
  }

//////////////////////////////////////////////////////////////////////////////////

  /// Retrieves the user's profile settings from the server.
  ///
  /// This includes profile visibility, geographic privacy, and message privacy.
  ///
  /// The function sets the [ViewState] to [ViewState.busy] while the request
  /// is being processed, and then sets it back to [ViewState.idle] after
  /// the request has completed.
  ///
  /// If the request is successful, the retrieved settings are stored in
  /// [profileVisibility], [geographicPrivacy], and [messagePrivacy].
  ///
  /// If the request fails, the exception is logged.
  ///
  /// Finally, the function notifies listeners that the view model has changed.
  Future<void> getProfileSettings() async {
    setState(ViewState.busy);
    try {
      SettingsResponseModel response = await _dbService.getProfileSettings();
      if (response.success) {
        profileVisibility = response.body?.profileVisibility ??
            SettingsCommonModel.dummyObject();
        geographicPrivacy =
            response.body?.locationSetting ?? SettingsCommonModel.dummyObject();
        messagePrivacy =
            response.body?.messagePrivacy ?? SettingsCommonModel.dummyObject();
        profileVisibility = response.body?.profileVisibility ??
            SettingsCommonModel.dummyObject();

        selectedUnit =
            response.body?.distanceUnit ?? SettingsCommonModel.dummyObject();
      }
    } catch (e, s) {
      log.e("exception getSetting ===>$e");
      log.e(s);
    }
    setState(ViewState.idle);
    isDataLoaded = true;
    notifyListeners();
    notifyListeners();
  }

/////////////////////////////////////////////////////////////////////////////////////

  ///
  ///update location
  Future<void> updateLocationStatus() async {
    try {
      await _dbService.updateLocationSettings(geographicPrivacy);
    } catch (e, s) {
      log.e("exception $e");
      log.e(s);
    }
    notifyListeners();
  }

  Future<void> getSettingLocationStatus() async {
    try {
      RequestResponse response = await _dbService.getLocationSettings();
      geographicPrivacy.friend = response.data['body']['friend'];
      geographicPrivacy.friendOfFriend =
          response.data['body']['friendOfFriend'];
    } catch (e, s) {
      log.e("exception $e");
      log.e(s);
    }
    notifyListeners();
  }

  ///profile visibility status
  Future<void> updateProfileVisibility() async {
    log.d(profileVisibility.toJson());
    try {
      await _dbService.updateProfileVisibility(profileVisibility);
    } catch (e, s) {
      log.e("Exception in updateProfileVisibility: $e");
      log.e(s);
    }

    notifyListeners();
  }

  Future<void> updateMessagePrivacy() async {
    try {
      await _dbService.updateMessagePrivacy(messagePrivacy);
    } catch (e, s) {
      log.e("Exception in updateMessagePrivacy: $e");
      log.e(s);
    }

    notifyListeners();
  }

  // update Distance Unit
  Future<void> updateDistanceUnit() async {
    try {
      await _dbService.updateDistanceUnit(selectedUnit);
      _authService.getUserSettings();
    } catch (e, s) {
      log.e("Exception in updateMessagePrivacy: $e");
      log.e(s);
    }

    notifyListeners();
  }

/////////////////////////////////////////////////////////////////////////////////////////////////

  Future<void> deleteAccount() async {
    setState(ViewState.busy);
    final UserProfileResponse res = await _authService.deleteAccount();
    setState(ViewState.idle);
    if (res.success) {
      ///delete local storage
      _chatService.offline();
      _chatService.clearListeners();
      GoRouter.of(context).go(AppRoutes.welcomePath);
    }
  }

  void accountDeleteConfirmation() {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Delete Account?",
      "subTitle": "Are you sure you want to delete account?",
      "icon": kdeleteConfirmationImage,
      "okButtonText": "Delete",
      "cancelButtonText": "No",
      "normalPadding": true,
      "onPressed": () async {
        deleteAccount();
      }
    });

    // showDialog(
    //     context: context,
    //     builder: (context) => AlertDialog(
    //           title: const Text("Delete "),
    //           content: const Text("Do you want to delete your account"),
    //           actions: [
    //             TextButton(
    //               onPressed: () {
    //                 GoRouter.of(context).pop();
    //               },
    //               child: const Text(
    //                 "No",
    //                 style: TextStyle(color: kCoralColor),
    //               ),
    //             ),
    //             TextButton(
    //               onPressed: () {
    //                 GoRouter.of(context).pop();
    //                 deleteAccount();
    //               },
    //               child: const Text(
    //                 "Yes",
    //                 style: TextStyle(color: kCoralColor),
    //               ),
    //             ),
    //           ],
    //         ));
  }

  toggleLanguage(int index) {
    selectedLanguageIndex = index;
    notifyListeners();
  }
}
