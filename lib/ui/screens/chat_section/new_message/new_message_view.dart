import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/shimmers/list_shimmer.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/screens/chat_section/new_message/new_message_view_model.dart';

class NewMessageView extends StatelessWidget {
  const NewMessageView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => NewMessageViewModel(),
      child: Consumer<NewMessageViewModel>(
        builder: (context, model, child) => Scaffold(
          backgroundColor: kBackgroundColor,
          floatingActionButton: model.isFriendsDataLoaded
              ? getFriendsList(model).isEmpty
                  ? addNewFriendsButton(context)
                  : null
              : null,
          body: SingleChildScrollView(
            child: Column(
              children: [
                buildCustomSearchBar(model, context),
                Container(
                  width: 375.w,
                  height: getFriendsList(model).isEmpty ? 1.sh : null,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      color: kWhiteColor),
                  padding:
                      EdgeInsets.symmetric(vertical: 15.h, horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (getFriendsList(model).isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(left: 10.h),
                          child: Text(
                            "Select a user to message",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: const Color(0xff172B4D)
                                      .withValues(alpha: .5),
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      15.0.heightSizeBox,
                      SizedBox(
                        // height: 80.h,
                        child: buildFriendsList(model, context),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCustomSearchBar(NewMessageViewModel model, context) {
    return Container(
      height: 103.h,
      padding: EdgeInsets.only(bottom: 10.h),
      decoration: const BoxDecoration(color: kWhiteColor),
      child: Column(
        children: [
          const Expanded(flex: 3, child: SizedBox()),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Expanded(flex: 1, child: SizedBox()),
              IconButton(
                onPressed: () => GoRouter.of(context).pop(),
                icon: Icon(Icons.arrow_back_ios, size: 15.sp),
              ),
              Container(
                padding: EdgeInsets.only(left: 0.w),
                // height: 44.h,
                width: 290.w,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.r),
                    color: kCyanBlueColor),
                child: TextFormField(
                  onChanged: (val) => model.onSearchTextChanged(val),
                  decoration: InputDecoration(
                    // contentPadding: EdgeInsets.zero,
                    // Icon(Icons.search),
                    fillColor: const Color(0xffF4F5F7),
                    prefix: null,
                    prefixIcon: Image.asset("$kStaticIconsUrl/search_icon.png",
                        width: 20.w,
                        height: 20.h,
                        color: const Color(0xff7A869A).withValues(alpha: .5)),
                    hintText: 'Search for a friend',
                    hintStyle: _inputBorder(context).hintStyle?.copyWith(
                        color: const Color(0xff7A869A).withValues(alpha: .5)),
                    border: _inputBorder(context).border,
                    focusedBorder: _inputBorder(context).border,
                    enabledBorder: _inputBorder(context).border,
                  ),
                  style: subHeadingTextStyle.copyWith(color: kGreyTextColor),
                ),
              ),
              const Expanded(flex: 5, child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(
            border: InputBorder.none,
          );

  Widget buildFriendsList(NewMessageViewModel viewModel, context) {
    /////
    //// get friends
    List<User> friends = getFriendsList(viewModel);

    if (!viewModel.isFriendsDataLoaded) {
      return const ListShimmer();
    }
    if (friends.isEmpty) {
      return buildNoFriendsLottie(context);
    }
    return ListView.separated(
        // itemExtent: 60.h,
        shrinkWrap: true,
        // scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: friends.length,
        physics: const NeverScrollableScrollPhysics(),
        separatorBuilder: (context, index) => const Divider(
              height: 0,
              color: kCyanBlueColor,
            ),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              ///
              ChatUser chatUser = ChatUser(
                  firstName: friends[index].firstName.validateNull,
                  id: friends[index].id.validateNull,
                  lastName: friends[index].lastName.validateNull,
                  imageUrl: friends[index].imageUrl.validateNull);

              ///go to chat screen
              // Get.to(ChatView(user: chatUser));
              GoRouter.of(context).push(
                  "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
                  extra: {"user": chatUser});
            },
            child: ListTile(
              leading: Stack(
                clipBehavior: Clip.none,
                children: [
                  NetworkImageWidget(
                      url: friends[index].imageUrl.validateNull,
                      height: 40.h,
                      width: 40.w),

                  ///
                  Positioned(
                    top: -5,
                    right: -7,
                    child: Image.asset(
                        friends[index].relation == FriendsRelation.bestFriend
                            ? kBestFriendImage
                            : friends[index].relation == FriendsRelation.friend
                                ? kFriendImage
                                : kFofImage,
                        width: 20.0,
                        height: 20.0),
                  )
                ],
              ),
              title: Text(
                "${friends[index].firstName.validateNull} ${friends[index].lastName.validateNull}",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 20.0.toFigmaHeight(14),
                    ),
              ),
              subtitle: Text(
                "@${friends[index].userName.validateNull}",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xff7A869A),
                      fontSize: 10.sp,
                      height: 12.0.toFigmaHeight(10),
                    ),
              ),
            ),
          );
        });
  }

  List<User> getFriendsList(NewMessageViewModel viewModel) {
    final friends = viewModel.isSearchStarted
        ? viewModel.searchResult
        : viewModel.myFriends;
    return friends;
  }

  Widget buildNoFriendsLottie(context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 45.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: .17.sh),
            LottieAnimationWidget(
              file: kLottieNoFriends,
              description: "",
              height: 163.h,
              width: 253.w,
            ),
            SizedBox(height: 24.h),
            Text(
              "You don’t have any friend",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kNileBlueColor,
                  fontWeight: FontWeight.w600,
                  height: 21.sp / 18.sp,
                  fontSize: 18.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              "Currently your friend list is empty! start making friends by pressing the 'Add New Friend' button",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kNileBlueColor,
                  fontWeight: FontWeight.w400,
                  height: 19.sp / 14.sp,
                  fontSize: 14.sp),
            ),
            // SizedBox(height: 50.h),
          ],
        ),
      ),
    );
  }

  Container addNewFriendsButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: [0.1, 0.9],
          colors: [kPrimaryColor, kSandyBrownColor],
        ),
      ),
      child: FloatingActionButton.extended(
        backgroundColor: kTransparentColor,
        elevation: 0,
        isExtended: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        onPressed: () {
          // model.navigateToContactsView();
          GoRouter.of(context).push(AppRoutes.searchPath);
        },
        label: Text(
          "Add New Friend",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: kWhiteColor,
                // height: 20.sp / 12.sp,
              ),
        ),
        icon: Image.asset("$kStaticIconsUrl/add_member.png",
            height: 20.w, width: 20.w),
      ),
    );
  }
}
