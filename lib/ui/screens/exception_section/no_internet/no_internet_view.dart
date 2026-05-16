import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';

class NoInternet extends StatelessWidget {
  const NoInternet({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 27.w),
        child: Column(
          children: [
            const Expanded(child: SizedBox()),
            Padding(
                padding: EdgeInsets.symmetric(horizontal: 66.w),
                child: Image.asset(kNoInternetImage)),
            70.0.heightSizeBox,
            Text(
              "No internet connection!",
              textAlign: TextAlign.center,
              style: bodyTextStyle.copyWith(
                color: kNileBlueColor,
                fontSize: 28.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            12.0.heightSizeBox,
            Text(
              "It seems like you are offline. Please make sure you are connected to the internet...",
              textAlign: TextAlign.center,
              style: bodyTextStyle.copyWith(
                color: kSlateGrayColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
            20.0.heightSizeBox,
            CustomButton(
              text: "Refresh",
              onPressed: () {
                GoRouter.of(context).go(AppRoutes.splashPath);
                // Get.offAll(const SplashView());
              },
            ),
            140.0.heightSizeBox,
          ],
        ),
      ),
    );
  }
}
