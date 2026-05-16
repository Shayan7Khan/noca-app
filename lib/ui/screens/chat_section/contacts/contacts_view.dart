import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/chat_section/contacts/contacts_view_model.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';

class ContactsView extends StatelessWidget {
  const ContactsView(
      {super.key,
      this.addNewMembers = false,
      this.alreadyMembers = const [],
      this.isPostGroup = false,
      this.postRespondants = const []});
  final bool addNewMembers;
  final List<User> alreadyMembers;
  final List<TargetUser> postRespondants;
  final bool isPostGroup;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ContactsViewModel(alreadyMembers),
      child: Consumer<ContactsViewModel>(builder: (context, model, child) {
        return CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            appBar: search(context, model),
            floatingActionButton: noFriends(model)
                ? addNewFriendsButton(context)
                : floatingActionButton(model, context),
            body: Column(
              children: [
                selectedUsersContainer(model, context),

                ///
                noFriends(model)
                    ? buildNoFriendsLottie(context)
                    : Expanded(
                        child: SingleChildScrollView(child: friendsList(model)),
                      ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget friendsList(ContactsViewModel model) {
    final friends =
        model.isSearchStarted ? model.searchResult : model.myFriends;

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: friends.length,
      itemBuilder: (BuildContext context, int index) => SizedBox(
        width: 345.w,
        child: ListTile(
          tileColor: kWhiteColor,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 15.w,
          ),
          onTap: () {
            model.onSelecUser(friends[index]);
          },
          leading: Stack(
            clipBehavior: Clip.none,
            children: [
              NetworkImageWidget(
                  url: friends[index].imageUrl ?? "",
                  height: 40.h,
                  width: 40.w),

              ///
              Positioned(
                top: -4,
                right: -4,
                child: Image.asset(
                    friends[index].relation == FriendsRelation.bestFriend
                        ? kBestFriendImage
                        : friends[index].relation == FriendsRelation.friend
                            ? kFriendImage
                            : kFofImage,
                    width: 19.w,
                    height: 19.h),
              )
            ],
          ),
          title: Text("${friends[index].firstName} ${friends[index].lastName}",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500)),
          subtitle: Text(friends[index].userName ?? '',
              style: Theme.of(context).textTheme.bodySmall),
          trailing: model.selectedUserIds.contains(friends[index].id)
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
      ),
      separatorBuilder: (BuildContext context, int index) {
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 15.w,
          ),
          child: Divider(
            height: 0.h,
            color: kCyanBlueColor,
          ),
        );
      },
    );
  }

  AppBar search(BuildContext context, ContactsViewModel model) {
    return AppBar(
      scrolledUnderElevation: 0,
      backgroundColor: kWhiteColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      leading:
          //SizedBox(width: 0.w),
          IconButton(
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
            hintStyle: _inputBorder(context).hintStyle?.copyWith(
                color: const Color(0xff7A869A).withValues(alpha: .5)),
            border: _inputBorder(context).border,
            focusedBorder: _inputBorder(context).border,
            enabledBorder: _inputBorder(context).border,
          ),
        ),
      ),
    );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(
            border: InputBorder.none,
          );

  Container selectedUsersContainer(
      ContactsViewModel model, BuildContext context) {
    return Container(
        height: model.selectedUserIds.isEmpty ? 0.h : 120.h,
        width: MediaQuery.of(context).size.width,
        color: kWhiteColor,
        margin: EdgeInsets.symmetric(vertical: 8.h),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: SizedBox(
          height: 60.h,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              scrollDirection: Axis.horizontal,
              itemCount: model.selectedUsers.length,
              separatorBuilder: (BuildContext context, int index) =>
                  10.0.horizontalSpace,
              itemBuilder: (BuildContext context, int index) => Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      NetworkImageWidget(
                          url: model.selectedUsers[index].imageUrl ?? "",
                          height: 40.h,
                          width: 40.w),

                      ///
                      Positioned(
                          top: -23.h,
                          right: -22.w,
                          child: IconButton(
                              onPressed: () {
                                model.removeItem(model.selectedUsers[index]);
                              },
                              tooltip: "remove",
                              icon: InkWell(
                                radius: 30.r,
                                splashColor: kGreyColor,
                                onTap: () {
                                  model.removeItem(model.selectedUsers[index]);
                                },
                                child: Container(
                                  padding: EdgeInsets.all(2.r),
                                  decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: kWhiteColor),
                                  child: CircleAvatar(
                                      radius: 8.r,
                                      backgroundColor: kCaribbeanCurrentColor,
                                      child: Icon(
                                        Icons.close,
                                        size: 8.5.sp,
                                        color: kWhiteColor,
                                      )),
                                ),
                              ))),
                    ],
                  ),
                  Text(
                    "${model.selectedUsers[index].firstName} ${model.selectedUsers[index].lastName}",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          overflow: TextOverflow.ellipsis,
                          color: kBestFriendTextColor,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w400,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  Widget floatingActionButton(ContactsViewModel model, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: const [0.1, 0.9],
          colors: [
            model.myFriends.isEmpty ? kGreyColor : kPrimaryColor,
            model.myFriends.isEmpty ? kGreyColor : kSandyBrownColor,
          ],
        ),
      ),
      child: FloatingActionButton(
        tooltip: "add members",
        highlightElevation: 0,
        backgroundColor: kTransparentColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
        onPressed: model.myFriends.isEmpty
            ? null
            : () {
                if (model.selectedUserIds.isEmpty) {
                  GoRouter.of(context).push("/error_dialog", extra: {
                    "title": "Select Users",
                    "subTitle": "Select at least one user",
                    "icon": "$kFriendsUrl/warning1.png",
                    "okButtonText": "Ok",
                    "cancelButtonText": "No",
                    "isIncludeCancelButton": false,
                    "onPressed": () {}
                  });
                  return;
                }
                if (addNewMembers) {
                  GoRouter.of(context).pop(model.selectedUsers);
                } else {
                  GoRouter.of(context).push(AppRoutes.createGroupChatPath,
                      extra: {"selectedUsers": model.selectedUsers});
                }
              },
        child: const Icon(Icons.arrow_forward, color: kWhiteColor),
      ),
    );
  }

  bool noFriends(ContactsViewModel model) =>
      model.myFriends.isEmpty && model.state == ViewState.idle;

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
          GoRouter.of(context).push(AppRoutes.searchPath);
        },
        label: Text(
          "Add New Friend",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: kWhiteColor,
              ),
        ),
        icon: Image.asset("$kStaticIconsUrl/add_member.png",
            height: 20.w, width: 20.w),
      ),
    );
  }
}
