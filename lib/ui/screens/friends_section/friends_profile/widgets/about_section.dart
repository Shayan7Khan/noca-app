import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/mutual_friends_widget.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/friends_profile_view_model.dart';

class UserAboutSection extends StatelessWidget {
  const UserAboutSection({
    super.key,
    required this.viewModel,
    // required this.friendsLocation
  });
  final FriendsProfileViewModel viewModel;
  // final FriendsLocation friendsLocation;

  @override
  Widget build(BuildContext context) {
    FriendsUserDataModel user =
        viewModel.profileResponse?.userProfile?.userData ??
            FriendsUserDataModel.emptyObject();
    return SingleChildScrollView(
      physics:
          const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 14.w),
            padding: EdgeInsets.all(14.h),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildSectionTitle("Last Location", kWorldImage, context),
                // "${user.firstName}'s Last Location", kWorldImage, context),
                customSizedBox(),
                // Check if location data exists and has meaningful coordinates
                _buildLocationText(viewModel, context),
                customSizedBox(),
                const Divider(
                  color: kCyanBlueColor,
                ),
                customSizedBox(),
                buildSectionTitle("Hometowns", kHomeImage, context),
                // "${user.firstName}'s Hometowns", kHomeImage, context),
                customSizedBox(),
                ShowCityList(
                    title: "HomeTown",
                    list: user.hometowns ?? [],
                    icon: kHomeImage),
                customSizedBox(),
                const Divider(
                  color: kCyanBlueColor,
                ),
                customSizedBox(),
                buildSectionTitle("Schools", kCollegeImage, context),
                // "${user.firstName}'s Schools", kCollegeImage, context),
                customSizedBox(),
                // const ShowCityList(title: "School", list: [], icon: kCollegeImage),
                user.schools.isEmpty
                    ? Text(
                        "not added",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kNileBlueColor,
                              fontWeight: FontWeight.w500,
                              overflow: TextOverflow.ellipsis,
                            ),
                      )
                    : ListView.separated(
                        separatorBuilder: (context, index) => 8.0.heightSizeBox,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: user.schools?.length ?? 0,
                        padding: EdgeInsets.zero,
                        itemBuilder: (BuildContext context, int index) =>
                            Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.schools?[index].schoolName ?? "",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      height: 19.5 / 13,
                                      fontSize: 13.sp),
                            ),
                            Text(
                              user.schools?[index].degree ?? "",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xff0D0F23),
                                      height: 18 / 12,
                                      fontSize: 12.sp),
                            ),
                          ],
                        ),
                      ),

                customSizedBox(),
                const Divider(
                  color: kCyanBlueColor,
                ),
                customSizedBox(),
                buildSectionTitle("Jobs", kWorkImage, context),
                // buildSectionTitle("${user.firstName}'s Jobs", kWorkImage, context),
                customSizedBox(),
                // const ShowCityList(title: "Works", list: [], icon: kWorkImage),

                user.works.isEmpty
                    ? Text(
                        "not added",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kNileBlueColor,
                              fontWeight: FontWeight.w500,
                              overflow: TextOverflow.ellipsis,
                            ),
                      )
                    : ListView.separated(
                        separatorBuilder: (context, index) => 8.0.heightSizeBox,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: user.works.length,
                        padding: EdgeInsets.zero,
                        itemBuilder: (BuildContext context, int index) =>
                            Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.works[index].company,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      height: 19.5 / 13,
                                      fontSize: 13.sp),
                            ),
                            Text(
                              user.works[index].job,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xff0D0F23),
                                      height: 18 / 12,
                                      fontSize: 12.sp),
                            ),
                          ],
                        ),
                      ),

                customSizedBox(),
                buildMutualFriendsWidget(context),
              ],
            ),
          ),
          12.0.h.heightSizeBox,
          if (user.interests.isNotEmpty)
            Container(
                width: MediaQuery.of(context).size.width,
                margin: EdgeInsets.symmetric(horizontal: 14.w),
                padding: EdgeInsets.all(14.h),
                decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const Divider(color: kCyanBlueColor,),
                      customSizedBox(),
                      buildBodyText("Interests"),
                      customSizedBox(),
                      user.interests.isNotEmpty
                          ? InterestItemsList(
                              interests: user.interests.validateNull)
                          : buildNoInterest(),
                    ]))
        ],
      ),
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

  Widget buildMutualFriendsWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(
          color: kCyanBlueColor,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            buildBodyText("Friends"),
            if (viewModel.listOfMutualFriends.isNotEmpty)
              buildSeeAllButtonWidget(context),
          ],
        ),
        if (viewModel.listOfMutualFriends.isNotEmpty)
          MutualFriendsWidget(
            listOfMutualFriends: viewModel.listOfMutualFriends.validateNull,
            userProfileId: viewModel.targetUserId,
          ),
        if (viewModel.listOfMutualFriends.isEmpty)
          Text("No mutual friends",
              style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget buildSeeAllButtonWidget(BuildContext context) {
    return TextButton(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () {
          GoRouter.of(context).push(AppRoutes.mutualFriendsPath, extra: {
            "mutualList": viewModel.listOfMutualFriends.validateNull,
            "friends": viewModel.userData,
          });
          // Get.to(MutualFriendView(
          //   mutualList: viewModel.listOfMutualFriends.validateNull,
          //   friend: viewModel.userData,
          // ));

          ///new user friends screen
        },
        child: Text(
          "See All",
          style: TextStyle(
              fontSize: 12.sp,
              color: kPrimaryColor,
              decoration: TextDecoration.underline),
        ));
  }

  Widget buildBodyText(String text) {
    return Text(
      text,
      style: bodyTextStyle.copyWith(color: kNileBlueColor, fontSize: 14.sp),
    );
  }

  /// Builds the location text widget with proper fallback message
  Widget _buildLocationText(
      FriendsProfileViewModel viewModel, BuildContext context) {
    final location = viewModel.profileResponse?.userProfile?.location;

    // Check if location exists and has meaningful coordinates
    if (location == null ||
        location.latitude == null ||
        location.longitude == null ||
        location.latitude == 0.0 ||
        location.longitude == 0.0 ||
        (location.name == null || location.name!.isEmpty)) {
      return Text(
        "No location available",
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kNileBlueColor,
              fontWeight: FontWeight.w200,
              // fontStyle: FontStyle.italic,
            ),
      );
    }

    // Show the actual location name
    return Text(
      location.name ?? "No location available",
      maxLines: 2,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: kNileBlueColor,
            fontWeight: FontWeight.w200,
            overflow: TextOverflow.ellipsis,
          ),
    );
  }

  SizedBox customSizedBox() {
    return SizedBox(height: 14.h);
  }
}

class ShowCityList extends StatelessWidget {
  final String title;
  final List<UserPlace> list;
  final String icon;

  const ShowCityList({
    super.key,
    required this.title,
    required this.list,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return buildCityContainer(title, "not added", icon, context);
    }
    return Wrap(
      spacing: 20.w,
      runSpacing: 14.h,
      children: List.generate(
        list.length,
        (index) =>
            buildCityContainer(title, list[index].placeName, icon, context),
      ),
    );
  }

  Widget buildCityContainer(
      String title, String subtitle, String iconUrl, BuildContext context) {
    return Container(
      // height: 48.h,
      // width: 132.w,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
          color: kCyanBlueColor, borderRadius: BorderRadius.circular(50.r)),
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Text(
            // subtitle.capitalize.validateNull,
            subtitle.validateNull,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kNileBlueColor,
                  fontWeight: FontWeight.w200,
                  overflow: TextOverflow.ellipsis,
                ),
          )
          // .animate(
          //     // delay: const Duration(milliseconds: 600),
          //     onPlay: (controller) => controller.repeat(
          //         reverse: true, period: const Duration(seconds: 2)))
          // .fadeIn(),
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
              )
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
