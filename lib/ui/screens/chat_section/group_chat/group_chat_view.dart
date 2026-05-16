import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/chat_section/group_chat/group_chat_view_model.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/chat_section.dart';
import 'package:provider/provider.dart';
import 'widgets/chat_composer.dart';

class GroupChatView extends StatelessWidget {
  const GroupChatView({super.key, required this.group, this.groupId});
  final GroupModel? group;
  final int? groupId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) =>
          GroupChatViewModel(groupId ?? group?.id ?? 0, group),
      child: Consumer<GroupChatViewModel>(
        builder: (context, viewModel, child) => Scaffold(
          backgroundColor: kWhiteColor,
          body: !viewModel.isGroupLoaded
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(kPrimaryColor),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Loading group chat...',
                        style: TextStyle(
                          color: kGreyTextColor,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : CustomProgressIndicator(
                  isLoading: viewModel.state == ViewState.busy,
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    width: MediaQuery.of(context).size.width,
                    child: Stack(
                      children: [
                        Column(
                          children: <Widget>[
                            Container(color: kWhiteColor, height: 40.h),
                            groupAppBar(context, viewModel),
                            const Divider(height: 0),

                            ///chat section
                            Expanded(
                              child: !viewModel.isMessagesLoaded
                                  ? _buildLoadingIndicator()
                                  : GestureDetector(
                                      onTap: () => viewModel.unFocusTextField(),
                                      child: ChatSection(
                                          model: viewModel, imageUrl: ""),
                                    ),
                            ),
                          ],
                        ),

                        //
                        Positioned(
                            bottom: 0.h,
                            left: 0.w,
                            right: 0.w,
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 0.h),
                              child: Column(
                                children: [
                                  ChatComposer(viewModel: viewModel),
                                ],
                              ),
                            ))
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Row groupAppBar(BuildContext context, GroupChatViewModel viewModel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => GoRouter.of(context).pop(viewModel.group),
          //  viewModel.log.w(viewModel.group.toJson()),
          icon: Icon(Icons.arrow_back_ios_new, size: 19.h),
        ),
        Expanded(
          child: ListTile(
            contentPadding: EdgeInsets.only(right: 20.w),
            onTap: () async {
              GroupModel? updatedGroup = await GoRouter.of(context).push(
                  "${AppRoutes.conversationPath}${AppRoutes.groupDetailPath}",
                  extra: {"group": viewModel.group}) as GroupModel?;

              if (updatedGroup != null) {
                viewModel.group = updatedGroup;
                viewModel.notifyListeners();
              }
            },
            title: Text(viewModel.group?.groupName ?? '',
                // "Group Name",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 14.sp)),
            // trailing: const Icon(Icons.more_horiz),
            leading: NetworkImageWidget(
              isGroup: true,
              url: '',
              width: 40.w,
              height: 40.h,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        customPopUp(viewModel, context),
        SizedBox(width: 15.w),
      ],
    );
  }

  customPopUp(GroupChatViewModel viewModel, BuildContext context) {
    return CustomPopUpMenu(
      title: 'Manage Group',
      topics: currentUserIsAdmin(viewModel)
          ? const [
              "Group Info",
              "Edit Group Info",
              "Add New Member",
              "Delete Group",
            ]
          : const [
              "Group Info",
              "Exit Group",
            ],
      icons: currentUserIsAdmin(viewModel)
          ? const [
              '$kStaticIconsUrl/group_chat/info.png',
              '$kStaticIconsUrl/group_chat/edit.png',
              '$kStaticIconsUrl/group_chat/add.png',
              '$kStaticIconsUrl/group_chat/delete.png',
            ]
          : const [
              '$kStaticIconsUrl/group_chat/info.png',
              '$kStaticIconsUrl/group_chat/delete.png',
            ],
      action: (val) async {
        if (currentUserIsAdmin(viewModel)) {
          handleAdminMenuClick(val, viewModel, context);
        } else {
          handleUserMenuClick(val, viewModel, context);
        }
      },
      // action: (val) async {
      //   if (val == 1) {
      //     GroupModel? updatedGroup = await GoRouter.of(context).push(
      //         "${AppRoutes.conversationPath}${AppRoutes.groupDetailPath}",
      //         extra: {
      //           "group": viewModel.group,
      //         }) as GroupModel?;
      //     if (updatedGroup != null) {
      //       viewModel.group = updatedGroup;
      //       viewModel.notifyListeners();
      //     }
      //   }
      //   if (currentUserIsAdmin(viewModel)) {
      //   } else if (val == 2) {
      //     GroupModel? updatedGroup = await GoRouter.of(context).push(
      //         "${AppRoutes.conversationPath}${AppRoutes.groupDetailPath}",
      //         extra: {
      //           "group": viewModel.group,
      //           "editGroup": true,
      //         }) as GroupModel?;
      //     if (updatedGroup != null) {
      //       viewModel.group = updatedGroup;
      //       viewModel.notifyListeners();
      //     }
      //   } else if (val == 3) {
      //     GroupModel? updatedGroup = await GoRouter.of(context).push(
      //         "${AppRoutes.conversationPath}${AppRoutes.groupDetailPath}",
      //         extra: {
      //           "group": viewModel.group,
      //           "addNewMembers": true,
      //         }) as GroupModel?;
      //     if (updatedGroup != null) {
      //       viewModel.group = updatedGroup;
      //       viewModel.notifyListeners();
      //     }
      //   } else if (val == 4) {
      //     GoRouter.of(context).push("/error_dialog", extra: {
      //       "title": "Are you sure to delete group?",
      //       "subTitle":
      //           "Once you delete group, this will permanently remove all chat history and media for all members. This action is irreversible.",
      //       "icon": "$kStaticIconsUrl/group_chat/delete_group_chat.png",
      //       "okButtonText": "Yes",
      //       "cancelButtonText": "No",
      //       "onPressed": () {
      //         viewModel.deleteGroup(context);
      //       }
      //     });
      //   } else if (val == 5) {
      //     GoRouter.of(context).push("/error_dialog", extra: {
      //       "title": "Do you want to leave group chat?",
      //       "subTitle":
      //           "Please confirm if you want to leave the group chat. You will no longer be able to participate in this conversation.",
      //       "icon": "$kStaticIconsUrl/group_chat/leave_group.png",
      //       "okButtonText": "Yes",
      //       "cancelButtonText": "No",
      //       "onPressed": () {
      //         viewModel.leaveGroup();
      //       }
      //     });
      //   }
      // },
      menuIcon: Image.asset(
        kDotVertImage,
        height: 20.h,
        width: 20.w,
        color: kBlackColor,
      ),
    );
  }

  handleAdminMenuClick(val, viewModel, context) async {
    if (val == 1) {
      await _navigateAndUpdateGroup(context, viewModel,
          editGroup: false, addNewMembers: false);
    } else if (val == 2) {
      await _navigateAndUpdateGroup(
        context,
        viewModel,
        editGroup: true,
        addNewMembers: false,
      );
    } else if (val == 3) {
      await _navigateAndUpdateGroup(
        context,
        viewModel,
        editGroup: false,
        addNewMembers: true,
      );
    } else if (val == 4) {
      _showConfirmationDialog(
        context,
        "Are you sure to delete group?",
        "Once you delete group, this will permanently remove all chat history and media for all members. This action is irreversible.",
        "$kStaticIconsUrl/group_chat/delete_group_chat.png",
        () => viewModel.deleteGroup(context),
      );
    }
  }

  handleUserMenuClick(val, viewModel, context) async {
    if (val == 1) {
      await _navigateAndUpdateGroup(context, viewModel,
          editGroup: false, addNewMembers: false);
    } else if (val == 2) {
      _showConfirmationDialog(
        context,
        "Do you want to leave group chat?",
        "Please confirm if you want to leave the group chat. You will no longer be able to participate in this conversation.",
        "$kStaticIconsUrl/group_chat/leave_group.png",
        viewModel.leaveGroup,
      );
    }
  }

  Future<void> _navigateAndUpdateGroup(
      BuildContext context, GroupChatViewModel viewModel,
      {bool editGroup = false, bool addNewMembers = false}) async {
    const path = "${AppRoutes.conversationPath}${AppRoutes.groupDetailPath}";
    final extra = {
      "group": viewModel.group,
      if (editGroup) "editGroup": true,
      if (addNewMembers) "addNewMembers": true,
    };

    GroupModel? updatedGroup =
        await GoRouter.of(context).push(path, extra: extra) as GroupModel?;
    if (updatedGroup != null) {
      viewModel.group = updatedGroup;
      viewModel.notifyListeners();
    }
  }

  void _showConfirmationDialog(BuildContext context, String title,
      String subTitle, String icon, VoidCallback onPressed) {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": title,
      "subTitle": subTitle,
      "icon": icon,
      "okButtonText": "Yes",
      "cancelButtonText": "No",
      "onPressed": onPressed,
    });
  }

  bool currentUserIsAdmin(GroupChatViewModel viewModel) =>
      viewModel.group?.adminId == viewModel.authService.userProfile?.id;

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
            // 'Leave Group',
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const Divider(color: kGreyColor),
        ],
      ),
    );
  }

  Future<bool> deleteGroupConfirmationDialog(context, title, desc) async {
    bool value = await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
              title: Text(title),
              content: Text(desc),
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

  Widget _buildLoadingIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(kPrimaryColor),
          ),
          SizedBox(height: 16),
          Text(
            'Loading messages...',
            style: TextStyle(
              color: kGreyTextColor,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
