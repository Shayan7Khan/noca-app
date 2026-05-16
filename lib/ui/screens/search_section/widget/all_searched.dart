import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/post_card.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/models/responses/search_response.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/screens/search_section/search_view_model.dart';
import 'package:noca/ui/screens/search_section/widget/post_searched.dart';

class AllSearchWidget extends StatelessWidget {
  const AllSearchWidget({super.key, required this.viewModel});
  final SearchViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (viewModel.users.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(left: 20.w, top: 20.h, bottom: 10.h),
              child: Text(
                "People",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600, color: kGreyTextColor),
              ),
            ),
          buildSearchedUserList(viewModel),
          if (viewModel.posts.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(left: 20.w, top: 20.h, bottom: 10.h),
              child: Text(
                "Posts",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600, color: kGreyTextColor),
              ),
            ),
          buildSearchedPosts(viewModel),
          if (!viewModel.isEventSearchEmpty())
            Padding(
              padding: EdgeInsets.only(left: 20.w, top: 20.h, bottom: 0.h),
              child: Text(
                "Events",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600, color: kGreyTextColor),
              ),
            ),
          EventSearchWidgt(viewModel: viewModel),
        ],
      ),
    );
  }

  Widget buildSearchedPosts(SearchViewModel model) {
    return Container(
      decoration: const BoxDecoration(color: kBackgroundColor),
      child: ListView.builder(
          // key: model.scaffoldKey,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const BouncingScrollPhysics(),
          itemCount: model.posts.validateNull.length,
          itemBuilder: (context, index) {
            bool isMe = model.isCurrentUserPost(index);
            return GestureDetector(
              onTap: () {
                GoRouter.of(context).push(
                  AppRoutes.postPreviewPath,
                  extra: {"id": model.posts[index].id ?? 0},
                );
              },
              child: PostCard(
                isPostPreview: true,
                post: model.posts[index],
                onMessageButtonTap: () =>
                    model.navigateToChatScreenIfPossible(index),
                onDelete: () {},
                onCreateButtonTap: () async {
                  // Prepare the list of users for the group chat
                  List<User> selectedUsers =
                      _getSelectedUsersForGroupChat(model, index);

                  // Log relevant information about the users
                  _logUserRelations(selectedUsers, model);

                  // Navigate to create group chat screen with selected users
                  await _navigateToCreateGroupChat(
                      model, selectedUsers, index, context);
                },
                onJoinButtonTap: () async {
                  // Retrieve group info and navigate to group chat screen
                  await _joinGroupInfoAndNavigate(model, index, context);
                },
                isMe: isMe,
                includeResponses: true,
              ),
            );
          }),
    );
  }

  // Method to handle retrieving group info and navigating to chat screen
  Future<void> _joinGroupInfoAndNavigate(
      SearchViewModel viewModel, int index, BuildContext context) async {
    await viewModel.joinGroup(viewModel.posts[index].fkConversationId ?? 0);
  }

  List<User> _getSelectedUsersForGroupChat(
      SearchViewModel viewModel, int index) {
    return viewModel.posts[index].postResponseList?.map((e) {
          if (e.user != null) {
            return User.fromTargetUser(e.user!);
          } else {
            return User.emptyObject();
          }
        }).toList() ??
        [];
  }

  // Method to log information about user relationships
  void _logUserRelations(List<User> users, SearchViewModel viewModel) {
    for (var user in users) {
      viewModel.log.w("User: ${user.firstName} ${user.lastName}");
      viewModel.log.w("isFriend: ${user.isFriend}");
      viewModel.log.w("isBestFriend: ${user.isbestFriend}");
      viewModel.log.w("Relation: ${user.relation}");
    }
  }

// Method to navigate to create a group chat screen
  Future<void> _navigateToCreateGroupChat(SearchViewModel viewModel,
      List<User> selectedUsers, int index, BuildContext context) async {
    await GoRouter.of(context).push(
      AppRoutes.createGroupChatPath,
      extra: {
        "selectedUsers": selectedUsers,
        "postId": viewModel.posts[index].id,
      },
    );
  }

  Widget buildSearchedUserList(SearchViewModel model) {
    return Container(
      color: kWhiteColor,
      margin: EdgeInsets.symmetric(horizontal: 15.w),
      child: ListView.separated(
        // key: model.scaffoldKey,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: model.users.length,
        itemBuilder: (BuildContext context, int index) {
          Users user = model.users.validateNull[index];
          return buildUserWidget(index, user, model, context);
        },
        separatorBuilder: (BuildContext context, int index) {
          return const Divider(
            height: 0,
            color: kCyanBlueColor,
          );
        },
      ),
    );
  }

  buildUserWidget(
      index, Users user, SearchViewModel model, BuildContext context) {
    return ListTile(
      dense: true,
      tileColor: kTransparentColor,
      onTap: () {
        GoRouter.of(context).push(
          AppRoutes.friendsProfilePath,
          extra: {
            "isRequestReceived": user.requestReceived.validateNull,
            "isRequested": user.requestSent.validateNull,
            "userId": user.id.validateNull
          },
        );
        // model.clearSearch();
      },
      title: Text(
          // "John Doe",
          '${user.firstName.validateNull} ${user.lastName.validateNull}',
          style: bodyTextStyle1.copyWith(color: kNileBlueColor)),
      subtitle: Text(
        "${user.listOfMutualFriends?.length} mutual friends",
        style: bodyTextStyle1.copyWith(fontSize: 10.sp, color: kGreyTextColor),
      ),
      leading: SizedBox(
          height: 40.h,
          width: 40.w,
          child: NetworkImageWidget(
            url: user.imageUrl.validateNull,
            height: 40.h,
            width: 40.w,
          )),
    );
  }
}
