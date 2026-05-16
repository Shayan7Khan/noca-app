import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:google_fonts/google_fonts.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/figma_dimension.dart';

@immutable
class AppThemes {
  /// `[SystemUiOverlayStyle]` for common ui`
  SystemUiOverlayStyle commonUi(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;

    return SystemUiOverlayStyle(
      statusBarColor: kWhiteColor,
      statusBarBrightness: brightness,
      systemNavigationBarColor: kWhiteColor,
      statusBarIconBrightness: brightness,
      systemNavigationBarIconBrightness: brightness,
    );
  }

  /// `[SystemUiOverlayStyle]` for common ui`
  SystemUiOverlayStyle authUi(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return SystemUiOverlayStyle(
      statusBarColor: kWhiteColor,
      statusBarBrightness: brightness,
      systemNavigationBarColor: kWhiteColor,
      statusBarIconBrightness: brightness,
      systemNavigationBarIconBrightness: brightness,
      systemNavigationBarDividerColor: kWhiteColor,
      systemStatusBarContrastEnforced: true,
    );
  }

  /// Dark Theme for `DarkMode`
  // ThemeData darkTheme() {
  //   return ThemeData(
  //     brightness: Brightness.light,
  //     primaryColor: AppColors.primaryDark,
  //     colorScheme: const ColorScheme.dark(
  //       brightness: Brightness.light,
  //       primary: AppColors.primaryDark,
  //       secondary: AppColors.primaryLight,
  //     ),
  //     scaffoldBackgroundColor: AppColors.scaffoldBgDark,
  //     visualDensity: VisualDensity.adaptivePlatformDensity,
  //     cardColor: AppColors.white,
  //     textTheme: TextTheme(
  //       displayMedium: TextStyle(
  //         color: AppColors.white,
  //         fontWeight: FontWeight.w700,
  //       ),
  //       displaySmall: TextStyle(
  //         color: AppColors.white,
  //         fontWeight: FontWeight.w400,
  //       ),
  //       labelMedium: TextStyle(
  //         color: AppColors.fieldDarkColor,
  //         fontWeight: FontWeight.w700,
  //       ),
  //       labelSmall: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.white,
  //       ),
  //       labelLarge: TextStyle(
  //         fontWeight: FontWeight.w600,
  //         color: AppColors.primaryDark,
  //       ),
  //       bodySmall: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.white,
  //       ),
  //       bodyMedium: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.black,
  //       ),
  //       bodyLarge: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.charlestonGreenColor,
  //       ),
  //       displayLarge: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.black,
  //       ),
  //       titleLarge: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.primaryDark,
  //       ),
  //       titleMedium: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.slateGreyColor,
  //       ),
  //       titleSmall: TextStyle(
  //         fontWeight: FontWeight.w700,
  //         color: AppColors.quickSilverColor,
  //       ),
  //     ),
  //   );
  // }

  /// Light Theme for `LightMode`
  ThemeData lightTheme() {
    return ThemeData(
        // fontFamily: "inter",
        cardColor: kWhiteColor,
        canvasColor: kWhiteColor,
        primaryColor: kCoralColor,
        brightness: Brightness.light,
        // dialogBackgroundColor: kWhiteColor,
        // scaffoldBackgroundColor: kScaffoldColor,
        dividerColor: kCyanBlueColor,
        dividerTheme: const DividerThemeData(color: kCyanBlueColor),
        visualDensity: VisualDensity.adaptivePlatformDensity,

        ///input fields
        inputDecorationTheme: InputDecorationTheme(
          fillColor: kWhiteColor,
          hintStyle: TextStyle(
            //fontfamily: 'Inter',
            fontSize: 14.sp,
            fontWeight: FontWeight.w200,
            height: 1.3,
            color: kTextFieldColor.withValues(alpha: 0.3),
            decorationColor: kTransparentColor,
          ),
          enabledBorder: outlineBorder,
          border: outlineBorder,
          focusedBorder: outlineBorder.copyWith(
            borderSide: const BorderSide(color: kCoralColor),
          ),
        ),

        ///text button
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
              // button text color
              foregroundColor: kCoralColor),
        ),

        ///color scheme
        colorScheme: const ColorScheme.light(
          primary: kCoralColor,
          secondary: kMidnightGreenColor,
          brightness: Brightness.light,
          onPrimary: kWhiteColor,
        ),

        ///icon
        iconTheme: const IconThemeData(color: kNileBlueColor),

        ///dialog
        dialogTheme: DialogTheme(
          backgroundColor: kWhiteColor,
          contentTextStyle: bodyTextStyle.copyWith(
            letterSpacing: -0.2,
            fontWeight: FontWeight.w600,
            color: kNileBlueColor,
            fontSize: 12.sp,
          ),
        ),

        ///text theme here
        textTheme: GoogleFonts.interTextTheme(
          TextTheme(
            ///display
            displayLarge: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: kSquidInkColor,
              height: 21.78.toFigmaHeight(18),
              fontSize: 18.sp,
            ),
            displayMedium: TextStyle(
              color: kBlackColor,
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
              letterSpacing: -0.2,
              height: 1.2,
            ),
            displaySmall: TextStyle(
                color: kBlackColor,
                fontWeight: FontWeight.w400,
                fontSize: 14.sp,
                height: 1.3.h),

            ///label
            labelMedium: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: kSquidInkColor,
            ),
            labelSmall: TextStyle(
              fontWeight: FontWeight.w700,
              color: kBlackColor,
              fontSize: 14.sp,
            ),
            labelLarge: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
              color: kBlackColor,
            ),

            ///body done
            bodySmall: GoogleFonts.inter(
              fontSize: 12.sp,
              color: kShadowBlueColor,
              fontWeight: FontWeight.w400,
              height: 14.52.toFigmaHeight(12),
            ),

            bodyMedium: GoogleFonts.inter(
              fontSize: 14.sp,
              color: kNileBlueColor,
              fontWeight: FontWeight.w400,
              height: 18.0.toFigmaHeight(14),
            ),
            bodyLarge: GoogleFonts.inter(
              fontSize: 16.sp,
              letterSpacing: -0.28,
              color: kNileBlueColor,
              fontWeight: FontWeight.w400,
              height: 26.0.toFigmaHeight(16),
            ),

            ///title
            titleLarge: const TextStyle(),
            titleMedium: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              height: 20.0.toFigmaHeight(14),
              letterSpacing: -0.2,
              color: subtitleColor,
            ),
            titleSmall: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              height: 2,
              letterSpacing: -0.2,
              color: smallTitleColor,
            ),

            ///heading large done
            headlineSmall: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: kAtomicTangerineColor,
              height: 27.5.toFigmaHeight(22),
            ),
            headlineMedium: TextStyle(
              fontSize: 24.sp,
              color: kNileBlueColor,
              fontWeight: FontWeight.w600,
              height: 29.05.toFigmaHeight(24),
            ),
            headlineLarge: TextStyle(
              fontSize: 28.sp,
              color: kNileBlueColor,
              fontWeight: FontWeight.w600,
              height: 33.89.toFigmaHeight(28),
            ),
          ),
        ));
  }
}
