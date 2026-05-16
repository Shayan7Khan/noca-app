import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/ui/custom_widgets/animation/staggered_list_animation.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/post_card.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

class UserPostsSection extends StatelessWidget {
  const UserPostsSection({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: CustomScrollBehavior(),
      child: SingleChildScrollView(
        child: viewModel.user.posts.isNotEmpty
            ? RefreshIndicator(
                key: viewModel.profileRefreshKey,
                onRefresh: () async {
                  await viewModel.onRefreshed();
                },
                triggerMode: RefreshIndicatorTriggerMode.onEdge,
                color: kCoralColor,
                strokeWidth: 4.0,
                displacement: 10,
                edgeOffset: 10,
                child: ListView.builder(
                  key: viewModel.scaffoldKey,
                  itemCount: viewModel.user.posts.validateNull.length,
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  controller: viewModel.scrollController,
                  itemBuilder: (BuildContext context, int index) =>
                      AnimationList(
                    index: index,
                    child: PostCard(
                        isMe: true,
                        onMessageButtonTap: () {},
                        post: viewModel.user.posts.validateNull[index],
                        onDelete: () {},
                        onJoinButtonTap: () {},
                        onCreateButtonTap: () async {
                          List<User> list = viewModel.user.posts
                                  .validateNull[index].postResponseList
                                  ?.map((e) {
                                if (e.user == null) {
                                  return User.emptyObject();
                                } else {
                                  return User.fromTargetUser(e.user!);
                                }
                              }).toList() ??
                              [];

                          await GoRouter.of(context)
                              .push(AppRoutes.createGroupChatPath, extra: {
                            "selectedUsers": list,
                            "postId":
                                viewModel.user.posts.validateNull[index].id
                          });
                        },
                        customMenu: _buildCustomMenu(
                          viewModel,
                          viewModel.user.posts.validateNull[index],
                          context,
                        )),
                  ),
                ),
              )
            : _buildNoPostsContainer(),
      ),
    );
  }

  _buildCustomMenu(
      ProfileViewModel viewModel, PostModel post, BuildContext context) {
    return CustomPopUpMenu(
      title: 'Actions',
      topics: const ["Edit", "Delete", "Add to Archive"],
      icons: const [kEditImage, kDeleteIcon, kArchivedIcon],
      action: (val) => currentUserPopUpActions(val, viewModel, post, context),
      menuIcon: Image.asset(
        kDotVertImage,
        height: 20.h,
        width: 20.w,
        color: kBlackColor,
      ),
    );
  }

  Future<void> currentUserPopUpActions(int val, ProfileViewModel viewModel,
      PostModel post, BuildContext context) async {
    {
      if (val == 1) {
        await GoRouter.of(context).push(
            "${AppRoutes.feedPath}${AppRoutes.editPostPath}",
            extra: {"post": post});

        await viewModel.profileRefreshKey.currentState?.show();
      } else if (val == 2) {
        viewModel.deletePost(post.id ?? 0);
      } else {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "Archive this Post?",
          "subTitle": archivePostConfirmationText,
          "icon": kArchiveImage,
          "okButtonText": "Archive",
          "cancelButtonText": "No",
          "isIncludeCancelButton": true,
          "onPressed": () {
            viewModel.archivePost(post.id ?? 0);
            GoRouter.of(context).pop();
          }
        });
      }
    }
  }

  Container _buildNoPostsContainer() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      padding: EdgeInsets.only(top: 20.h, bottom: 30.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8.r),
          bottomRight: Radius.circular(8.r),
        ),
        color: kWhiteColor,
      ),
      child: LottieAnimationWidget(
        description: "You haven't posted yet",
        file: kLottiePost,
        height: 170.h,
        width: 180.w,
      ),
    );
  }
}
