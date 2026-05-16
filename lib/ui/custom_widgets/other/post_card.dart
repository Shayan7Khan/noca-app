import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/outline_button.dart';
import 'package:noca/ui/custom_widgets/dialogs/user_list_dialogue.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';

// ignore: must_be_immutable
class PostCard extends StatelessWidget {
  PostCard(
      {super.key,
      required this.post,
      this.isMe = false,
      required this.onMessageButtonTap,
      required this.onDelete,
      this.includeResponses = true,
      this.isIncludeMessageButton,
      required this.onCreateButtonTap,
      required this.onJoinButtonTap,
      this.isPostPreview = false,
      this.customMenu});
  final PostModel post;

  bool? isIncludeMessageButton;
  bool isPostPreview;
  bool? isMe;
  final VoidCallback onMessageButtonTap;
  final VoidCallback onCreateButtonTap;
  final VoidCallback onJoinButtonTap;
  final VoidCallback onDelete;
  final bool includeResponses;
  final Widget? customMenu;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(left: 15.w, right: 15.w, bottom: 7.h),
      shadowColor: kTransparentColor,
      surfaceTintColor: kTransparentColor,
      color: kWhiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => handleCardTopTap(context),
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SizedBox(
                              height: 32.h,
                              width: 32.w,
                              child: NetworkImageWidget(
                                  url: post.user.imageUrl.validateNull,
                                  height: 32.h,
                                  width: 32.w),
                            ),
                            if (isDifferentUser(post))
                              Positioned(
                                bottom: -4,
                                left: -4,
                                child: Image.asset(
                                  post.user.isBestFriend == true
                                      ? kBestFriendImage
                                      : post.user.isFriend == true
                                          ? kFriendImage
                                          : kFofImage,
                                  width: 20.0,
                                  height: 20.0,
                                ),
                              ),
                          ],
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${post.user.firstName} ${post.user.lastName}"
                                    .validateNull,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                        fontSize: 14.sp,
                                        color: kTitleColor,
                                        letterSpacing: -0.2,
                                        fontWeight: FontWeight.w500),
                              ),
                              // .animate(delay: 700.ms).fade(begin: 0.2),
                              SizedBox(height: 4.h),
                              Text(
                                  "${post.timeAgo}, ${post.postLocation?.name}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w400,
                                        height: 12.0.toFigmaHeight(10),
                                        color: kSubtitle2TextColor,
                                        letterSpacing: -0.2,
                                        overflow: TextOverflow.ellipsis,
                                      ))
                              // .animate(delay: 800.ms).fade(begin: 0.2),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                if (includeResponses)
                  customMenu ??
                      Image.asset(kDotVertImage, height: 20.h, width: 20.w),
              ],
            ),
            SizedBox(height: 16.h),
            ExpandableText(post.description.validateNull.trim()),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment:
                  // isPostPreview
                  //     ? MainAxisAlignment.end
                  //     :
                  MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (includeResponses)
                  post.postResponse > 0
                      ? InkWell(
                          onTap: () {
                            ///
                            showDialog(
                              context: context,
                              builder: (context) => UserListDialog(
                                title: 'Response',
                                subTitle:
                                    "on ${post.user.firstName.validateNull} ${post.user.lastName.validateNull}'s post",
                                count:
                                    post.postResponseList.validateNull.length,
                                listOfMutualFriends:
                                    post.postResponseList.validateNull,
                                postId: post.id,
                              ),
                            );
                          },
                          child: mutualFriendsWidget(
                              post.postResponseList.validateNull, context))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image(
                                image: const AssetImage(kCommentImage),
                                width: 12.w,
                                height: 12.h),
                            SizedBox(width: 10.w),
                            buildResponseTextWidget(context)
                          ],
                        ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    buildActionButton(post, context),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  handleCardTopTap(BuildContext context) {
    if (isDifferentUser(post)) {
      GoRouter.of(context).push(
          AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
          extra: {"userId": post.user.id});
    } else {
      GoRouter.of(context).go(AppRoutes.profilePath);
    }
  }

  List<TargetUser> getPostRespondants() {
    List<TargetUser> postRespondants = [];
    for (int i = 0; i < post.postResponseList.validateNull.length; i++) {
      if (post.postResponseList![i].user == null) continue;
      postRespondants.add(post.postResponseList![i].user!);
    }

    return postRespondants;
  }

  Widget buildActionButton(PostModel post, BuildContext context) {
    if (isDifferentUser(post)) {
      return _buildActionForDifferentUser(post, context);
    } else {
      return _buildActionForSameUser(post, context);
    }
  }

  Widget _buildActionForDifferentUser(PostModel post, BuildContext context) {
    if (post.fkConversationId != null) {
      print("postAlreadyJoined: ${post.alreadyJoined}");
      if (post.alreadyJoined ?? false) {
        return messageButton();
      }
      return joinGroupButton(post, context);
    } else {
      return messageButton();
      // .animate(delay: 400.ms)
      // .fade(duration: 300.ms)
      // .slide();
    }
  }

  CustomOutlineButton joinGroupButton(PostModel post, BuildContext context) {
    return CustomOutlineButton(
      onTap: onJoinButtonTap,
      imageUrl: kJoinGroupImage,
      message: kJoinGroupText,
      includeBorder: true,
      height: 40.h,
      buttonBackgroundColor: kWhiteColor,
    );
  }

  Widget _buildActionForSameUser(PostModel post, BuildContext context) {
    if (post.postResponse > 0 && post.fkConversationId == null) {
      return createGroupButton(post, context);
    } else {
      return const SizedBox();
    }
  }

  CustomOutlineButton createGroupButton(PostModel post, BuildContext context) {
    return CustomOutlineButton(
      onTap: onCreateButtonTap,
      imageUrl: kJoinGroupImage,
      message: kCreateGroupText,
      includeBorder: true,
      height: 40.h,
      buttonBackgroundColor: kWhiteColor,
    );
  }

  CustomOutlineButton messageButton() {
    return CustomOutlineButton(
      onTap: onMessageButtonTap,
      imageUrl: kSendImage,
      message: kMessageText,
      includeBorder: true,
      height: 40.h,
      buttonBackgroundColor: kWhiteColor,
    );
  }

  Widget buildResponseTextWidget(BuildContext context,
      {bool isUnderline = false}) {
    return Text(
        post.postResponse > 1
            ? "${post.postResponse} responses"
            : "${post.postResponse == 0 ? "No" : post.postResponse} $kResponseText",
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              decoration:
                  isUnderline ? TextDecoration.underline : TextDecoration.none,
              fontSize: 12.sp,
              color: kNileBlueColor,
              height: 1.5,
            ));
    // .animate(delay: 800.ms).fade(begin: 0.2);
  }

  Widget mutualFriendsWidget(List<PostResponses> listOfMutualFriends, context) {
    //listOfMutualFriends

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => UserListDialog(
            count: listOfMutualFriends.length,
            subTitle:
                "on ${post.user.firstName.validateNull} ${post.user.lastName.validateNull}'s post",
            title: 'Responses',
            listOfMutualFriends: listOfMutualFriends,
            postId: post.id,
          ),
          barrierDismissible: true,
        );
      },
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (post.postResponse > 0 && post.fkConversationId == null) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                if (listOfMutualFriends.length >= 3)
                  Positioned(
                    right: -36.w,
                    child: buildFriendImage(
                      listOfMutualFriends[2].user?.imageUrl ?? "",
                    ),
                  ),
                if (listOfMutualFriends.length >= 2)
                  Positioned(
                    right: -18.w,
                    child: buildFriendImage(
                        listOfMutualFriends[1].user?.imageUrl ?? ""),
                  ),
                // if (!isMe!)
                buildFriendImage(
                  listOfMutualFriends[0].user?.imageUrl ?? "",
                )
              ],
            ),
            SizedBox(
              width: post.postResponse >= 3
                  ? 38.w
                  : post.postResponse == 2
                      ? 27.w
                      : 15.w,
            ),
          ] else ...[
            Image.asset(kFeedResponseImage, height: 13.h, width: 17.w),
            SizedBox(width: 15.w),
          ],
          buildResponseTextWidget(context, isUnderline: true),
        ],
      ),
    );
  }

  Widget buildFriendImage(String url) {
    return Container(
      width: 28.w,
      decoration: const BoxDecoration(
        color: kWhiteColor,
        shape: BoxShape.circle,
      ),
      padding: EdgeInsets.all(1.w),
      child: NetworkImageWidget(width: 28.w, height: 28.h, url: url),
      // Image.asset(url, width: 28.w, height: 28.h)
    );
    // .animate(delay: 800.ms).fade(begin: 0.2);
  }

  isDifferentUser(PostModel post) {
    return (isMe.isTrue == false) && (post.user.id != null) ? true : false;
  }
}

class ExpandableText extends StatefulWidget {
  final String text;

  const ExpandableText(this.text, {super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ExpandableTextState createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool isExpanded = false;
  bool isOverflowing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOverflow());
  }

  void _checkOverflow() {
    final textPainter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kNileBlueColor,
              height: 1.2,
            ),
      ),
      maxLines: 5,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: MediaQuery.of(context).size.width);

    setState(() {
      isOverflowing = textPainter.didExceedMaxLines;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: isExpanded ? null : 5, // null removes the limit
          // overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: kNileBlueColor, height: 1.2),
        ),
        if (isOverflowing) ...[
          // const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity(vertical: -4)),
            onPressed: () {
              setState(() {
                isExpanded = !isExpanded;
              });
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isExpanded ? 'Less' : 'More',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kPrimaryColor,
                        fontSize: 14.sp,
                        height: 1.2,
                      ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16.sp,
                  color: kPrimaryColor,
                )
              ],
            ),
          ),
        ],
      ],
    );
  }
}
