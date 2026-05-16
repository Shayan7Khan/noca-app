import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/other/search_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TermConditionsScreen extends StatelessWidget {
  const TermConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SingleChildScrollView(
        child: Column(children: [
          const CustomSearchBar(),
          Container(
            decoration: BoxDecoration(
                color: kWhiteColor, borderRadius: BorderRadius.circular(8.r)),
            margin: EdgeInsets.all(14.h),
            padding:
                EdgeInsets.only(left: 18.w, top: 21.h, right: 18, bottom: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildHeader(context),
                12.0.heightSizeBox,
                buildDescriptionWidget(),
                19.0.heightSizeBox,
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget buildDescriptionWidget() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Text(
        "Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam, eaque ipsa quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt explicabo. "
        '\n\nNemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia consequuntur magni dolores eos qui ratione voluptatem sequi nesciunt. '
        '\n\nNeque porro quisquam est, qui dolorem ipsum quia dolor sit amet, consectetur.',
        style: bodyTextStyle.copyWith(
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
          onPressed: () {
            GoRouter.of(context).pop();
          },
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 16,
          ),
        ),
        Text(
          "Terms and Conditions",
          style: bodyTextStyle.copyWith(
            color: kNileBlueColor,
            fontSize: 18.sp,
          ),
        ),
      ],
    );
  }
}
