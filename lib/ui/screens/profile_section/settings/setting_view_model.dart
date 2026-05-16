import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' as painting;
// ignore: depend_on_referenced_packages
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/notification_status.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsVieModel extends BaseViewModel {
  final _authService = locator<AuthService>();
  AuthService get authService => _authService;
  final _chatService = locator<ChatService>();
  final _dbService = locator<DatabaseService>();
  final log = CustomLogger(className: "SettingsViewModel");
  late NotificationStatusResponse notificationStatusResponse;
  bool notificationSwitch = true;
  bool isLoading = false;
  late BuildContext context;
  SettingsVieModel(this.context) {
    getNotificationStatus();
  }

  ///get notification on/off status
  void getNotificationStatus() async {
    isLoading = true;
    notifyListeners();
    try {
      notificationStatusResponse = await _dbService.getNotificationStatus();
      if (notificationStatusResponse.success) {
        if (notificationStatusResponse.body != null) {
          notificationSwitch =
              notificationStatusResponse.body!.isNotificationOn ?? false;
          log.d(notificationStatusResponse.body!.isNotificationOn);
        }
      }
    } catch (e, s) {
      log.e("exception $e");
      log.e(s);
    }
    isLoading = false;
    notifyListeners();
  }

  ///update notification on/off status
  void updateNotificationStatus(bool status) async {
    notificationSwitch = status;
    notifyListeners();
    try {
      final response = await _dbService.updateNotificationStatus(status);

      log.d(response);
    } catch (e, s) {
      log.e("exception $e");
      log.e(e, stackTrace: s);
    }
    notifyListeners();
  }

  ///logout
  void logout() async {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Logout",
      "subTitle": "Are you sure you want to logout?",
      "icon": "$kFriendsUrl/warning1.png",
      "okButtonText": "Yes",
      "cancelButtonText": "No",
      "normalPadding": true,
      "onPressed": () async {
        _chatService.offline();
        setState(ViewState.busy);
        await _authService.logout();
        _chatService.clearListeners();
        await HiveBoxes().deleteAllBoxes();

        // Clear image caches (memory + disk)
        try {
          painting.imageCache.clear();
          painting.imageCache.clearLiveImages();
        } catch (_) {}
        try {
          await DefaultCacheManager().emptyCache();
        } catch (_) {}

        setState(ViewState.idle);
        GoRouter.of(context).go(AppRoutes.welcomePath);
      }
    });
  }

  ///toggle switch
  Future<void> toggleSwitch(bool val) async {
    setState(ViewState.busy);
    notificationSwitch = val;
    try {
      await _dbService.updateNotificationStatus(val);
    } catch (e, s) {
      log.e("exception $e");
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  void launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }
}
