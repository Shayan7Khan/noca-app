import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/src/extensions/string_extensions.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/animation/staggered_list_animation.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/screens/friends_section/friends/friends_view_model.dart';

class BestFriendListWidget extends StatelessWidget {
  const BestFriendListWidget({
    required this.model,
    super.key,
  });

  final FriendsViewModel model;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemExtent: 61.h,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: model.bestFriendList.length,
        itemBuilder: (context, index) => AnimationList(
            index: index,
            child: BestFriendWidget(
                imageUrl:
                    model.bestFriendList[index].friend.imageUrl.validateNull,
                name: "${model.bestFriendList[index].friend.firstName}",
                onTap: () {
                  GoRouter.of(context).push(
                      AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
                      extra: {
                        "userId": model.bestFriendList[index].friend.id,
                        "isRequestReceived": "false",
                        "isRequested": "false",
                      });
                })));
  }
}

class BestFriendWidget extends StatelessWidget {
  const BestFriendWidget(
      {super.key,
      required this.imageUrl,
      required this.name,
      required this.onTap});
  final String imageUrl;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          padding: const EdgeInsets.only(bottom: 0),
          visualDensity: const VisualDensity(vertical: -4),
          onPressed: onTap,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              imageUrl.isEmpty
                  ? DefaultImageContainer()
                  : NetworkImageWidget(
                      url: imageUrl,
                      height: 32.h,
                      width: 32.w,
                    ),
              Positioned(
                  top: -6.h,
                  right: 0.w,
                  child: Image.asset(kStarImage, width: 15.w, height: 15.h)),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        Text(
          name.capitalizeFirst.validateNull,
          style: bestFriendTextStyle.copyWith(
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
