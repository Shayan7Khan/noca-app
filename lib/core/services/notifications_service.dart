// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/notification_type.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/locator.dart';
import 'package:rxdart/rxdart.dart';

class NotificationsService {
  final log = CustomLogger(className: "NotificationsService");
  final _fcm = FirebaseMessaging.instance;
  String? fcmToken;
  late AndroidNotificationChannel channel;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
  final _localStorageService = locator<LocalStorageService>();
  final BehaviorSubject<ReceivedNotification>
      didReceivedLocalNotificationSubject =
      BehaviorSubject<ReceivedNotification>();
  int defaultRouteIndex = 0;
  int friendsRouteIndex = 1;
  int messageRouteIndex = 3;

  initConfigure() async {
    await _initFlutterLocalNotificationPlugin();

    ///
    askPermission();

    ///
    // _subscribeToAllTopic();
/////////////////////////////////////////////////////////////////

    ///if the application has been opened from a terminated state via a
    ///[RemoteMessage] (containing a [Notification]), it will be returned,
    ///otherwise it will be null.
    FirebaseMessaging.instance.getInitialMessage().then((message) async {
      log.i("@getInitialMessage --> $message");
      if (message != null) {
        log.w("Notification Type: ${message.data['notificationType']}");

        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification!.android;
        if (notification != null && android != null) {
          _incrementNotificationCount();
        }

        _setNotificationType(type: message.data['notificationType']);

        _getToRelevantScreen();
      }
    });

/////////////////////////////////////////////////////////////////

    ///Returns a Stream that is called when an incoming FCM payload is received
    ///whilst the Flutter instance is in the foreground.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // _playSound();
      try {
        log.i(message.toMap());
        log.i(" app is open notification =======>");

        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;
        if (!kIsWeb && notification != null && android != null) {
          log.i("app is open notification ${notification.body}");
          //check route
          _handleNotification(notification, message);
        }
      } catch (e) {
        log.e("on message listen");
        log.e(e);
      }
    });

/////////////////////////////////////////////////////////////////

    ///Returns a [Stream] that is called when a user presses a notification
    ///message displayed via FCM.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      log.w("Notification Type: ${message.data['notificationType']}");

      ///increment counter
      // _incrementNotificationCount();

      RemoteNotification notification = message.notification!;
      if (Platform.isAndroid) {
        if (!kIsWeb) {
          _showLocalNotification(notification);
        }
      }
      log.i("app is open notification ${notification.body}");

      ///
      _setNotificationType(type: message.data['notificationType']);
      log.w("Notification type has been set");

      ///get to relevant Screen
      log.w("Notification clicked");
      _getToRelevantScreen();

      ///decrement notification counter
      _decrementNotificationCounter();
    });

/////////////////////////////////////////////////////////////////
  }

  ///
  askPermission() async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: false,
      sound: true,
    );
    log.i('User granted permission: ${settings.authorizationStatus}');
  }

  ///handle notification
  void _handleNotification(
      RemoteNotification notification, RemoteMessage message) {
    log.i("Foreground notification received: ${notification.body}");

    /// Check if the user is in the relevant chat
    if (message.data['sourceID'].toString() !=
        currentChatUserId.value.toString()) {
      _showLocalNotification(notification);
      _incrementNotificationCount();
    }

    /// Directly navigate to the appropriate screen
    _setNotificationType(type: message.data['notificationType']);
    // _getToRelevantScreen();
  }

  ///set type of notification
  void _setNotificationType({required String type}) {
    ///
    NotificationType notificationType = _checkNotificationNature(type);
    if (notificationType != NotificationType.none) {
      _setRouteIndex(notificationType);
    }
  }

  ///relevant screen
  void _getToRelevantScreen() {
    ///
    log.w("@goingtoReleventScreen");
    if (locator<LocalStorageService>().accessToken == null) {
      // HiveBoxes().deleteAllBoxes();
      GoRouter.of(getContext!).go(AppRoutes.loginPath);
    } else {
      if (defaultRouteIndex == messageRouteIndex) {
        GoRouter.of(getContext!).go(AppRoutes.conversationPath);
      } else if (defaultRouteIndex == friendsRouteIndex) {
        GoRouter.of(getContext!)
            .go(AppRoutes.friendsPath, extra: {"tabIndex": 0});
      } else {
        // HiveBoxes().deleteAllBoxes();
        GoRouter.of(getContext!).go(AppRoutes.loginPath);
      }
      // Get.offAll(RootView(index: defaultRouteIndex));
    }
  }

  ///route
  // void _checkNotificationRoute(RemoteMessage message) {
  //   log.d("@_checkNotificationRoute");
  //   var type = message.data['notificationType'];
  //   // log.i(type);
  //   NotificationType notificationType = _checkNotificationNature(type);
  //   if (notificationType != NotificationType.none) {
  //     _setRouteIndex(notificationType);
  //   }
  // }

  ///show notification
  void _showLocalNotification(RemoteNotification notification) {
    log.d("@_showLocalNotification");
    flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        iOS: DarwinNotificationDetails(subtitle: channel.description),
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          onlyAlertOnce: true,
          importance: Importance.max,
          priority: Priority.high,
          channelDescription: channel.description,
          icon: "@mipmap/ic_launcher",
        ),
      ),
      payload: notification.hashCode.toString(),
    );
  }

  ///route to a specific screen
  void _setRouteIndex(notificationType) {
    log.d("@_setRouteIndex");
    if (notificationType == NotificationType.friendRequest) {
      defaultRouteIndex = friendsRouteIndex;
    } else if (notificationType == NotificationType.message) {
      defaultRouteIndex = messageRouteIndex;
    }
    log.i("@route index: $defaultRouteIndex");
  }

  ///nature of notification
  NotificationType _checkNotificationNature(type) {
    log.d("@_checkNotificationNature");
    log.w("notification type: $type");
    return type == "friendRequest" ||
            type == "requestAccept" ||
            type == "requestReject"
        ? NotificationType.friendRequest
        : type == "message" || type == "postReply"
            ? NotificationType.message
            : NotificationType.none;
  }

  ///init local notification
  _initFlutterLocalNotificationPlugin() async {
    log.d("@_initFlutterLocalNotificationPlugin");
    try {
      if (!kIsWeb) {
        channel = const AndroidNotificationChannel(
          'default',
          'High Importance Notifications',
          importance: Importance.high,
          description: "This is noca channel",
          playSound: true,
          enableLights: true,
        );
        flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

        ///init android settings
        const AndroidInitializationSettings initializationSettingsAndroid =
            AndroidInitializationSettings("@mipmap/ic_launcher");

        ///init ios settings
        final DarwinInitializationSettings initializationSettingsIOS =
            DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

        ///init settings
        final InitializationSettings initializationSettings =
            InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

        // /init local notification plugin
        await flutterLocalNotificationsPlugin.initialize(
          initializationSettings,
          onDidReceiveNotificationResponse: (details) =>
              _onDidReceiveLocalNotification,
          onDidReceiveBackgroundNotificationResponse: onNotificationClick,
          // Use top-level function
        );

        ///create channel
        await flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);

        ///set options
        await _fcm.setForegroundNotificationPresentationOptions(
            alert: true, badge: true, sound: true);
      }
    } catch (e) {
      log.e(e);
    }
  }

  void _onDidReceiveLocalNotification(
      int id, String title, String body, String payload) async {
    ReceivedNotification receivedNotification = ReceivedNotification(
        id: id, title: title, body: body, payload: payload);
    didReceivedLocalNotificationSubject.add(receivedNotification);
  }

  ///on notification click
  @pragma('vm:entry-point')
  static onNotificationClick(NotificationResponse notificationResponse) {
    if (notificationResponse.payload != null) {
      debugPrint(
          "Background Notification Clicked! Payload: ${notificationResponse.payload}");

      // Access the stored route index
      int routeIndex = locator<LocalStorageService>().notificationsCount;

      // Navigate to the correct screen
      if (routeIndex == 3) {
        // messageRouteIndex
        GoRouter.of(getContext!).go(AppRoutes.conversationPath);
      } else {
        GoRouter.of(getContext!)
            .go(AppRoutes.friendsPath, extra: {'tabIndex': 0});
      }

      // Decrement notification counter
      notificationCounterValueNotifier.value--;

      notificationCounterValueNotifier.value =
          notificationCounterValueNotifier.value;
    }
  }

  ///increment counter
  void _incrementNotificationCount() {
    // log.i("@ incrementNotificationCount ");

    //notify in provider
    notificationCounterValueNotifier.value++;
    // ignore: invalid_use_of_protected_member
    notificationCounterValueNotifier.notifyListeners();

    //shared preferences count increment
    _localStorageService.setNotificationsCount =
        _localStorageService.notificationsCount + 1;
  }

  ///decrement counter
  void _decrementNotificationCounter() {
    // log.i("@ incrementNotificationCount ");
    //shared preferences count increment
    _localStorageService.setNotificationsCount =
        _localStorageService.notificationsCount - 1;
    //notify in provider
    notificationCounterValueNotifier.value--;
    // ignore: invalid_use_of_protected_member
    notificationCounterValueNotifier.notifyListeners();
  }

  ///get token
  // ignore: body_might_complete_normally_nullable
  Future<String?> getFcmToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      // log.i.e("@getFcm => $e");
    }
  }
}

//define a global variable for notification count
ValueNotifier<int> notificationCounterValueNotifier =
    ValueNotifier(locator<LocalStorageService>().notificationsCount);

//define a global variable for notification count
ValueNotifier<int> currentChatUserId = ValueNotifier(0);

class ReceivedNotification {
  final int? id;
  final String? title;
  final String? body;
  final String? payload;
  ReceivedNotification({
    @required this.id,
    @required this.title,
    @required this.body,
    @required this.payload,
  });
}
