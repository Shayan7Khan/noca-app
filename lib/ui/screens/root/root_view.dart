// ignore_for_file: deprecated_member_use

import 'package:badges/badges.dart' as badge;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/screens/root/root_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/services/notifications_service.dart';

class RootView extends StatefulWidget {
  const RootView({
    super.key,
    this.index = 0,
    this.friendsScreenTabIndex = 0,
    required this.widget,
    required this.state,
  });

  ///
  ///index is defined here, because
  ///when we get click on any notification, it will help us to get to a specific screen
  ///
  final int index;
  final int friendsScreenTabIndex;
  final Widget widget;
  final GoRouterState state;
  @override
  State<RootView> createState() => _RootViewState();
}

///
///WidgetsBindingObserver is a mixin class in Flutter that can be used to observe the state of the
///Flutter framework's widget tree. It provides methods that are called when the state of the widget tree changes,
///such as when a new frame is scheduled or when the application is paused or resumed.
class _RootViewState extends State<RootView> with WidgetsBindingObserver {
  ///
  ///view_model object is define here,because
  ///we are handling app in the background and accessing some functionalities define in view model class
  ///
  late RootViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => RootViewModel(
          this, widget.index, context, widget.friendsScreenTabIndex),
      child: Consumer<RootViewModel>(
        builder: (context, viewModel, child) {
          ///viewModel is assign to object define in this class in order to use it outside of build
          this.viewModel = viewModel;
          return WillPopScope(
            onWillPop: () async {
              viewModel.offlineUser();
              return Future<bool>.delayed(
                  const Duration(milliseconds: 300), () => true);
            },
            child: Scaffold(
              backgroundColor: kCyanBlueColor,
              body: widget.widget,
              bottomNavigationBar: MediaQuery.removePadding(
                removeBottom: false,
                context: context,
                child: ValueListenableBuilder<int>(
                    valueListenable: notificationCounterValueNotifier,
                    builder: (BuildContext context, notificationCounter, _) {
                      viewModel.updateNotificationCounter(notificationCounter);
                      return Provider<int>.value(
                        value: notificationCounter,
                        child: Container(
                          padding: EdgeInsets.only(bottom: 0.h),
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            color: kWhiteColor,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20.0),
                              topRight: Radius.circular(20.0),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: kGreyColor.withValues(alpha: 0.5),
                                spreadRadius: 3,
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipPath(
                            clipper: BottomNavigationBarClipper(),
                            child: BottomNavigationBar(
                              selectedItemColor: kSandyBrownColor,
                              showSelectedLabels: true,
                              selectedFontSize: 12.sp,
                              unselectedItemColor: kLavenderGrayColor,
                              currentIndex:
                                  viewModel.getCurrentIndex(widget.state),
                              type: BottomNavigationBarType.fixed,
                              showUnselectedLabels: true,
                              onTap: (index) {
                                viewModel.goOtherTab(context, index);
                              },
                              items: buildNavigationItems(
                                  viewModel, notificationCounter),
                            ),
                          ),
                        ),
                      );
                    }),
              ),
            ),
          );
        },
      ),
    );
  }

  buildNavigationItems(RootViewModel viewModel, notificationCounter) {
    return [
      MyCustomBottomNavBarItem(
        icon: viewModel.inactiveImage(kFeedImage),
        activeIcon: viewModel.activeImage(kFeedImage),
        label: 'Feed',
        initialLocation: AppRoutes.feedPath,
      ),
      MyCustomBottomNavBarItem(
        icon: viewModel.inactiveImage(kFriendsImage),
        activeIcon: viewModel.activeImage(kFriendsImage),
        label: 'Friends',
        initialLocation: AppRoutes.friendsPath,
      ),
      MyCustomBottomNavBarItem(
        icon: viewModel.inactiveImage(kMapImage),
        activeIcon: viewModel.activeImage(kMapImage),
        label: 'Map',
        initialLocation: AppRoutes.mapPath,
      ),
      MyCustomBottomNavBarItem(
        icon: viewModel.inactiveImage(kChatImage),
        activeIcon: viewModel.activeImage(kChatImage),
        label: 'Chat',
        initialLocation: AppRoutes.conversationPath,
      ),
      MyCustomBottomNavBarItem(
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            viewModel.inactiveImage(kProfileImage),
            if (notificationCounter > 0)
              Positioned(
                top: -3,
                right: -2,
                child: badge.Badge(
                  badgeStyle: badge.BadgeStyle(badgeColor: kSandyBrownColor),
                ),
              ),
          ],
        ),
        activeIcon: Stack(
          clipBehavior: Clip.none,
          children: [
            viewModel.activeImage(kProfileImage),
            if (notificationCounter > 0)
              Positioned(
                top: -3,
                right: -2,
                child: badge.Badge(
                  badgeStyle: badge.BadgeStyle(badgeColor: kSandyBrownColor),
                  badgeContent: const Center(),
                ),
              ),
          ],
        ),
        label: 'Profile',
        initialLocation: AppRoutes.profilePath,
      ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  ///
  ///it triggers app state whether app is in background or not
  ///if in 'background', user will be offline in few seconds
  ///if in 'foreground', user will be online in few seconds
  ///
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Future.delayed(const Duration(milliseconds: 200), () {
      viewModel.log.w("onResumed======> ");
      viewModel.onlineUser();
      // });
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // Future.delayed(const Duration(milliseconds: 300), () {
      viewModel.log.w("onPaused======> ");
      viewModel.offlineUser();
      // });
    } else if (state == AppLifecycleState.inactive) {
      viewModel.log.w("inactive======> ");
      viewModel.offlineUser();
    }
  }
}

class MyCustomBottomNavBarItem extends BottomNavigationBarItem {
  final String initialLocation;

  const MyCustomBottomNavBarItem({
    required this.initialLocation,
    required super.icon,
    super.label,
    Widget? activeIcon,
    super.backgroundColor,
  }) : super(activeIcon: activeIcon ?? icon);
}

class BottomNavigationBarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final radius = Radius.circular(50.r);
    final path = Path()
      ..moveTo(0, radius.y)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, radius.y)
      ..quadraticBezierTo(size.width, 0, size.width - radius.x, 0)
      ..lineTo(radius.x, 0)
      ..quadraticBezierTo(0, 0, 0, radius.y)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}
