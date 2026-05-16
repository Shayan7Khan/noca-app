import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/post_response_list_res.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class UserListDialog extends StatefulWidget {
  const UserListDialog(
      {super.key,
      required this.title,
      required this.subTitle,
      required this.count,
      required this.listOfMutualFriends,
      this.postId});
  final String title;
  final String subTitle;
  final List<PostResponses> listOfMutualFriends;
  final int count;
  static double userTileHeight = 85;
  final int? postId;

  @override
  State<UserListDialog> createState() => _UserListDialogState();
}

class _UserListDialogState extends State<UserListDialog> {
  @override
  void initState() {
    getPostList();
    super.initState();
  }

  bool dataLoaded = true;
  PostResponseList? postResponseList;
  DatabaseService dbService = locator<DatabaseService>();

  Future<void> getPostList() async {
    // print(widget.postId ?? 0);
    if (widget.postId != null) {
      PostResponseList postResponseList1 =
          await dbService.getPostResponse(widget.postId!);
      setState(() {
        postResponseList = postResponseList1;
        dataLoaded = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomProgressIndicator(
      isLoading: dataLoaded,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 20.w),
        child: Scaffold(
          backgroundColor: kTransparentColor,
          body: Center(
            child: Container(
              width: 335.w,
              height: 110 +
                  UserListDialog.userTileHeight *
                      ((postResponseList?.body?.responses ?? []).isEmpty
                              ? widget.count.h
                              : (postResponseList?.body?.responses ?? [])
                                  .length)
                          .h,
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
                  (postResponseList?.body?.responses ?? []).isEmpty
                      ? const SizedBox()
                      : buildListViewWidget(),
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
      child: ListView.separated(
        itemCount: (postResponseList?.body?.responses ?? []).length,
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (BuildContext context, int index) {
          ///tile
          return ResponsesListTile(
            mutualFriendsCount: postResponseList
                    ?.body?.responses?[index].listOfMutualFriends?.length ??
                0,
            user: postResponseList?.body?.responses?[index].user ??
                User.dummyUser(),
          );
        },
        separatorBuilder: (BuildContext context, int index) => const Divider(
          height: 0,
          color: kCyanBlueColor,
        ),
      ),
    );
  }

  buildSubHeadingWidget(BuildContext context) {
    return Text(
      widget.subTitle,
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
          widget.title,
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
            (postResponseList?.body?.responses ?? []).isEmpty
                ? widget.count.toString()
                : (postResponseList?.body?.responses ?? []).length.toString(),
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: kDimWhiteColor),
          ),
        ),
        Expanded(child: Container()),
        IconButton(
          icon: const Icon(
            Icons.close,
            color: Color(0xFF7A869A),
            size: 24,
          ),
          onPressed: () => GoRouter.of(context).pop(),
        ),
      ],
    );
  }
}

class ResponsesListTile extends StatelessWidget {
  const ResponsesListTile(
      {super.key, required this.mutualFriendsCount, required this.user});
  final User user;
  final int mutualFriendsCount;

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
        // width: 40.w,
        // height: 40.h,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
        child: NetworkImageWidget(
            url: user.imageUrl.validateNull,
            // 'https://www.seekpng.com/png/detail/258-2585262_girl-with-laptop-png.png',
            height: 42.h,
            width: 42.w),
      ),
      title: Text(
        "${user.firstName.validateNull} ${user.lastName.validateNull}",
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(isCurrentProfileSelected()
          ? "You"
          : '$mutualFriendsCount mutuals friends'),
    );
  }

  bool isCurrentProfileSelected() =>
      user.id == locator<AuthService>().userProfile?.id;
}
