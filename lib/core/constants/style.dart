import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';

final bodyTextStyle = TextStyle(
    color: kWhiteColor,
    letterSpacing: -0.2,
    fontSize: 14.sp,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w600);
final headingTextStyle = TextStyle(
  color: kWhiteColor,
  fontSize: 28.sp,
  height: 1.4,
  fontWeight: FontWeight.w600,
  fontFamily: 'Inter',
);
final subHeadingTextStyle = TextStyle(
    color: kWhiteColor,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    fontSize: 14.sp,
    height: 1.5);
final headTextStyle1 = TextStyle(
    color: kGreyTextColor,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    fontSize: 14.sp,
    letterSpacing: -0.2,
    height: 1.5);
final buttonTextStyle = TextStyle(
  color: kWhiteColor,
  fontFamily: 'Inter',
  fontWeight: FontWeight.w600,
  fontSize: 14.sp,
);
final bodyTextStyle1 = TextStyle(
  fontSize: 14.sp,
  fontWeight: FontWeight.w500,
  fontFamily: 'Inter',
  letterSpacing: -0.2,
  height: 1.2,
  color: kWhiteColor,
);
final OutlineInputBorder outlineBorder = OutlineInputBorder(
  borderRadius: BorderRadius.circular(10),
  borderSide: const BorderSide(color: kPlatinumColor, width: 1),
);

final connectDescriptionTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 16.sp,
  fontWeight: FontWeight.w400,
  color: kWhiteColor,
  // height:16/26,
  letterSpacing: -0.28,
);
final heading1TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 28.sp,
  fontWeight: FontWeight.w600,
  // height: 28 / 33,
  color: kHeading1Color,
);
final heading2TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  fontWeight: FontWeight.w400,
  // height: 14/16,
  color: kHeading2Color,
);
final headingDescription = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  fontWeight: FontWeight.w400,
  // height: 22.4 / 14,
  // height: 1.42,
  color: kHeadingDescriptionColor,
  letterSpacing: 0.1,
);
final heading3TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 18.sp,
  color: kNileBlueColor,
  fontWeight: FontWeight.w500,
  // height: 21.78 / 18,
);

final link1TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 16.sp,
  fontWeight: FontWeight.w500,
  height: 1.2, // 18/14
  color: kLink1Color,
);

final link2TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12.sp,
  fontWeight: FontWeight.w400,
  height: 18 / 12,
  color: kLink2Color,
);
final textFieldStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  fontWeight: FontWeight.w400,
  // height: 14 / 16,
  color: kTextFieldColor,
);
final labelTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  fontWeight: FontWeight.w400,
  height: 14 / 14,
  color: kGunMetalColor,
);
final button1TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  fontWeight: FontWeight.w700,
  height: 24 / 26,
  color: kButton1Color,
);
final button2TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12.sp,
  fontWeight: FontWeight.w500,
  // height: 10/12,
  color: kButton2Color,
);
final titleTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  fontWeight: FontWeight.w500,
  // height: 14/20,
  color: kTitleColor,
  letterSpacing: -0.2,
);
final subTitleTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12.sp,
  fontWeight: FontWeight.w400,
  // height: 14/12,
  color: kSubTitleColor,
);
final subTitle2TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontWeight: FontWeight.w400,
  fontSize: 10.sp,
  height: 12 / 10,
  color: kSubtitle2TextColor,
  letterSpacing: -0.2,
);
final body1TextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  fontWeight: FontWeight.w400,
  // height: 24/14,
  color: kBody1TextColor,
  letterSpacing: -0.2,
);

final audienceMenuTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 10.sp,
  fontWeight: FontWeight.w500,
  letterSpacing: -0.2,
  color: kAudienceMenuTextColor,
  // height: 20/10,
);
final postOptionTitleTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12.sp,
  fontWeight: FontWeight.w500,
  // height: 20/10,
  color: smallTitleColor,
  letterSpacing: -0.2,
);
final postOptionSubTitleTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12.sp,
  fontWeight: FontWeight.w500,
  // height: 20/10,
  color: subtitleColor,
  letterSpacing: -0.2,
);
final bestFriendTextStyle = TextStyle(
  fontFamily: 'Intel',
  fontSize: 10.sp,
  fontWeight: FontWeight.w400,
  letterSpacing: -0.2,
  // height: 1.5,
  color: kBestFriendTextColor,
);
final notificationDescriptionStyle = TextStyle(
  color: kNotificationDescriptionColor,
  fontSize: 12.sp,
  letterSpacing: 0.3,
  fontWeight: FontWeight.w600,
);
final chatTextStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14.sp,
  color: kChatTextColor,

  fontWeight: FontWeight.w400,
  // height: 20/14,
  letterSpacing: -0.2,
);
final postPreviewHeadingStyle = TextStyle(
  letterSpacing: -0.2,
  fontSize: 10.sp,
  fontFamily: 'Inter',
  fontWeight: FontWeight.w600,
  color: kPostPreviewColor,
);
final postPreviewTitleStyle = TextStyle(
  letterSpacing: -0.2,
  fontSize: 10.sp,
  fontFamily: 'Inter',
  fontWeight: FontWeight.w600,
  color: kPostTitleColor,
);
final eventPreviewTitleStyle = TextStyle(
  letterSpacing: 0.16,
  fontSize: 14.sp,
  fontFamily: 'Inter',
  fontWeight: FontWeight.w600,
  height: 1.21,
  color: kPostTitleColor,
);
final postPreviewSubtitleStyle = TextStyle(
  fontSize: 8.sp,
  color: kPostSubtitleColor,
  height: 1.3,
  letterSpacing: -0.2,
  fontWeight: FontWeight.w200,
);
final eventPreviewSubtitleStyle = TextStyle(
  fontSize: 14.sp,
  color: kPostSubtitleColor,
  height: 1.6,
  letterSpacing: -0.2,
  fontWeight: FontWeight.w400,
);

final eventPreviewHeadingStyle = TextStyle(
  letterSpacing: -0.2,
  fontSize: 12.sp,
  fontFamily: 'Inter',
  fontWeight: FontWeight.w500,
  color: kWhiteColor,
);

final friendRequestDescriptionStyle = TextStyle(
    color: kFriendRequestDescriptionColor,
    fontSize: 12.sp,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w500,
    height: 1.2);
final friendRequestSubtitle = TextStyle(
  fontWeight: FontWeight.w500,
  fontFamily: 'Inter',
  letterSpacing: -0.2,
  height: 1.2.h,
  fontSize: 10.sp,
  color: kFriendRequestSubTitleColor,
);

final defaultPinTheme = PinTheme(
  width: 52.w,
  height: 52.h,
  textStyle: TextStyle(
      letterSpacing: 0.2.sp,
      fontSize: 22.sp,
      color: kSpaceCadetColor,
      fontWeight: FontWeight.w700),
  decoration: BoxDecoration(
    color: kWhiteSmokeColor,
    border: Border.all(color: kDimWhiteColor),
    borderRadius: BorderRadius.circular(12),
  ),
);
