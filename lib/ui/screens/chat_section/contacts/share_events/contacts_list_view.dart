import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/image_container.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/shimmers/list_shimmer.dart';
import 'package:noca/ui/screens/chat_section/contacts/share_events/contact_list_view_model.dart';
import 'package:provider/provider.dart';

class EventShareList extends StatelessWidget {
  const EventShareList(
      {super.key,
      this.addNewMembers = false,
      this.isPostGroup = false,
      required this.post});

  final bool addNewMembers;
  final bool isPostGroup;
  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => EventShareListViewModel(post),
      child: Consumer<EventShareListViewModel>(
        builder: (context, model, child) {
          return CustomProgressIndicator(
            isLoading: model.state == ViewState.busy,
            child: Scaffold(
              backgroundColor: kBackgroundColor,
              appBar: _buildAppBar(context, model),
              body: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Check once
                      if (!hasNoFriends(model)) _buildHeader(context),
                      Divider(height: 0.h),
                      // Ensure scrollability
                      _buildBodyContent(model, context),
                    ],
                  ),
                  if (model.selectedUsers.isNotEmpty)
                    _buildBottomBar(context, model),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the app bar with search functionality.
  PreferredSizeWidget _buildAppBar(
      BuildContext context, EventShareListViewModel model) {
    return search(context, model);
  }

  /// Builds the header text container.
  Widget _buildHeader(BuildContext context) {
    final padding = EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h);
    return Container(
      width: 1.sw,
      padding: padding,
      color: kWhiteColor,
      child: Text(
        "Select a user or group to share the event",
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 16.sp,
                  height: 1.25,
                ) ??
            TextStyle(fontSize: 16.sp, height: 1.25),
      ),
    );
  }

  /// Builds the body content with a friend list or no friends message.
  Widget _buildBodyContent(
      EventShareListViewModel model, BuildContext context) {
    if (!model.isFriendsDataLoaded) {
      return const ListShimmer();
    }

    if (hasNoFriends(model)) {
      return buildNoFriendsLottie(context);
    }

    return Expanded(
        child: SingleChildScrollView(
      child: Column(
        children: [
          // groupList(model),
          friendsList(model),
        ],
      ),
    ));
  }

  /// Builds the bottom bar with input field and send button.
  Widget _buildBottomBar(BuildContext context, EventShareListViewModel model) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        width: 375.w,
        decoration: const BoxDecoration(
          color: Color(0xffF9FAFB),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            10.verticalSpace,
            _buildInputField(context, model),
            _buildActionRow(context, model),
          ],
        ),
      ),
    );
  }

  /// Builds the input field with rounded corners and shadow.
  Widget _buildInputField(BuildContext context, EventShareListViewModel model) {
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(2, 2),
            blurRadius: 20,
          ),
        ],
      ),
      child: Container(
        width: 351.w,
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFFF3825D),
              blurRadius: 0,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            if (post.image != null)
              ImageContainer(
                url: post.image,
                height: 68.h,
                width: 68.w,
                borderRadius: BorderRadius.circular(8.r),
              ),
            Expanded(
              child: TextFormField(
                controller: model.messageController,
                focusNode: model.messageFocusNode,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 4,
                onChanged: (val) => model.onSearchTextChanged(val),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4.h,
                      fontWeight: FontWeight.w400,
                    ),
                decoration: InputDecoration(
                  hintText: 'Start typing…',
                  hintMaxLines: 10,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    height: 1.66.h,
                    color: kGreyTextColor,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the row with selected users container and send button.
  Widget _buildActionRow(BuildContext context, EventShareListViewModel model) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: selectedUsersContainer(model, context)),
          14.horizontalSpace,
          buildSendButton(context, model),
        ],
      ),
    );
  }

  Widget friendsList(EventShareListViewModel model) {
    List<CommonModelForUsersAndConversations> friends = model.isSearchStarted
        ? model.searchResult
        : model.commonModelForUsersAndConversations;

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: friends.length,
      itemBuilder: (BuildContext context, int index) {
        print(
            "     Name: ${friends[index].title} FriendsRelation: ${friends[index].relation}");
        return SizedBox(
          width: 345.w,
          child: ListTile(
            tileColor: kWhiteColor,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 15.w,
            ),
            onTap: () {
              model.onSelectedGroup(friends[index]);
            },
            leading: Stack(
              clipBehavior: Clip.none,
              children: [
                NetworkImageWidget(
                  url: friends[index].leadingImageUrl,
                  height: 40.h,
                  width: 40.w,
                  isGroup: friends[index].isGroup,
                ),

                ///
                if (!friends[index].isGroup)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Image.asset(
                        friends[index].relation ==
                                FriendsRelation.bestFriend.name
                            ? kBestFriendImage
                            : friends[index].relation ==
                                    FriendsRelation.friend.name
                                ? kFriendImage
                                : kFofImage,
                        width: 19.w,
                        height: 19.h),
                  )
              ],
            ),
            //
            title: Text(friends[index].title,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w500)),
            subtitle: Text(friends[index].subTitle,
                style: Theme.of(context).textTheme.bodySmall),
            trailing: model.ifExists(friends[index])
                ? CircleAvatar(
                    backgroundColor: kCaribbeanCurrentColor,
                    radius: 12.r,
                    child: Image.asset(
                      kCheckedImage,
                      width: 6.w,
                      height: 6.h,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 15.w,
          ),
          child: Divider(height: 0.h),
        );
      },
    );
  }

  AppBar search(BuildContext context, EventShareListViewModel model) {
    return AppBar(
      scrolledUnderElevation: 0,
      backgroundColor: kWhiteColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      leading: IconButton(
        onPressed: () => GoRouter.of(context).pop(),
        icon: Icon(Icons.arrow_back_ios, size: 15.sp, color: kNileBlueColor),
      ),
      title: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.only(left: 0.w),
        width: 290.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          color: kCyanBlueColor,
        ),
        child: TextFormField(
          onChanged: (val) => model.onSearchTextChanged(val),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(vertical: 12.h),
            fillColor: const Color(0xffF4F5F7),
            prefix: null,
            prefixIcon: Image.asset("$kStaticIconsUrl/search_icon.png",
                width: 20.w,
                height: 20.h,
                color: const Color(0xff7A869A).withValues(alpha: .5)),
            hintText: 'Search for a friend or group.',
            hintStyle: Theme.of(context)
                .textTheme
                .displaySmall
                ?.copyWith(color: Color(0xff7A869A).withValues(alpha: .5)),
            //  _inputBorder(context).hintStyle?.copyWith(
            //     color: const Color(0xff7A869A).withValues(alpha: .5)),
            border: _inputBorder(context).border,
            focusedBorder: _inputBorder(context).border,
            enabledBorder: _inputBorder(context).border,
          ),
          // style: subHeadingTextStyle.copyWith(color: kGreyTextColor),
        ),
      ),
    );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(
            border: InputBorder.none,
          );

  Widget selectedUsersContainer(
      EventShareListViewModel model, BuildContext context) {
    return SizedBox(
      height: 20.h,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          scrollDirection: Axis.horizontal,
          itemCount: model.selectedUsers.length,
          separatorBuilder: (BuildContext context, int index) =>
              const Text(", "),
          itemBuilder: (BuildContext context, int index) => Text(
            model.selectedUsers[index].title,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  height: 1.43.h,
                ),
          ),
        ),
      ),
    );
  }

  //

  bool hasNoFriends(EventShareListViewModel model) {
    return model.commonModelForUsersAndConversations.isEmpty &&
        model.state == ViewState.idle;
  }

  Widget buildNoFriendsLottie(context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 45.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: .17.sh),
          LottieAnimationWidget(
              file: kLottieNoFriends,
              description: "",
              height: 163.h,
              width: 253.w),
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
        ],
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

  Widget buildSendButton(
      BuildContext context, EventShareListViewModel viewmodel) {
    return IconButton(
      onPressed: viewmodel.hasMessageContent
          ? () {
              viewmodel.sendMessage();
            }
          : null,
      icon: SizedBox(
        height: 42.h,
        width: 42.w,
        child: CircleAvatar(
          backgroundColor:
              viewmodel.hasMessageContent ? kPrimaryColor : kGreyTextColor,
          foregroundColor: kTransparentColor,
          radius: 24.r,
          child: Center(
            child: Image.asset(kSendImage,
                color: kWhiteColor, width: 19.w, height: 19.h),
          ),
        ),
      ),
    );
  }
}
