import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/notification_model.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/core/services/notifications_service.dart';
import 'package:noca/locator.dart';

class NotificationViewModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final log = CustomLogger(className: "NotificationViewModel");
  // NotificationResponse? notificationResponse;
  bool isNotificationsLoaded = false;
  final notificationService = locator<NotificationsService>();
  final _localStorageService = locator<LocalStorageService>();
  final authService = locator<AuthService>();

  late BuildContext context;
  List<NotificationModel> newNotifications = [];
  List<NotificationModel> earlierNotifications = [];

  NotificationViewModel(this.context) {
    fetchNotifications();
  }

  ///Fetch notifications from server, exclude null user notifications,
  ///split content to title and message, set new notifications,
  ///reset notification counter to zero, and notify listeners.
  Future<void> fetchNotifications() async {
    setState(ViewState.busy);
    try {
      final notificationResponse = await _dbService.getNotifications();
      notificationDataLoad();

      if (notificationResponse.success) {
        if (notificationResponse.notification.isNotEmpty) {
          ///1.exclude null users notifications /// in case the user delete account
          earlierNotifications.clear();
          earlierNotifications =
              notificationResponse.notification?.validateNull ?? [];
          notifyListeners();

          // excludeNullUsersNotifications();
          //  earlierNotifications;

          getNewNotifications(notifications: earlierNotifications);

          // log.w(notificationResponse.notification?.length);

          ///2.notification content
          // setNotificationContent();
        }
      }
    } catch (e, s) {
      log.e("Exception caught in NotificationViewModel/getNotifications $e");
      log.e(s);
    }

    ///3.reset notification counter to zero
    setState(ViewState.idle);
    notifyListeners();
    resetNotificationCounter();
  }

  getNewNotifications(
      {List<NotificationModel> notifications = const <NotificationModel>[]}) {
    // A temporary list to store notifications to remove
    List<NotificationModel> toRemove = [];

    for (var notification in notifications) {
      // Assuming `notification.timeAgo` returns the number of minutes ago the notification was received
      DateTime notificationDate = DateFormat("dd MMM, yy hh:mm:ss a")
          .parse(notification.createdAt.toString());
      final currentDate = DateTime.now();
      final difference = currentDate.difference(notificationDate);
      log.w("${difference.inSeconds} seconds ago");

      // Check if the notification was received in the last 1 hour
      if (difference.inSeconds < 86400) {
        log.w("${difference.inSeconds} is less than 86400");
        // Add the notification to the newNotifications list if received in the last hour
        newNotifications.add(notification);
        toRemove.add(notification); // Collect notifications to remove later
        log.w("newNotifications: $newNotifications");
        notifyListeners();
      }
    }

    // Remove collected notifications after iteration
    earlierNotifications.validateNull.removeWhere((n) => toRemove.contains(n));

    notifyListeners();
  }

  ///exclude null user notifications
  void excludeNullUsersNotifications() {
    List<int> extraNotificationIdList = [];

    ///find out one's to delete
    for (var element in earlierNotifications) {
      // if (element.source == null) {
      ///delete notification
      // if (isDifferentUser(element)) {
      extraNotificationIdList.add(element.id.validateNull);
      // }
      // }
    }

    ///remove from list
    for (var id in extraNotificationIdList) {
      earlierNotifications.removeWhere((notification) => notification.id == id);
    }

    notifyListeners();
  }

  // bool notificationHasData() {
  //   return notificationResponse.notification.isNotEmpty;
  // }

  void notificationDataLoad() {
    isNotificationsLoaded = true;
    notifyListeners();
  }

  void setNotificationContent() {
    earlierNotifications = notificationDescOrder();
    for (NotificationModel element in earlierNotifications) {
      ///
      ///split title and message
      List<String> content = element.content!.split("has");
      element.content = content.last;
    }
    notifyListeners();
  }

  bool isDifferentUser(NotificationModel notification) =>
      notification.source?.id != authService.userProfile?.id;

  notificationDescOrder() {
    return earlierNotifications.reversed.toList();
  }

  void resetNotificationCounter() {
    _localStorageService.setNotificationsCount = 0;
    //notify in provider
    notificationCounterValueNotifier = ValueNotifier(0);
    // ignore: invalid_use_of_protected_member
    notificationCounterValueNotifier.notifyListeners();
    notifyListeners();
  }

  Future<void> deleteNotification(int id) async {
    log.w(id);

    ///
    earlierNotifications.removeWhere((element) => element.id == id);
    newNotifications.removeWhere((element) => element.id == id);
    notifyListeners();
    // setState(ViewState.busy);
    try {
      final res = await _dbService.deleteNotification(id);
      if (res['success']) {
        // getRequestSuccessDialogue(
        //     res["body"]['message'], "Notification Deleted");

        ///
        // earlierNotifications.removeWhere((element) => element.id == id);
        // newNotifications.removeWhere((element) => element.id == id);

        ///
        // fetchNotifications();
      }
    } catch (e) {
      log.e(e);
    }
    // fetchNotifications();
    // setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> deleteAllNotifications() async {
    // setState(ViewState.busy);
    earlierNotifications.clear();
    newNotifications.clear();
    try {
      final res = await _dbService.deleteAllNotifications();
      if (res['success'] ?? false) {
        ///
        // earlierNotifications.clear();
        // newNotifications.clear();
        // getRequestSuccessDialogue(
        //     res["body"]['message'], "Notification Deleted");
      }
    } catch (e, s) {
      log.e(e, stackTrace: s);
    }
    // fetchNotifications();
    // setState(ViewState.idle);
    notifyListeners();
  }

  getRequestSuccessDialogue(String desc, String title) {
    GoRouter.of(context).push("/responseDialog", extra: {
      "title": title,
      "subTitle": desc,
      "imageUrl": kLottieSuccess,
      "buttonText": "Ok",
      "onPressed": () => GoRouter.of(context).pop(),
      'isLottie': true,
    });
  }
}
