import 'dart:async';

import 'package:badges/badges.dart' as badge;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/app_state.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/models/other_models/post_filter_model.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/screens/map_section/map_view_model.dart';
import 'package:noca/ui/screens/root/root_view.dart';
import 'package:provider/provider.dart';

//T0d0: Fix linter issues (camelCase and spellings)
///Note: some functions are private, because they are not accessable outside of this class
class RootViewModel extends BaseViewModel {
  ///log
  final log = CustomLogger(className: "RootViewModel");

  ///services
  final ChatService chatService = locator<ChatService>();
  final AuthService _authService = locator<AuthService>();
  final LocationService _locationService = locator<LocationService>();
  final _localStorageService = locator<LocalStorageService>();
  get localStorageService => _localStorageService;

  ///enums
  AppState appState = AppState.resume;

  ///bool
  bool isBottomBarEnabled = true;
  bool isDeviceConnected = false;

  ///int
  int screenIndex;
  int selectedScreen = 0;
  int get currentScreenIndex => selectedScreen;

  ///objects
  Timer? timer;
  BuildContext context;
  late StreamSubscription subscription;
  StreamSubscription<Position>? locationStream;

  ///
  late WidgetsBindingObserver widgetsBindingObserver;
  int friendsScreenTabIndex = 0;

  ///constructor
  RootViewModel(
    this.widgetsBindingObserver,
    this.screenIndex,
    this.context,
    this.friendsScreenTabIndex,
  ) {
    init();
  }

  ///initialize root
  void init() async {
    ///step:1: initialize widget binding observer
    ///
    ///WidgetsBinding is used to observe the state of the flutter framework's widget tree,
    WidgetsBinding.instance.addObserver(widgetsBindingObserver);

    ///step 2: online user
    ///
    onlineUser();

    ///step 3: update user's location
    ///

    // Only update location if user profile is properly loaded and has a valid ID
    if (_authService.userProfile != null &&
        _authService.userProfile?.id != null &&
        _authService.userProfile?.id != 0) {
      updateMyLocation();
    }

    ///step 4: update current screen index
    updatedScreenIndex(screenIndex);

    ///step 5: listen to internet connectivity
    // _listenInternetConnectivity(context);

    Future.delayed(const Duration(seconds: 2), () {
      ///load map provider data
      Provider.of<MapViewModel>(context, listen: false).doSetup();
    });
  }

  static int selectedIndex = 0;

  int getCurrentIndex(GoRouterState state) {
    log.w(state.path);
    return state.fullPath?.contains(AppRoutes.feedPath) ?? false
        ? 0
        : state.fullPath?.contains(AppRoutes.friendsPath) ?? false
            ? 1
            : state.fullPath?.contains(AppRoutes.mapPath) ?? false
                ? 2
                : state.fullPath?.contains(AppRoutes.conversationPath) ?? false
                    ? 3
                    : state.fullPath?.contains(AppRoutes.profilePath) ?? false
                        ? 4
                        : 0;
  }

  void goOtherTab(BuildContext context, int index) {
    log.w(index);
    selectedIndex = index;
    notifyListeners();
    GoRouter router = GoRouter.of(context);
    String location = tabs[index].initialLocation;
    // log.w(location);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (location == AppRoutes.friendsPath) {
        router.go(location, extra: {'tabIndex': 0});
      } else {
        router.go(location);
      }
    });
    log.w("selectedIndex========> ");
    log.w(selectedIndex);
  }

  static int notificationCounter = 0;
  set setNotificationCounter(val) {
    notificationCounter = val;
    notificationCounter;
  }

  static List<MyCustomBottomNavBarItem> tabs = [
    MyCustomBottomNavBarItem(
      icon: inactiveImage1(kFeedImage),
      activeIcon: activeImage1(kFeedImage),
      label: 'Feed',
      initialLocation: AppRoutes.feedPath,
    ),
    MyCustomBottomNavBarItem(
      icon: inactiveImage1(kFriendsImage),
      activeIcon: activeImage1(kFriendsImage),
      label: 'Friends',
      initialLocation: AppRoutes.friendsPath,
    ),
    MyCustomBottomNavBarItem(
      icon: inactiveImage1(kMapImage),
      activeIcon: activeImage1(kMapImage),
      label: 'Map',
      initialLocation: AppRoutes.mapPath,
    ),
    MyCustomBottomNavBarItem(
      icon: inactiveImage1(kChatImage),
      activeIcon: activeImage1(kChatImage),
      label: 'Chat',
      initialLocation: AppRoutes.conversationPath,
    ),
    MyCustomBottomNavBarItem(
      icon: Expanded(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            inactiveImage1(kProfileImage),
            if (notificationCounter > 0)
              Positioned(
                top: -10,
                right: -10,
                child: badge.Badge(
                  badgeStyle: badge.BadgeStyle(
                    badgeColor: kSandyBrownColor,
                  ),
                  // position: BadgePosition.topEnd(top: -8.h, end: -20.w),
                  badgeContent: Center(
                    child: Text(notificationCounter.toString(),
                        style: bodyTextStyle1.copyWith(
                            color: kWhiteColor, fontSize: 9.sp)),
                  ),
                ),
              ),
          ],
        ),
      ),
      activeIcon: Stack(
        clipBehavior: Clip.none,
        children: [
          activeImage1(kProfileImage),
          if (notificationCounter > 0)
            Positioned(
              top: -10,
              right: -10,
              child: badge.Badge(
                badgeStyle: badge.BadgeStyle(
                  badgeColor: kSandyBrownColor,
                ),
                // position: BadgePosition.topEnd(top: -8.h, end: -20.w),
                badgeContent: Center(
                  child: Text(notificationCounter.toString(),
                      style: bodyTextStyle1.copyWith(
                          color: kWhiteColor, fontSize: 9.sp)),
                ),
              ),
            ),
        ],
      ),
      label: 'Profile',
      initialLocation: AppRoutes.profilePath,
    ),
  ];
  get allTabs => tabs;
  Image inactiveImage(image) =>
      Image.asset(image, color: kLavenderGrayColor, width: 18.w, height: 18.h);

  Image activeImage(image) =>
      Image.asset(image, color: kSandyBrownColor, width: 18.w, height: 18.h);

  static Image inactiveImage1(image) =>
      Image.asset(image, color: kLavenderGrayColor, width: 18.w, height: 18.h);

  static Image activeImage1(image) =>
      Image.asset(image, color: kSandyBrownColor, width: 18.w, height: 18.h);

  ///update selected screen
  void updatedScreenIndex(int index) {
    selectedScreen = index;
    notifyListeners();
  }

  ///offline socket
  void offlineUser() {
    log.w("offline user");

    ///if already offline then return
    if (!chatService.socket.connected) {
      return;
      // onlineUser();
    }

    ///offline user
    offline();
  }

  void offline() {
    ///emit offline, sending user id this user is offline now
    log.w("offline emit here");
    chatService.socket.emit("offline", _authService.userProfile?.id);
    log.w("this user is offline");

    ///disconnect and clear listeners
    // socket.clearListeners();
    // socket.disconnect();
    // socket.dispose();
    // socket.destroy();
  }

  ///connect socket and online user
  void onlineUser() {
    log.w("online user");

    ///if already connected then return
    // if (chatService.socket.connected) {
    //   return;
    // }
    chatService.online();
    chatService.emitUserOnline();
  }

  ///update location
  void updateMyLocation() async {
    // Double-check that user profile is available before proceeding
    if (_authService.userProfile == null || _authService.userProfile!.id == 0) {
      log.w("Cannot update location: User profile not available");
      return;
    }

    try {
      await _locationService.getCurrentLocation(context);
      LocationSettings locationSettings = const LocationSettings(
          distanceFilter: 5, accuracy: LocationAccuracy.best);
      locationStream =
          Geolocator.getPositionStream(locationSettings: locationSettings)
              .listen((Position position) {
        Location location = Location(
          latitude: position.latitude,
          longitude: position.longitude,
          sourceId: _authService.userProfile?.id.validateNull,
        );
        log.w("location");
        log.w(location.toJson());
        chatService.socket.emit("location", location.toJson());
        _locationService.currentLocation = position;
      });
    } catch (e) {
      log.e(e);
    }
    notifyListeners();
  }

  ///listen to internet connectivity
  // void _listenInternetConnectivity(context) {
  //   // ToastContext().init(context);
  //   //subscribe ,listen to a topic when connectivity changed
  //   subscription = Connectivity().onConnectivityChanged.listen(
  //     (ConnectivityResult result) async {
  //       //check device connection
  //       isDeviceConnected = await _checkDeviceConnection();
  //       if (!isDeviceConnected) {
  //         // Toast.show("You have no internet connection",
  //         //     duration: Toast.lengthShort);
  //         GoRouter.of(context).go(AppRoutes.noInternetPath);
  //       } else {
  //         // Get.offAll(const RootView());
  //         // Toast.show("Your connection is restored",
  //         //     duration: Toast.lengthShort);
  //       }
  //     },
  //   );
  // }

  ///check if device has connection
  // Future<bool> _checkDeviceConnection() async {
  //   return await InternetConnectionChecker().hasConnection;
  // }

  updateNotificationCounter(val) {
    setNotificationCounter = val;
    notificationCounter;
  }

  ///dispose
  @override
  void dispose() {
    log.d("dispose");

    ///remove observer
    WidgetsBinding.instance.removeObserver(widgetsBindingObserver);
    timer?.cancel();
    locationStream?.cancel();
    super.dispose();
  }
}
