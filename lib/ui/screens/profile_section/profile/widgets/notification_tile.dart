import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/notifications_service.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view_model.dart';
import 'package:provider/provider.dart';

class NotificationTileWidget extends StatelessWidget {
  const NotificationTileWidget({
    super.key,
    required this.viewModel,
  });
  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: notificationCounterValueNotifier,
      builder: (BuildContext context, notificationCounter, _) =>
          Provider<int>.value(
        value: notificationCounter,
        child: GestureDetector(
          onTap: () {
            notificationCounter == 0;
            viewModel.notifyListeners();
            viewModel.resetNotificationCounter();

            ///
            GoRouter.of(context)
                .push("${AppRoutes.profilePath}${AppRoutes.notificationPath}");
          },
          // Get.to(() => const NotificationView()),
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 7.w, horizontal: 14.w),
            padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 8.w),
            height: 80.h,
            // width: 347.w,
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Padding(
                padding: EdgeInsets.only(bottom: 7.h),
                child: Row(
                  children: [
                    Text(
                      "Notifications",
                      style: heading1TextStyle.copyWith(
                          fontSize: 14.sp, letterSpacing: 0.3, height: 1.2),
                    ),
                    // .animate(delay: 500.ms).fade(begin: 0.2),
                    SizedBox(width: 10.w),
                    if (notificationCounter > 0)
                      const CircleAvatar(
                        radius: 6,
                        backgroundColor: kSandyBrownColor,
                        // child: Text(
                        //   notificationCounter.toString(),
                        //   style: bodyTextStyle.copyWith(fontSize: 10.sp),
                        // ),
                      )
                  ],
                ),
              ),
              subtitle: Text(
                notificationCounter > 0
                    ? "You have new notifications"
                    : "You have no new notifications",
                style: bodyTextStyle.copyWith(
                    color: kCadetGreyColor,
                    fontSize: 12.sp,
                    letterSpacing: 0.3),
              ),
              leading: Container(
                  height: 32.h,
                  width: 32.w,
                  decoration: const ShapeDecoration(
                    color: kCyanBlueColor,
                    shape: CircleBorder(),
                  ),
                  child: const Icon(
                    Icons.notifications,
                    color: kBlackColor,
                    size: 18,
                  )),
            ),
          ),
        ),
      ),
    );
  }
}
