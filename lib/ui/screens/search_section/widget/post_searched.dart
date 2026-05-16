import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/event_card.dart';
import 'package:noca/ui/custom_widgets/other/post_card.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/ui/screens/search_section/search_view_model.dart';
import 'package:noca/ui/custom_widgets/animation/staggered_list_animation.dart';

import '../../../../core/models/other_models/user_profile_model.dart';

class PostSearchWidget extends StatelessWidget {
  const PostSearchWidget({super.key, required this.viewModel});
  final SearchViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: buildSearchedPosts(viewModel),
    );
  }

  Widget buildSearchedPosts(SearchViewModel model) {
    return Container(
      margin: EdgeInsets.only(top: 10.h),
      decoration: const BoxDecoration(color: kBackgroundColor),
      child: ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: model.posts.validateNull.length,
        itemBuilder: (context, index) => AnimationList(
          index: index,
          child: GestureDetector(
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
              onDelete: () {},
              onJoinButtonTap: () async {
                // Retrieve group info and navigate to group chat screen
                await _joinGroupInfoAndNavigate(model, index, context);
              },
              isMe: model.posts[index].user.id ==
                  locator<AuthService>().userProfile?.id,
              includeResponses: true,
            ),
          ),
        ),
      ),
    );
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
}

class EventSearchWidgt extends StatelessWidget {
  const EventSearchWidgt({super.key, required this.viewModel});
  final SearchViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: buildSearchedPosts(viewModel),
    );
  }

  Widget buildSearchedPosts(SearchViewModel model) {
    return Container(
      margin: EdgeInsets.only(top: 10.h),
      decoration: const BoxDecoration(color: kBackgroundColor),
      child: ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: model.events.validateNull.length,
        itemBuilder: (context, index) => EventCard(
          post: model.events[index],
          onTapShowMore: () {
            viewModel.toggleShowMore(model.events[index]);
          },
          onToggleInterested: () {
            viewModel.toggleInterested(model.events[index]);
          },
          interestedFriends: model.events[index].interestedUsers,
          eventReach: (info) {},
          isClickable: true,
        ),
      ),
    );
  }
}
