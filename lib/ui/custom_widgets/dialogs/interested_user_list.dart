import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';

class InterestedFriendsDialogue extends StatefulWidget {
  const InterestedFriendsDialogue(
      {super.key,
      required this.title,
      required this.subTitle,
      required this.count,
      required this.interestedUsers,
      this.postId});

  final String title;
  final String subTitle;

  final int count;
  static double userTileHeight = 50;
  final int? postId;

  final List<TargetUser> interestedUsers;
  @override
  State<InterestedFriendsDialogue> createState() =>
      _InterestedFriendsDialogueState();
}

class _InterestedFriendsDialogueState extends State<InterestedFriendsDialogue> {
  @override
  void initState() {
    // getPostList();
    super.initState();
  }

  // PostResponseList? postResponseList;
  // DatabaseService dbService = locator<DatabaseService>();
  // Future<void> getPostList() async {
  //   if (widget.postId != null) {
  //     PostResponseList postResponseList1 =
  //         await dbService.getPostResponse(widget.postId!);
  //     setState(() {
  //       postResponseList = postResponseList1;
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 20.w),
      child: Scaffold(
        backgroundColor: kTransparentColor,
        body: Center(
          child: Container(
            height: 96 +
                InterestedFriendsDialogue.userTileHeight *
                    (widget.interestedUsers.length).h,
            decoration: BoxDecoration(
                color: kWhiteColor, borderRadius: BorderRadius.circular(20.r)),
            child: Stack(children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h, child: buildHeader(context)),
                    buildSubHeadingWidget(context),
                    SizedBox(height: 15.h),
                    (widget.interestedUsers).isEmpty
                        ? const SizedBox()
                        : buildListViewWidget(),
                  ],
                ),
              ),
              Positioned(
                top: 0.h,
                right: 0.w,
                child: Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () {
                        GoRouter.of(context).pop();
                      },
                      icon: Image.asset(
                        kCrossImage,
                        height: 20.h,
                        width: 20.w,
                      ),
                    )),
              )
              //
            ]),
          ),
        ),
      ),
    );
  }

  Expanded buildListViewWidget() {
    return Expanded(
      child: ListView.separated(
        itemCount: widget.interestedUsers.length,
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (BuildContext context, int index) {
          ///tile
          return ResponsesListTile(
            user: widget.interestedUsers[index],
          );
        },
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(height: 0),
      ),
    );
  }

  buildSubHeadingWidget(BuildContext context) {
    return Text(
      widget.subTitle,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: kGreyTextColor,
            fontSize: 12.sp,
            letterSpacing: -0.28,
          ),
    );
  }

  Row buildHeader(BuildContext context) {
    return Row(
      children: [
        Text(
          widget.title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 14.sp,
              color: kSquidInkColor,
              height: 19.6.h.toFigmaHeight(14)),
        ),
        SizedBox(width: 5.w),
        CircleAvatar(
          backgroundColor: kAtomicTangerineColor,
          radius: 10.r,
          child: Text(
            widget.count.toString(),
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: kDimWhiteColor),
          ),
        ),
      ],
    );
  }
}

class ResponsesListTile extends StatelessWidget {
  const ResponsesListTile({super.key, required this.user});
  final TargetUser user;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        GoRouter.of(context).pop();
        if (isCurrentProfileSelected()) {
          ///current user profile
          GoRouter.of(context).go(AppRoutes.profilePath);
        } else {
          ///friends of fiends profile
          GoRouter.of(context).push(
            AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
            extra: {
              "isRequestReceived": "false",
              "isRequested": "false",
              "userId": user.id,
            },
          );
        }
      },
      contentPadding: EdgeInsets.zero,
      leading: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
        child: NetworkImageWidget(
            url: user.imageUrl.validateNull,
            // 'https://www.seekpng.com/png/detail/258-2585262_girl-with-laptop-png.png',
            height: 40.h,
            width: 40.w),
      ),
      title: Text(
        "${user.firstName.validateNull} ${user.lastName.validateNull}",
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.w500),
      ),
      // subtitle: Text(isCurrentProfileSelected()
      //     ? "You"
      //     : '$mutualFriendsCount mutuals friends'),
    );
  }

  bool isCurrentProfileSelected() =>
      user.id == locator<AuthService>().userProfile?.id;
}
