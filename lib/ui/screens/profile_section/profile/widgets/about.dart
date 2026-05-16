import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view_model.dart';

class ProfileAboutSection extends StatelessWidget {
  final ProfileViewModel viewModel;

  const ProfileAboutSection({super.key, required this.viewModel});
  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: CustomScrollBehavior(),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 14.w),
              padding: EdgeInsets.all(14.h),
              decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(8.r),
                    bottomRight: Radius.circular(8.r),
                  )),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionTitle("My Cities", kHomeImage, context),
                  customSizedBox(),
                  ShowCityList(
                    title: "HomeTown",
                    places: viewModel.user.homeTowns,
                    icon: kHomeImage,
                  ),
                  customSizedBox(),
                  const Divider(
                    height: 0,
                    color: kCyanBlueColor,
                  ),
                  customSizedBox(),
                  buildSectionTitle("Schools", kCollegeImage, context),
                  customSizedBox(),
                  // ShowCityList(
                  //   title: "School",
                  //   places: [],
                  //   icon: kCollegeImage,
                  // ),
                  (viewModel.user.schools ?? []).isEmpty
                      ? const ShowCityList(
                          title: "",
                          places: [],
                          icon: '',
                        )
                      : ListView.separated(
                          separatorBuilder: (BuildContext context, int index) =>
                              8.0.heightSizeBox,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: viewModel.user.schools?.length ?? 0,
                          padding: EdgeInsets.zero,
                          itemBuilder: (BuildContext context, int index) =>
                              Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                viewModel.user.schools?[index].schoolName ?? "",
                                style: GoogleFonts.poppinsTextTheme()
                                    // Theme.of(context)
                                    //     .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      overflow: TextOverflow.ellipsis,
                                      height: 19.5 / 13,
                                    ),
                              ),
                              Text(
                                viewModel.user.schools?[index].degree ?? "",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      overflow: TextOverflow.ellipsis,
                                      height: 18 / 12,
                                    ),
                              ),
                            ],
                          ),
                        ),

                  customSizedBox(),
                  const Divider(
                    height: 0,
                    color: kCyanBlueColor,
                  ),
                  customSizedBox(),
                  buildSectionTitle("Jobs", kWorkImage, context),
                  customSizedBox(),

                  (viewModel.user.works).isEmpty
                      ? const ShowCityList(
                          title: "",
                          places: [],
                          icon: '',
                        )
                      : ListView.separated(
                          separatorBuilder: (BuildContext context, int index) =>
                              8.0.heightSizeBox,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: (viewModel.user.works).length,
                          padding: EdgeInsets.zero,
                          itemBuilder: (BuildContext context, int index) =>
                              Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                viewModel.user.works[index].company,
                                style: GoogleFonts.poppinsTextTheme()
                                    // Theme.of(context)
                                    //     .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      overflow: TextOverflow.ellipsis,
                                      height: 19.5 / 13,
                                    ),
                              ),
                              Text(
                                viewModel.user.works[index].job,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      overflow: TextOverflow.ellipsis,
                                      height: 18 / 12,
                                    ),
                              ),
                            ],
                          ),
                        ),
                  // ShowCityList(
                  //   title: "Works",
                  //   places: [],
                  //   icon: kWorkImage,
                  // ),
                  customSizedBox(),
                ],
              ),
            ),
            8.0.heightSizeBox,
            Container(
                margin: EdgeInsets.symmetric(horizontal: 14.w),
                padding: EdgeInsets.all(14.h),
                decoration: BoxDecoration(
                    color: kWhiteColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8.r),
                      bottomRight: Radius.circular(8.r),
                    )),
                child: Column(
                  children: [
                    // const Divider(color: kBlackColor),
                    customSizedBox(),
                    buildSectionTitle("Interests", '', context),
                    customSizedBox(),
                    (viewModel.user.interests ?? []).isNotEmpty
                        ? InterestItemsList(
                            interests:
                                (viewModel.user.interests ?? []).validateNull)
                        : buildNoInterest(),
                  ],
                ))
          ],
        ),
      ),
    );
  }

  Widget buildSectionTitle(String title, String icon, BuildContext context) {
    return Row(
      children: [
        if (icon.isNotEmpty)
          Container(
              height: 36.h,
              width: 36.w,
              decoration: const ShapeDecoration(
                color: kCyanBlueColor,
                shape: CircleBorder(),
              ),
              child: Center(
                  child: Image(
                      image: AssetImage(icon), width: 18.w, height: 18.h))),
        SizedBox(width: 8.w),
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: kSquidInkColor),
        ),
      ],
    );
  }

  Widget buildNoInterest() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: LottieAnimationWidget(
        file: kLottieHobbies,
        description: "You have no interests",
        height: 120.h,
        width: 120.w,
      ),
    );
  }

  SizedBox customSizedBox() => SizedBox(height: 14.h);
}

class ShowCityList extends StatelessWidget {
  final String title;
  // final List<String> list;
  final List<UserPlace>? places;
  final String icon;

  const ShowCityList({
    super.key,
    required this.title,
    // required this.list,
    required this.places,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) {
      return buildCityContainer(title, "not added", icon, context);
    }
    return Wrap(
      spacing: 20.w,
      runSpacing: 14.h,
      children: List.generate(
        places?.length ?? 0,
        (index) => buildCityContainer(
            title, places?[index].placeName ?? "", icon, context),
      ),
    );
  }

  Widget buildCityContainer(
      String title, String subtitle, String iconUrl, BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
          color: kCyanBlueColor, borderRadius: BorderRadius.circular(50.r)),
      child: Text(
        subtitle.validateNull,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kNileBlueColor,
              fontWeight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
            ),
      ),
    );
  }
}

class InterestItemsList extends StatelessWidget {
  final List<InterestModel> interests;

  const InterestItemsList({super.key, required this.interests});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      runAlignment: WrapAlignment.end,
      spacing: 10.w,
      runSpacing: 14.h,
      children: List.generate(
        interests.length,
        (index) => buildInterestItem(
          interests[index].imageUrl.validateNull,
          interests[index].title.validateNull,
        ),
      ),
    );
  }

  Widget buildInterestItem(String imageUrl, String interest) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 14.w),
      decoration: BoxDecoration(
        color: kCyanBlueColor,
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: 14.w,
            height: 30.h,
            child: CachedNetworkSVGImage(
              imageUrl,
              width: 14.w,
              height: 30.h,
            ),
            // Image.network(
            //   imageUrl,
            //   width: 14.w,
            //   height: 30.h,
            //   errorBuilder: (BuildContext context, Object exception,
            //       StackTrace? stackTrace) {
            //     return Container();
            //   },
            // ),
          ),
          SizedBox(width: 7.w),
          Text(
            interest,
            style:
                bodyTextStyle.copyWith(fontSize: 12.sp, color: kNileBlueColor),
          ),
        ],
      ),
    );
  }
}
