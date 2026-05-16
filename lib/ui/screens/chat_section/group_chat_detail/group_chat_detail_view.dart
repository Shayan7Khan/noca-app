import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:noca/ui/screens/chat_section/group_chat_detail/group_chat_detail_view_model.dart';
import 'package:provider/provider.dart';

class GroupChatDetailView extends StatelessWidget {
  const GroupChatDetailView(
      {super.key,
      required this.group,
      this.editGroup = false,
      this.addNewMembers = false});

  final GroupModel group;
  final bool editGroup;
  final bool addNewMembers;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => GroupChatDetailViewModel(
        group.id,
        group,
        context,
        editGroup: editGroup,
        isAddNewMembers: addNewMembers,
      ),
      child: Consumer<GroupChatDetailViewModel>(
        builder: (context, viewModel, child) => CustomProgressIndicator(
          isLoading: viewModel.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kWhiteColor,
            floatingActionButton:
                isGroupAdmin() ? addNewMembersButton(context, viewModel) : null,
            body: SingleChildScrollView(
              child: Column(children: [
                ///
                groupInfo(context, viewModel),

                ///
                sizedBox(context),

                ///
                members(viewModel, context),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  bool isGroupAdmin() =>
      group.adminId == locator<AuthService>().userProfile?.id;

  Container groupInfo(
      BuildContext context, GroupChatDetailViewModel viewModel) {
    return Container(
      // height: ,
      padding: EdgeInsets.fromLTRB(15.w, 60.h, 25.w, 16.h),
      // color: kWhiteColor,
      child: Column(
        children: [
          ///image and settings button row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios, size: 16.sp),
                onPressed: () => GoRouter.of(context).pop(viewModel.group),
              ),
              const Spacer(),
              Padding(
                  padding: EdgeInsets.only(top: 4.h, left: 2.w),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      viewModel.imageFile != null
                          ? CircleAvatar(
                              radius: 45.r,
                              backgroundImage: FileImage(
                                File(viewModel.imageFile!.path),
                              ),
                            )
                          : NetworkImageWidget(
                              isGroup: true,
                              url: viewModel.group.profilePicture,
                              height: 85.h,
                              width: 85.w,
                            ),
                    ],
                  )
                  // .animate(delay: 100.ms).fadeIn(delay: 100.ms).slide(),
                  ),
              const Spacer(),

              ///setting button
              if (isGroupAdmin())
                Center(
                  child: IconButton(
                    padding: const EdgeInsets.all(0),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      viewModel.navigateToEditView();
                    },
                    icon: CircleAvatar(
                        radius: 16.r,
                        backgroundColor: kCyanBlueColor,
                        child: Image.asset(
                          kUpdateProfileImage,
                          color: kCaribbeanCurrentColor,
                          height: 16.h,
                          width: 16.w,
                        )),
                  ),
                ),
              if (!isGroupAdmin()) const Spacer(),
            ],
          ),
          SizedBox(height: 16.h),

          ///title
          Text(viewModel.group.groupName,
              // "University friends",
              style: Theme.of(context).textTheme.displayLarge),
          SizedBox(height: 12.h),

          ///description
          Padding(
            padding: EdgeInsets.only(left: 45.w, right: 45.w),
            child: Text(viewModel.group.description,
                // ("Welcome to our university squad! 🎓 Connect, stay updated with your fellow classmates in this lively chat"),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: kSquidInkColor,
                    )),
          ),
        ],
      ),
    );
  }

  Container sizedBox(BuildContext context) {
    return Container(
      height: 12.h,
      width: MediaQuery.of(context).size.width,
      color: kCyanBlueColor,
    );
  }

  Container members(GroupChatDetailViewModel viewModel, BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ///
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                kFriendsTwoImage,
                color: kCaribbeanCurrentColor,
                height: 20.h,
                width: 20.w,
              ),
              10.0.horizontalSpace,
              Text(
                viewModel.groupMembers.length < 2
                    ? "Member (${viewModel.groupMembers.length})"
                    : "Members (${viewModel.groupMembers.length})",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 14 / 12,
                    color: kCaribbeanCurrentColor),
              ),
            ],
          ),
          16.0.verticalSpace,

          ///members list
          SingleChildScrollView(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              itemCount: viewModel.groupMembers.length,
              padding: EdgeInsets.only(bottom: 40.w),
              separatorBuilder: (BuildContext context, int index) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w),
                child: const Divider(
                  height: 0,
                  thickness: 1,
                  color: kCyanBlueColor,
                ),
              ),
              itemBuilder: (BuildContext context, int index) => Row(
                children: [
                  Expanded(
                    child: ListTile(
                      tileColor: kWhiteColor,
                      contentPadding: EdgeInsets.zero,
                      onTap: !isGroupMemberIsNotAdmin(viewModel, index)
                          ? null
                          : () {
                              viewModel.navigateToFriendsProfile(
                                  context, viewModel.groupMembers[index].id);
                            },
                      leading: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          NetworkImageWidget(
                              url: viewModel.groupMembers[index].imageUrl ?? "",
                              height: 40.h,
                              width: 40.w),

                          ///
                          if (isGroupMemberIsNotAdmin(viewModel, index))
                            Positioned(
                              top: -6,
                              right: -5,
                              child: Image.asset(
                                  viewModel.groupMembers[index].relation ==
                                          FriendsRelation.bestFriend
                                      ? kBestFriendImage
                                      : viewModel.groupMembers[index]
                                                  .relation ==
                                              FriendsRelation.friend
                                          ? kFriendImage
                                          : kFofImage,
                                  width: 20.0,
                                  height: 20.0),
                            )
                        ],
                      ),
                      title: Text(
                        "${viewModel.groupMembers[index].firstName} ${viewModel.groupMembers[index].lastName}",
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      subtitle: Text(
                          '@${viewModel.groupMembers[index].userName ?? 'username'}',
                          style: Theme.of(context).textTheme.bodySmall),
                      trailing: currentUserIsAdmin(viewModel)
                          ? const SizedBox()
                          : viewModel.group.adminId ==
                                  viewModel.groupMembers[index].id
                              ? SizedBox(
                                  width: 110.w, child: groupAdminTag(context))
                              : null,
                    ),
                  ),
                  if (currentUserIsAdmin(viewModel))
                    dotsWithAdminTag(viewModel, index, context)
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  SizedBox dotsWithAdminTag(
      GroupChatDetailViewModel viewModel, int index, BuildContext context) {
    return SizedBox(
      width: viewModel.group.adminId == viewModel.groupMembers[index].id
          ? 150.w
          : 40.w,
      child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        if (viewModel.group.adminId == viewModel.groupMembers[index].id)
          groupAdminTag(context),
        if (viewModel.group.adminId != viewModel.groupMembers[index].id)
          SizedBox(width: 18.w),
        if (viewModel.group.adminId != viewModel.groupMembers[index].id)
          popUpMenu(
            context,
            viewModel,
            viewModel.groupMembers[index].firstName ?? "",
            viewModel.groupMembers[index].id,
          ),
      ]),
    );
  }

  Container groupAdminTag(BuildContext context) {
    return Container(
        height: 25.h,
        // width: 81.w,
        color: kAtomicTangerineColor.withValues(alpha: .1),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Center(
            child: Text("Admin",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: kAtomicTangerineColor))));
  }

  popUpMenu(BuildContext _, GroupChatDetailViewModel viewModel, String userName,
      int userId) {
    return PopupMenuButton(
      splashRadius: 0,
      color: kWhiteColor,
      elevation: 10,
      position: PopupMenuPosition.under,
      padding: EdgeInsets.zero,
      onSelected: (val) {},
      constraints: BoxConstraints(maxWidth: 146.w),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
        Radius.circular(10.r),
      )),
      itemBuilder: (context) => <PopupMenuEntry>[
        PopupMenuItem(
          padding: EdgeInsets.zero,
          height: 25.h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -16.h,
                right: 8,
                child: CustomPaint(
                    size: Size(15.0, 10.h),
                    painter: TrianglePainter(
                      strokeColor: kGreyTextColor,
                      strokeWidth: 10,
                      paintingStyle: PaintingStyle.fill,
                    )),
              ),
              Positioned(
                  top: -8,
                  child: Container(
                      height: 18.h,
                      width: 146.w,
                      decoration: BoxDecoration(
                          color: kGreyTextColor,
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(10.r),
                              topRight: Radius.circular(10.r))))),
              Container(
                height: 25.h,
                width: 146.w,
                padding: EdgeInsets.only(left: 8.w),
                margin: EdgeInsets.zero,
                color: kGreyTextColor,
                child: Text(
                  'Manage Member',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12.sp, color: kWhiteColor),
                ),
              ),
            ],
          ),
        ),
        menuItems(context, "Remove $userName", kUnfriendImage, onTap: () async {
          GoRouter.of(context).push("/error_dialog", extra: {
            "title": "Are you sure you want to remove ?",
            "subTitle":
                "Are you sure you want to remove $userName from the group chat? This action cannot be undone.",
            "icon": "$kFriendsUrl/warning1.png",
            "okButtonText": "Yes",
            "cancelButtonText": "No",
            "onPressed": () {
              viewModel.removeMember(userId);
            }
          });
          // bool isDelete =
          //     await deleteGroupConfirmationDialog(context, userName);
          // if (isDelete) {
          //   viewModel.removeMember(userId);
          // }
        })
      ],
      initialValue: 0,
      iconSize: 90.h,
      offset: const Offset(5, 10),
      child: Icon(
        Icons.more_vert,
        size: 20.sp,
        color: const Color(0xff344563),
      ),
    );
  }

  Future<bool> deleteGroupConfirmationDialog(context, String userName) async {
    bool value = await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
              title: const Text("Delete "),
              content: Text("Do you want to remove this $userName?"),
              actions: [
                TextButton(
                  onPressed: () {
                    GoRouter.of(context).pop(false);
                  },
                  child: const Text(
                    "No",
                    style: TextStyle(color: kCoralColor),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    GoRouter.of(context).pop(true);
                  },
                  child: const Text(
                    "Yes",
                    style: TextStyle(color: kCoralColor),
                  ),
                ),
              ],
            ));

    return value;
  }

  bool currentUserIsAdmin(GroupChatDetailViewModel viewModel) =>
      viewModel.group.adminId == viewModel.authService.userProfile?.id;

  PopupMenuItem<dynamic> menuItems(
      BuildContext context, String title, String icon,
      {required VoidCallback onTap}) {
    return PopupMenuItem(
      padding: EdgeInsets.zero,
      height: 34.h,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(width: 10.w),
          SizedBox(
              height: 14.h,
              width: 14.w,
              child: Image.asset(
                icon,
                height: 14.h,
                color: const Color(0xff374151),
              )),
          SizedBox(width: 10.w),
          Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const Divider(color: kGreyColor),
        ],
      ),
    );
  }

  bool isGroupMemberIsNotAdmin(GroupChatDetailViewModel viewModel, int index) {
    return viewModel.groupMembers[index].id !=
        viewModel.authService.userProfile?.id;
  }

  Widget addNewMembersButton(
      BuildContext context, GroupChatDetailViewModel viewModel) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: [0.1, 0.9],
          colors: [kPrimaryColor, kSandyBrownColor],
        ),
      ),
      child: FloatingActionButton(
          backgroundColor: kTransparentColor,
          elevation: 0,
          highlightElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          onPressed: () {
            viewModel.navigateToContactsView();
          },
          child: Center(
            child: Image.asset("$kStaticIconsUrl/add_member.png",
                height: 20.w, width: 20.w),
          )),
    );
  }

  showBottomSheet(context, GroupChatDetailViewModel model) {
    showModalBottomSheet<void>(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(height: 30.h),
          ListTile(
            onTap: () {
              GoRouter.of(context).pop();
              // model.getImageFromGallery();
            },
            title: const Text("Gallery"),
            leading: const Icon(Icons.image),
          ),
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          ListTile(
            onTap: () {
              GoRouter.of(context).pop();
              // model.getImageFromCamera();
            },
            title: const Text("Camera"),
            leading: const Icon(Icons.camera),
          ),
        ],
      ),
    );
  }
}
