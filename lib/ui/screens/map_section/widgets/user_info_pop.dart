import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/map_pop_up_info_model.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';

class MapUserInfoPop extends StatelessWidget {
  const MapUserInfoPop({
    super.key,
    required this.info,
    required this.onPop,
  });

  final MapPopUpInfoData info;
  final VoidCallback onPop;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          print("onTap");
          onPop();
          context.pop();
        },
        child: Container(
          color: Colors.transparent,
          child: Container(
            width: .4.sw,
            // height: 200.h,
            margin: EdgeInsets.only(top: 250.w, right: 30.w, left: 40.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r),
              // color: kWhiteColor,
            ),
            child: ListView(
              shrinkWrap: true,
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                buildHeader(context),
                buildDivider(),
                buildBody(context),
              ],
            ),
          ),
        ));
  }

  Divider buildDivider() => const Divider(
        height: 0,
        thickness: 1.0,
        color: kCyanBlueColor,
      );

  Widget buildHeader(BuildContext context) {
    return Container(
      height: 58.h,
      width: 122.w,
      padding: EdgeInsets.only(left: 15.w, top: 5.h, bottom: 5.h),
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: kCaribbeanCurrentColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(5.r),
          topRight: Radius.circular(5.r),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                3.0.heightSizeBox,
                SizedBox(
                  width: 130.w,
                  child: Text(
                    "${info.firstName?.trim()} ${info.lastName?.trim()}"
                        .validateNull,
                    overflow: TextOverflow.ellipsis,
                    style: bodyTextStyle1.copyWith(
                        fontSize: 12.sp, color: kWhiteColor, height: 1.67),
                  ),
                ),
                5.0.heightSizeBox,
                Row(
                  children: [
                    Image.asset(
                      getFriendsTypeIcon(
                          info.relation ?? FriendsRelation.unknown),
                      width: 12.w,
                      height: 9.h,
                      color: kWhiteColor.withValues(alpha: 0.5),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      getFriendsTypeText(
                          info.relation ?? FriendsRelation.unknown),
                      style: bodyTextStyle1.copyWith(
                        fontSize: 12.sp,
                        color: kWhiteColor.withValues(alpha: 0.5),
                        letterSpacing: -0.2,
                        height: 1.2,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          IconButton(
              icon: const Icon(
                Icons.close,
                color: kWhiteColor,
              ),
              onPressed: () {
                GoRouter.of(context).pop();
                onPop();
              }),
        ],
      ),
    );
  }

  Widget buildBody(BuildContext context) {
    return Container(
      padding:
          EdgeInsets.only(left: 10.w, top: 10.h, right: 15.w, bottom: 10.h),
      width: 128.w,
      color: kWhiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildWorkWidget(),
          SizedBox(height: 10.h),
          buildMutualFriendWidget(context),
          SizedBox(height: 16.h),
          Center(child: buildViewButton(context)),
        ],
      ),
    );
  }

  Widget buildWorkWidget() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CircleAvatar(
          radius: 14.r,
          backgroundColor: kPlatinumColor,
          child: Image(
            image: const AssetImage(kWorkImage),
            width: 12.w,
            height: 12.h,
          ),
        ),
        SizedBox(width: 15.w),
        Text(
          info.work.validateNull.isEmpty
              ? "Not added"
              : info.work!.first.job.validateNull.isEmpty
                  ? "Not added"
                  : info.work!.first.job.validateNull,
          style: bodyTextStyle.copyWith(
            color: kNileBlueColor,
            fontWeight: FontWeight.w400,
            fontSize: 12.sp,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget buildViewButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onPop();
        GoRouter.of(context).pushReplacement(
            AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
            extra: {"userId": info.id});
      },
      child: Container(
        height: 38.h,
        width: 138.h,
        margin: EdgeInsets.only(left: 10.w),
        decoration: BoxDecoration(
          color: kPlatinumColor,
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              kPerImage,
              width: 13.w,
              height: 13.h,
            ),
            SizedBox(width: 10.w),
            Text(
              "View Profile",
              style: bodyTextStyle.copyWith(
                color: kBlackColor,
                fontSize: 12.sp,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMutualFriendWidget(BuildContext context) {
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            if (info.listOfMutualFriends.validateNull.length >= 3 &&
                checkUser(2).imageUrl.isNotEmpty)
              Positioned(
                right: -35.w,
                child: buildFriendImage(checkUser(2).imageUrl.validateNull),
              ),
            if (info.listOfMutualFriends.validateNull.length >= 2 &&
                checkUser(1).imageUrl.isNotEmpty)
              Positioned(
                right: -20.w,
                child: buildFriendImage(checkUser(1).imageUrl.validateNull),
              ),
            // if (!isMe)
            info.listOfMutualFriends.validateNull.isNotEmpty
                ? buildFriendImage(checkUser(0).imageUrl.validateNull)
                : DefaultImageContainer(height: 28.h, width: 28.w),
          ],
        ),
        SizedBox(
            width: info.listOfMutualFriends.validateNull.length >= 2
                ? 25.w
                : info.listOfMutualFriends.validateNull.length >= 3
                    ? 35.w
                    : 15.w),
        // if (!isMe)
        info.listOfMutualFriends.validateNull.isNotEmpty
            ? Expanded(
                child: RichText(
                  text: TextSpan(
                    text: info.listOfMutualFriends.validateNull.length > 1
                        ? 'Friends with '
                        : 'Friend with ',
                    style: bodyTextStyle.copyWith(
                        color: kSlateGreyColor,
                        fontSize: 10.sp,
                        letterSpacing: -0.2),
                    children: <TextSpan>[
                      /// add touch to the text
                      TextSpan(
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            print("onTap");

                            ///
                            GoRouter.of(context).pushReplacement(
                                AppRoutes.friendsPath +
                                    AppRoutes.friendsProfilePath,
                                extra: {"userId": checkUser(0).id});
                          },
                        text: "${checkUser(0).firstName} ".capitalize,
                        style: bodyTextStyle.copyWith(
                            color: kNileBlueColor,
                            decoration: TextDecoration.underline,
                            fontSize: 10.sp,
                            letterSpacing: -0.2),
                      ),
                      if (info.listOfMutualFriends.validateNull.length >=
                          2) ...[
                        TextSpan(
                          text: "and ",
                          style: bodyTextStyle.copyWith(
                              color: kSlateGrayColor,
                              fontSize: 10.sp,
                              letterSpacing: -0.2),
                        ),
                        TextSpan(
                          text:
                              "${info.listOfMutualFriends.validateNull.length - 1} others.",
                          style: bodyTextStyle.copyWith(
                              color: kNileBlueColor,
                              fontSize: 10.sp,
                              letterSpacing: -0.2),
                        )
                      ]
                    ],
                  ),
                ),
              )
            : Text(
                "No Mutual",
                style: bodyTextStyle.copyWith(
                    color: kNileBlueColor,
                    fontSize: 12.sp,
                    letterSpacing: -0.2),
              ),
      ],
    );
  }

  Target checkUser(int index) {
    return info.id == info.listOfMutualFriends![index].target.id
        ? info.listOfMutualFriends![index].source
        : info.listOfMutualFriends![index].target;
  }

  Widget buildFriendImage(String url) {
    return Container(
      decoration: const BoxDecoration(
        color: kWhiteColor,
        // borderRadius: BorderRadius.circular(5.r),
        shape: BoxShape.circle,
      ),
      padding: EdgeInsets.all(1.w),
      child: NetworkImageWidget(
        width: 22.w,
        height: 22.h,
        url: url,
      ),
    );
  }

  getFriendsTypeIcon(FriendsRelation relation) {
    return info.friendsTypeIcon[relation];
  }

  getFriendsTypeText(FriendsRelation type) {
    switch (type) {
      case FriendsRelation.bestFriend:
        return "Best Friend";

      case FriendsRelation.friend:
        return "Friend";

      case FriendsRelation.friendOfFriend:
        return "Friend of Friend";

      default:
        return "unknown";
    }
  }
}
