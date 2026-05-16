import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/ui/custom_widgets/animation/staggered_list_animation.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
import 'package:noca/ui/custom_widgets/other/post_card.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/shimmers/post_shimmer.dart';
import 'package:noca/ui/screens/profile_section/archive_posts/archive_post_view_model.dart';
import 'package:provider/provider.dart';

class ArchivedPostsScreen extends StatelessWidget {
  const ArchivedPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ArchivePostScreenViewModel(context),
      child: Consumer<ArchivePostScreenViewModel>(
        builder: (context, viewModel, child) => CustomProgressIndicator(
          isLoading: viewModel.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            body: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Column(children: [
                headerWidget(context),
                descriptionText(context),
                Container(
                  decoration: BoxDecoration(
                      color: kBackgroundColor,
                      borderRadius: BorderRadius.circular(8.r)),
                  margin: EdgeInsets.all(8.h),
                  child: loading(viewModel)
                      ? shimmerList()
                      : emptyList(viewModel)
                          ? emptyPostWidget()
                          : archivedList(viewModel),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  ListView archivedList(ArchivePostScreenViewModel viewModel) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: viewModel.archivedPosts.validateNull.length,
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemBuilder: (BuildContext context, int index) => AnimationList(
        index: index,
        child: PostCard(
          isMe: true,
          onMessageButtonTap: () {},
          post: viewModel.archivedPosts.validateNull[index],
          onDelete: () {},
          customMenu: _buildCustomMenu(
            viewModel,
            viewModel.archivedPosts.validateNull[index],
            context,
          ),
          onCreateButtonTap: () {},
          onJoinButtonTap: () {},
        ),
      ),
    );
  }

  Container descriptionText(BuildContext context) {
    return Container(
      height: 47.h,
      width: MediaQuery.of(context).size.width,
      color: kLightCyanBlue,
      alignment: Alignment.center,
      child: Text(
        "Only you can see the posts you’ve archived.",
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: kNileBlueColor, height: 1.2, fontSize: 14.sp),
      ),
    );
  }

  Container headerWidget(BuildContext context) {
    return Container(
      height: 103.h,
      width: MediaQuery.of(context).size.width,
      color: kWhiteColor,
      child: Padding(
        padding: EdgeInsets.only(top: 60.h, left: 16.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                GoRouter.of(context).pop();
              },
              icon: Icon(
                Icons.arrow_back_ios,
                size: 16.0.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Text(
              "Archived Posts",
              style: bodyTextStyle.copyWith(
                color: kNileBlueColor,
                fontSize: 18.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

_buildCustomMenu(ArchivePostScreenViewModel viewModel, PostModel post,
    BuildContext context) {
  return CustomPopUpMenu(
    title: 'Actions',
    topics: const [
      "Remove from Archive",
      "Delete Post",
    ],
    icons: const [
      kUnarchivedIcon,
      kDeleteIcon,
    ],
    action: (val) => currentUserPopUpActions(val, viewModel, post, context),
    menuIcon: Image.asset(
      kDotVertImage,
      height: 20.h,
      width: 20.w,
      color: kBlackColor,
    ),
  );
}

Future<void> currentUserPopUpActions(
    int val,
    ArchivePostScreenViewModel viewModel,
    PostModel post,
    BuildContext context) async {
  {
    if (val == 1) {
      viewModel.archivePost(post.id ?? 0);

      //
    } else if (val == 2) {
      viewModel.deletePost(post.id ?? 0, context);
    } else {}
  }
}

Widget shimmerList() {
  return ListView.builder(
      itemCount: 4,
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemBuilder: (BuildContext context, int index) => const PostShimmer());
}

bool emptyList(ArchivePostScreenViewModel viewModel) =>
    viewModel.archivedPosts.isEmpty;

bool loading(ArchivePostScreenViewModel viewModel) =>
    !viewModel.isPostDataLoaded;
Widget emptyPostWidget() {
  return Container(
    height: 460.h,
    padding: EdgeInsets.all(50.h),
    color: kWhiteColor,
    margin: EdgeInsets.symmetric(horizontal: 14.w),
    child: Center(
      child: LottieAnimationWidget(
        file: kLottiePost,
        description: "No Archives Found",
        height: 200.h,
        width: 200.w,
      ),
    ),
  );
}
