import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class NearbyMutualFriendsDialog extends StatelessWidget {
  const NearbyMutualFriendsDialog(
      {super.key,
      required this.title,
      required this.subTitle,
      required this.currentUserId,
      required this.listOfMutualFriends});

  final String title;
  final String subTitle;
  final List<ListOfMutualFriends> listOfMutualFriends;
  final int currentUserId;
  static double userTileHeight = 85;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, model, child) => Padding(
        padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 20.w),
        child: Scaffold(
          backgroundColor: kTransparentColor,
          body: Center(
            child: Container(
              width: 335.w,
              height: (110 + userTileHeight * listOfMutualFriends.length).h,
              padding: EdgeInsets.only(left: 30.w, right: 30.w, top: 24.h),
              decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(20.r)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildHeader(context),
                  buildSubHeadingWidget(context),
                  SizedBox(height: 15.h),
                  buildListViewWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Expanded buildListViewWidget() {
    return Expanded(
      child: ListView.builder(
          itemCount: listOfMutualFriends.length,
          shrinkWrap: true,
          physics: const BouncingScrollPhysics(),
          itemBuilder: (BuildContext context, int index) {
            ///
            Target user = currentUserId == listOfMutualFriends[index].target.id
                ? listOfMutualFriends[index].source
                : listOfMutualFriends[index].target;

            return ResponsesListTile(
              mutualFriendsCount: listOfMutualFriends[index]
                      .listOfMutualFriendsOfFriend
                      ?.length ??
                  0,
              user: user,
            );
          }),
    );
  }

  buildSubHeadingWidget(BuildContext context) {
    return Text(
      subTitle,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: kGreyTextColor,
            letterSpacing: -0.28,
          ),
    );
  }

  Row buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 18.sp,
              color: kSquidInkColor,
              height: 21.78.toFigmaHeight(18)),
        ),
        SizedBox(width: 10.w),
        CircleAvatar(
          backgroundColor: kAtomicTangerineColor,
          radius: 10.r,
          child: Text(
            listOfMutualFriends.length.toString(),
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: kDimWhiteColor),
          ),
        ),
        Expanded(child: Container()),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => GoRouter.of(context).pop(),
        ),
      ],
    );
  }
}

class ResponsesListTile extends StatelessWidget {
  const ResponsesListTile(
      {super.key, required this.mutualFriendsCount, required this.user});
  final Target user;
  final int mutualFriendsCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: () {
            if (user.id != locator<AuthService>().userProfile?.id &&
                user.id != 0) {
              // Get.to(FriendsProfileView(userId: user.id.validateNull));
              if (GoRouter.of(context).canPop()) {
                GoRouter.of(context).pop();
              }
              GoRouter.of(context).push(
                  AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
                  extra: {"userId": user.id});
            }
          },
          contentPadding: EdgeInsets.zero,
          leading: Container(
            height: 40.h,
            width: 40.w,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
            child: NetworkImageWidget(
                url: user.imageUrl.validateNull,
                // 'https://www.seekpng.com/png/detail/258-2585262_girl-with-laptop-png.png',
                height: 40.h,
                width: 40.w),
          ),
          title: Text(
              "${user.firstName.validateNull} ${user.lastName.validateNull}"),
          subtitle: Text('$mutualFriendsCount mutuals friends'),
        ),
        const Divider(
          height: 0,
          color: kCyanBlueColor,
        ),
      ],
    );
  }
}
