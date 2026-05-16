import 'dart:io';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';

class WelcomeView extends StatefulWidget {
  const WelcomeView({super.key});

  @override
  State<WelcomeView> createState() => _WelcomeViewState();
}

class _WelcomeViewState extends State<WelcomeView> {
  @override
  void initState() {
    print('🔍 Welcome Screen - initState called');
    clearLocalData();
    super.initState();
  }

  clearLocalData() async {
    print('🔍 Welcome Screen - clearLocalData called');
    await HiveBoxes().deleteAllBoxes();
    print('🔍 Welcome Screen - clearLocalData completed');
  }

  @override
  Widget build(BuildContext context) {
    return AuthUi(
      child: Scaffold(
        body: Stack(
          alignment: Alignment.topCenter,
          children: [
            ///background image and overlay
            const CustomImageContainer(
                image: "$kWelcomeUrl/new_background_image.png"),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  const Spacer(),

                  ///app logo noca
                  Image.asset(kAppLogoImage, width: 200.w, height: 54.h),
                  SizedBox(height: 120.h),

                  ///lets connect
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(kNocaWhiteLogo, width: 28.w, height: 29.h),
                      // 10.0.widthSizeBox,
                      Flexible(
                        child: AutoSizeText(
                          kNaturalTM,
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(color: kWhiteColor),
                          maxLines: 2,
                          minFontSize: 16.sp.toInt().toDouble(),
                          maxFontSize: Platform.isIOS
                              ? 20.sp.toInt().toDouble()
                              : 22.sp.toInt().toDouble(),
                          overflow: TextOverflow.ellipsis,
                          // Handle long text gracefully
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),

                  ///description
                  Center(
                    child: Text(
                      kAuthDescription,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: kWhiteColor,
                          ),
                    ),
                  ),
                  SizedBox(height: 110.h),
                  // Spacer(),

                  ///button
                  CustomButton(
                      text: kCreateAnAccount,
                      onPressed: () =>
                          GoRouter.of(context).go(AppRoutes.signupPath)),
                  SizedBox(height: 15.h),

                  ///signin text
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: RichText(
                      text: TextSpan(
                        text: kAlreadyHaveAccount,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: kWhiteColor,
                              fontWeight: FontWeight.w500,
                            ),
                        children: [
                          TextSpan(
                            text: kSignIn,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: kSandyBrownColor,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                  height: 1.5,
                                  decorationColor: kSandyBrownColor,
                                ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                print(
                                    '🔍 Welcome Screen - Login button tapped');
                                print(
                                    '🔍 Welcome Screen - Navigating to: ${AppRoutes.loginPath}');
                                GoRouter.of(context).push(AppRoutes.loginPath);
                                print(
                                    '🔍 Welcome Screen - Navigation call completed');
                              },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // const Spacer(),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomImageContainer extends StatelessWidget {
  final String? image;
  const CustomImageContainer({super.key, this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
          image: DecorationImage(
              fit: BoxFit.cover, image: AssetImage(image.validateNull))),
    );
  }
}
