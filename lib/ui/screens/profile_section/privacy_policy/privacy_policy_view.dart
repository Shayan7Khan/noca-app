import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/search_bar.dart';
import 'package:noca/ui/screens/profile_section/privacy_policy/privacy_policy_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => PrivacyPolicyViewModel(),
      child: Consumer<PrivacyPolicyViewModel>(
        builder: (context, model, child) => Scaffold(
          backgroundColor: kBackgroundColor,
          body: SingleChildScrollView(
            child: Column(
              children: [
                const CustomSearchBar(),
                Container(
                  decoration: BoxDecoration(
                      color: kWhiteColor,
                      borderRadius: BorderRadius.circular(8.r)),
                  margin: EdgeInsets.all(14.h),
                  padding: EdgeInsets.only(
                      left: 18.w, top: 21.h, right: 18, bottom: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildHeader(context),
                      12.0.heightSizeBox,
                      buildDescriptionWidget(context),
                      19.0.heightSizeBox,
                      buildButtonWidget(
                        "${AppRoutes.profilePath}${AppRoutes.termAndConditionPath}",
                        context,
                        imageUrl: kTermImage,
                        title: 'Terms and Conditions',
                      ),
                      19.0.heightSizeBox,
                      buildButtonWidget(
                        "${AppRoutes.profilePath}${AppRoutes.dataUsagePath}",
                        context,
                        imageUrl: kUsageImage,
                        title: 'Data usage policy',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDescriptionWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Text(
        "Sed ut perspiciatis undef omnios site nat's error sit voluptatem accusation doloremque laudanum, total rem aperies, eagle pisa quae ab lilo inventors veritas et quasi architects beaten vitae dicta sung explicable. "
        '\n\nNebo enid ipsum voluptatem quia volutes sit aspirator aut doit aut fugit, sed quia consequently magna dolores eos qui rationed voluptatem sequin nescient. '
        '\n\nEndue porno nunquam est, qui dolores ipsum quia dolor sit amen, consenter.',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: kBlackColor,
              fontWeight: FontWeight.w200,
              letterSpacing: -0.28,
              fontSize: 16.sp,
              height: 1.5,
            ),
      ),
    );
  }

  Row buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          padding: EdgeInsets.only(right: 0.w),
          onPressed: () => GoRouter.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 16,
          ),
        ),
        Text(
          "Privacy Policy",
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: kNileBlueColor,
                fontSize: 18.sp,
              ),
        ),
      ],
    );
  }

  ElevatedButton buildButtonWidget(String path, BuildContext context,
      {required String title, required String imageUrl}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: kWhiteColor,
        maximumSize: Size(335.w, 50.h),
        padding: EdgeInsets.zero,
      ),
      onPressed: () => GoRouter.of(context).push(path),
      //  Get.to(nextScreen),
      child: Container(
        height: 50.h,
        width: 335.w,
        padding: EdgeInsets.only(left: 18.w, right: 21.w),
        decoration: BoxDecoration(
          color: kPlatinumColor,
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          children: [
            Image.asset(imageUrl, height: 16.h, width: 16.w),
            SizedBox(width: 12.w),
            Text(
              title,
              style: bodyTextStyle.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w200,
                  color: kBlackColor,
                  height: 1.6),
            ),
            const Expanded(child: SizedBox()),
            const Icon(Icons.arrow_forward_ios, size: 14, color: kBlackColor)
          ],
        ),
      ),
    );
  }
}
