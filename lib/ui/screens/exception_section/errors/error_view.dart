import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/screens/splash/splash_view_model.dart';

class CustomErrorHandler extends StatelessWidget {
  const CustomErrorHandler(
      {super.key,
      required this.lottie,
      required this.title,
      required this.subtitle,
      this.isUnderMaintenance = false});
  final String lottie, title, subtitle;
  final bool isUnderMaintenance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(child: SizedBox()),
              Lottie.asset(
                lottie,
                width: 260.h,
                height: 260.w,
                addRepaintBoundary: false,
                fit: BoxFit.cover,
              ),
              30.0.heightSizeBox,
              Text(
                title,
                textAlign: TextAlign.center,
                style: bodyTextStyle.copyWith(
                  color: kNileBlueColor,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              20.0.heightSizeBox,
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: bodyTextStyle.copyWith(
                  color: kNileBlueColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w200,
                ),
              ),
              40.0.heightSizeBox,
              CustomButton(
                text: isUnderMaintenance ? "Close" : "Refresh",
                onPressed: () {
                  if (isUnderMaintenance) {
                    exit(0);
                  } else {
                    // Reset splash initialization before navigating
                    SplashViewModel.resetInitialization();
                    GoRouter.of(context).go(AppRoutes.splashPath);
                    // Get.offAll(const SplashView());
                  }
                },
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
  }
}
