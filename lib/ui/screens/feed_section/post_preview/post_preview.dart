import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/buttons/outline_button.dart';
import 'package:noca/ui/custom_widgets/other/post_card.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/ui/screens/feed_section/post_preview/post_preview_view_model.dart';
import 'package:provider/provider.dart';

//T0D0: work on this
// Post dropdown menu functions
Widget postMenu(
    PostPreviewViewModel viewModel, PostModel post, BuildContext context) {
  int userId = post.user.id ?? 0;
  int postId = post.id ?? 0;

  return CustomPopUpMenu(
    title: 'Actions',
    topics: isCurrentUser(userId)
        ? const ["Edit", "Delete", "Add to Archive"]
        : const ["Report", "Block"],
    icons: isCurrentUser(userId)
        ? const [kEditImage, kDeleteIcon, kArchivedIcon]
        : [kDangerImage, kCloseImage],
    action: (val) {
      if (isCurrentUser(userId)) {
        currentUserPopUpActions(val, viewModel, post, context);
      } else {
        otherUserPopUpActions(val, viewModel, postId, context,
            "${post.user.firstName ?? ""} ${post.user.lastName ?? ""}");
      }
    },
    menuIcon: Image.asset(
      kDotVertImage,
      height: 20.h,
      width: 20.w,
      color: kBlackColor,
    ),
  );
}

bool isCurrentUser(int userId) =>
    userId == locator<AuthService>().userProfile?.id;

void otherUserPopUpActions(int val, PostPreviewViewModel viewModel, int postId,
    BuildContext context, String name) {
  if (val == 1) {
    // Report
    GoRouter.of(context).push("/reportUserPostDialog", extra: {
      "id": postId,
      'onReportPost': (int postId) {
        viewModel.reportPost(postId);
      },
      'onSelectItem': (int index, String title) {
        viewModel.selectReportItem(index, title);
      },
      'reportItemId': viewModel.reportItemId,
      'userName': name,
      'type': 'Post',
    });
  } else if (val == 2) {
    // Schedule block operation for next frame to avoid widget tree conflicts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        viewModel.blockPost(postId);
      }
    });
  }
}

Future<void> currentUserPopUpActions(int val, PostPreviewViewModel viewModel,
    PostModel post, BuildContext context) async {
  if (val == 1) {
    await GoRouter.of(context)
        .push(AppRoutes.editPostPath, extra: {"post": post});
  } else if (val == 2) {
    // Schedule delete operation for next frame to avoid widget tree conflicts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        viewModel.deletePost(post.id ?? 0);
      }
    });
  } else {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Archive this Post?",
      "subTitle": "archivePostConfirmationText",
      "icon": kArchiveImage,
      "okButtonText": "Archive",
      "cancelButtonText": "No",
      "isIncludeCancelButton": true,
      "onPressed": () {
        GoRouter.of(context).pop();
        // Schedule archive operation for next frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            viewModel.archivePost(post.id ?? 0);
          }
        });
      }
    });
  }
}

class PostPreview extends StatelessWidget {
  const PostPreview({super.key, required this.id, this.onRefreshFeed});
  final int id;
  final VoidCallback? onRefreshFeed;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          PostPreviewViewModel(id)..onRefreshFeed = onRefreshFeed,
      child: Consumer<PostPreviewViewModel>(
        builder: (context, viewModel, child) => Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: AppBar(
            title: Text(
              'Post Preview',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(fontSize: 18.sp, color: kSquidInkColor),
            ),
            centerTitle: true,
            leadingWidth: 60.w,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 15.h),
                if (viewModel.state == ViewState.busy)
                  const SpinKitFadingCircle(color: kPrimaryColor, size: 60),
                if (viewModel.state != ViewState.busy) ...[
                  PostCard(
                    isIncludeMessageButton: true,
                    isPostPreview: true,
                    isMe: viewModel.post.user.id ==
                        locator<AuthService>().userProfile?.id,
                    post: viewModel.post,
                    customMenu: postMenu(viewModel, viewModel.post, context),
                    onMessageButtonTap: () {
                      viewModel.navigateToChatScreenIfPossible();
                    },
                    onDelete: () {},
                    includeResponses: true,
                    onCreateButtonTap: () async {
                      // Prepare the list of users for the group chat
                      List<User> selectedUsers =
                          _getSelectedUsersForGroupChat(viewModel);
                      // Log relevant information about the users
                      _logUserRelations(selectedUsers, viewModel);
                      // Navigate to create group chat screen with selected users
                      await _navigateToCreateGroupChat(
                          viewModel, selectedUsers, context);
                    },
                    onJoinButtonTap: () async {
                      // Retrieve group info and navigate to group chat screen
                      await _joinGroupInfoAndNavigate(viewModel, context);
                    },
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 15.w),
                    padding:
                        EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: kWhiteColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Column(
                      children: [
                        Row(children: [
                          // Title and CircleAvatar
                          Text(
                            "People who respond to this post",
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  fontSize: 14.sp,
                                  color: kSquidInkColor,
                                  height: 19.6.toFigmaHeight(14),
                                ),
                          ),
                          SizedBox(width: 5.w),

                          // CircleAvatar
                          CircleAvatar(
                            backgroundColor: kAtomicTangerineColor,
                            radius: 10.r,
                            child: Text(
                              viewModel.post.postResponse.toString(),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                      color: kDimWhiteColor, fontSize: 12.sp),
                            ),
                          ),
                        ]),
                        listViewWidget(viewModel),
                      ],
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Method to handle retrieving group info and navigating to chat screen
  Future<void> _joinGroupInfoAndNavigate(
      PostPreviewViewModel viewModel, BuildContext context) async {
    await viewModel.joinGroup(viewModel.post.fkConversationId ?? 0);
  }

  List<User> _getSelectedUsersForGroupChat(
    PostPreviewViewModel viewModel,
  ) {
    return viewModel.post.postResponseList?.map((e) {
          if (e.user != null) {
            return User.fromTargetUser(e.user!);
          } else {
            return User.emptyObject();
          }
        }).toList() ??
        [];
  }

  // Method to log information about user relationships
  void _logUserRelations(List<User> users, PostPreviewViewModel viewModel) {
    for (var user in users) {
      viewModel.log.w("User: ${user.firstName} ${user.lastName}");
      viewModel.log.w("isFriend: ${user.isFriend}");
      viewModel.log.w("isBestFriend: ${user.isbestFriend}");
      viewModel.log.w("Relation: ${user.relation}");
    }
  }

// Method to navigate to create a group chat screen
  Future<void> _navigateToCreateGroupChat(PostPreviewViewModel viewModel,
      List<User> selectedUsers, BuildContext context) async {
    await GoRouter.of(context).push(
      AppRoutes.createGroupChatPath,
      extra: {
        "selectedUsers": selectedUsers,
        "postId": viewModel.post.id,
      },
    );
  }

  Widget listViewWidget(PostPreviewViewModel viewModel) {
    List<PostResponses> pResponses =
        viewModel.post.postResponseList.validateNull;
    return ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: pResponses.length,
        itemBuilder: (BuildContext context, int index) {
          // Target mutualFriend = getMutualFriend(index);
          return MutualFriendsListTile(
              count: pResponses.length,
              user: pResponses[index].user ?? TargetUser.dummyUser());
        });
  }
}

class MutualFriendsListTile extends StatelessWidget {
  const MutualFriendsListTile(
      {super.key, required this.count, required this.user});
  final TargetUser user;
  final int count;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () {
              if (user.id != locator<AuthService>().userProfile?.id) {
                GoRouter.of(context).push(
                    AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
                    extra: {"userId": user.id});
                // Get.to(FriendsProfileView(userId: user.id ?? 0));
              }
            },
            leading: Container(
              width: 32.w,
              height: 32.h,
              decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
              child: NetworkImageWidget(
                url: user.imageUrl.validateNull,
                // 'https://www.seekpng.com/png/detail/258-2585262_girl-with-laptop-png.png',
                height: 40.h,
                width: 40.w,
              ),
            ),
            title: Text(
              '${user.firstName} ${user.lastName}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kNileBlueColor, fontWeight: FontWeight.w600),
            ),
            // .animate(delay: 800.ms).fade(begin: 0.2),
            subtitle: Text(
              '$count mutuals friends',
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(fontSize: 10.sp, color: kGreyTextColor),
            ),
            // .animate(delay: 800.ms).fade(begin: 0.2),
            trailing: isDifferentUser()
                ? buildTrailingWidget(context)
                : SizedBox(width: 1.w)),
        const Divider(
          height: 0,
          color: kCyanBlueColor,
        ),
      ],
    );
  }

  isDifferentUser() {
    return user.id != locator<AuthService>().userProfile?.id;
  }

  CustomOutlineButton buildTrailingWidget(BuildContext context) {
    return CustomOutlineButton(
      onTap: () {
        ///chat screen
        ChatUser chatUSer = ChatUser(
            firstName: user.firstName,
            lastName: user.lastName,
            id: user.id,
            imageUrl: user.imageUrl);
        GoRouter.of(context).go(
            "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
            extra: {"user": chatUSer});
      },
      imageUrl: kSendImage,
      message: 'Message',
      includeBorder: false,
      height: 32.h,
      width: 105.w,
      buttonBackgroundColor: kBotticelliColor,
    );
  }
}
