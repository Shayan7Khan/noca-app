import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/animation/staggered_list_animation.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/custom_widgets/other/user_post_card.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/friends_profile_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

class UserPostsSection extends StatelessWidget {
  const UserPostsSection({super.key, required this.viewModel});

  final FriendsProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: CustomScrollBehavior(),
      child: SingleChildScrollView(
        child: (viewModel.posts ?? []).isEmpty
            ? _buildEmptyPostContainer()
            : ListView.builder(
                itemCount: viewModel.posts.validateNull.length,
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  return AnimationList(
                    index: index,
                    child: validatePostUser(viewModel.posts.validateNull[index])
                        ? Container()
                        : UserPostCard(
                            isMe: false,
                            userData: viewModel.userData!,
                            onTap: () {},
                            post: viewModel.posts.validateNull[index],
                            onDelete: () {},
                            customMenu: viewModel.buildCustomMenu(
                                viewModel.posts.validateNull[index]),
                            onMessageButtonTap: () {
                              ChatUser chatUser = ChatUser(
                                  id: viewModel.userData?.id ?? 0,
                                  firstName:
                                      viewModel.userData?.firstName ?? '',
                                  lastName: viewModel.userData?.lastName ?? '',
                                  isPostReply: true,
                                  post: viewModel.posts.validateNull[index],
                                  imageUrl: viewModel.userData?.imageUrl ?? '');
                              GoRouter.of(context).go(
                                  "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
                                  extra: {"user": chatUser});
                            },
                            onJoinButtonTap: () async {
                              // Retrieve group info and navigate to group chat screen
                              // await _joinGroupInfoAndNavigate(
                              //     viewModel, index, context);
                              await viewModel.joinGroup(viewModel.posts
                                      .validateNull[index].fkConversationId ??
                                  0);
                            },
                          ),
                  );
                }),
      ),
    );
  }

  Container _buildEmptyPostContainer() {
    return Container(
        margin: EdgeInsets.symmetric(horizontal: 14.w),
        padding: EdgeInsets.only(
          top: 20.h,
          bottom: 30.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color: kWhiteColor,
        ),
        child: LottieAnimationWidget(
          description: "User have no Posts",
          file: kLottiePost,
          height: 170.h,
          width: 180.w,
        ));
  }

  validatePostUser(PostModel post) {
    if (post.user.id == null) {
      return false;
    }
    return true;
  }
}
