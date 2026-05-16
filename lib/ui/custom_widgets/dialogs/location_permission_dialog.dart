import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';

class LocationDialogue extends StatelessWidget {
  const LocationDialogue({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 335.w,
      // height: 549.h,
      decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [1, 1],
            colors: [kAntiFlashWhiteColor, kAntiFlashWhiteColor],
          ),
          image: const DecorationImage(
              image: AssetImage(kMaskImage), fit: BoxFit.fitHeight),
          borderRadius: BorderRadius.circular(20.r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ///crossImage
          buildCrossIconButton(context),
          // Expanded(child: Container()),

          Image.asset(
            kmapLocationImage,
            height: 188.h,
            width: 203.w,
          ),
          SizedBox(height: 20.h),

          ///title
          Column(
            children: [
              Text(
                kNeedLocationAccess,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 24.sp,
                      color: kSquidInkColor,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: 15.h),

              ///description
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 25.w),
                  child: Text(
                    kLocationAccessDescription,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xff697A90),
                        // fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                        height: 25.sp / 16.sp,
                        fontSize: 16.sp),
                  )),

              ///
              SizedBox(height: 32.h),

              ///sure button
              buildSureButtonWidget(context),
              SizedBox(height: 16.h),

              ///no way
              buildNoWayTextButton(context),
              SizedBox(height: 19.h),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildCrossIconButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Get.offAll(const RootView(index: 0));
        navigateToFeedView(context);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 15.h, right: 15.w),
            child: Image(
                image: const AssetImage(kCrossImage),
                width: 25.w,
                height: 25.h),
          ),
        ],
      ),
    );
  }

  navigateToFeedView(context) {
    GoRouter.of(context).go(AppRoutes.feedPath);
  }

  Widget buildNoWayTextButton(BuildContext context) {
    return Center(
      child: InkWell(
          onTap: () {
            // Get.offAll(const RootView(index: 0));
            navigateToFeedView(context);
          },
          child: Text(
            kNowayText,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xff707A89),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.2,
                  height: 1.2,
                ),
          )),
    );
  }

  Widget buildSureButtonWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w),
      child: CustomButton(
        textColor: kWhiteColor,
        onPressed: () async {
          navigateToFeedView(context);
          // Get.offAll(const RootView(index: 0));
          LocationService().getCurrentLocation(context);
        },
        text: "Sure",
      ),
    );
  }
}
