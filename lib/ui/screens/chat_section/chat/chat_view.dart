// ignore_for_file: deprecated_member_use

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/screens/chat_section/chat/chat_view_model.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/bottom_bar.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/chat_section.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.user});
  final ChatUser user;

  @override
  // ignore: no_logic_in_create_state
  State<ChatView> createState() => _ChatViewState(user: user);
}

class _ChatViewState extends State<ChatView> {
  ChatViewModel? chatViewModel;
  final ChatUser user;

  _ChatViewState({required this.user});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ChatViewModel(
        context,
        user.id,
        user.chatId,
        user.conversationId,
        targetUserPost: user.isPostReply == true ? user.post : null,
      ),
      child: Consumer<ChatViewModel>(
        builder: (context, viewModel, child) {
          chatViewModel = viewModel;
          return Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: kWhiteColor,
            appBar: _appBar(viewModel, context),
            body: WillPopScope(
              onWillPop: () {
                viewModel.onWillPop(context);
                return Future.value(false);
              },
              child: Column(
                children: <Widget>[
                  ///chat section
                  Expanded(
                    child: !viewModel.isMessagesLoaded
                        ? _buildLoadingIndicator()
                        : GestureDetector(
                            onTap: () => viewModel.unFocusTextField(),
                            child: ChatSection(
                              model: viewModel,
                              imageUrl: user.imageUrl.validateNull,
                            ),
                          ),
                  ),
                  5.0.heightSizeBox,
                  //bottom bar
                  !viewModel.isMessagesLoaded
                      ? const SizedBox()
                      : cantChat(viewModel) || isRestricted(viewModel)
                          ? _buildCantSendMessageWidget(context)
                          : ChatBottomBar(model: viewModel),

                  ///
                  5.0.heightSizeBox,
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  AppBar _appBar(ChatViewModel viewModel, BuildContext context) {
    return AppBar(
      backgroundColor: kWhiteColor,
      // shadowColor: kWhiteColor,
      surfaceTintColor: kWhiteColor,
      elevation: 0.3,
      title: Row(
        children: [
          Expanded(
            child: ListTile(
                contentPadding: EdgeInsets.only(right: 8.w),
                onTap: user.id != null
                    ? () {
                        viewModel.resetCurrentChatUserId();
                        navigateToFriendsProfile(context);
                      }
                    : null,
                title: GestureDetector(
                  child: Text(
                      user.firstName == null
                          ? "Noca User"
                          : "${user.firstName.validateNull.capitalize} ${user.lastName.validateNull.capitalize}",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 14.sp,
                          )),
                ),
                subtitle: Text(
                  viewModel.conversationResult == null
                      ? "..."
                      : viewModel.isUserOnline
                          ? viewModel.isTargetTyping
                              ? "Typing..."
                              : "online"
                          : "offline",
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: viewModel.isTargetTyping
                            ? kMidnightGreenColor
                            : smallTitleColor,
                      ),
                ),
                // trailing: const Icon(Icons.more_horiz),
                leading: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    NetworkImageWidget(
                        url: user.imageUrl.validateNull,
                        width: 40.w,
                        height: 40.h),
                    if (viewModel.conversationResult != null)
                      Positioned(
                        bottom: -4,
                        left: -4,
                        child: Image.asset(
                          viewModel.conversationResult?.isBestFriend == true
                              ? kBestFriendImage
                              : viewModel.conversationResult?.isFriend == true
                                  ? kFriendImage
                                  : kFofImage,
                          width: 20.0,
                          height: 20.0,
                        ),
                      )
                  ],
                )),
          ),
          SizedBox(width: 10.w),
          popUpMenu(viewModel),
          SizedBox(width: 15.w),
        ],
      ),
      titleSpacing: 0,
      centerTitle: true,
      leading: IconButton(
        onPressed: () {
          viewModel.resetCurrentChatUserId();
          GoRouter.of(context).pop(true);
        },
        icon: Icon(
          Icons.arrow_back_ios_new,
          size: 19.h,
          color: kNileBlueColor,
        ),
      ),
    );
  }

  popUpMenu(ChatViewModel viewModel) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return PopupMenuButton(
          splashRadius: 0,
          color: kWhiteColor,
          elevation: 10,
          position: PopupMenuPosition.under,
          padding: EdgeInsets.zero,
          onSelected: (val) {},
          constraints:
              BoxConstraints(maxWidth: constraints.maxWidth, minWidth: 175.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.r)),
          ),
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
                      ),
                    ),
                  ),

                  /// "Manage Conversation" Header
                  Positioned(
                    top: -8,
                    left: 0,
                    right: 0,
                    child: SizedBox(
                      width: constraints.maxWidth, // Ensures it stretches fully
                      child: Container(
                        height: 18.h,
                        decoration: BoxDecoration(
                          color: kGreyTextColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10.r),
                            topRight: Radius.circular(10.r),
                          ),
                        ),
                      ),
                    ),
                  ),

                  /// Text inside "Manage Conversation"
                  Container(
                    height: 25.h,
                    width: constraints.maxWidth, // Ensures it takes full width
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    alignment: Alignment.centerLeft,
                    color: kGreyTextColor,

                    child: Text(
                      'Manage Conversation',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12.sp,
                            color: kWhiteColor,
                          ),
                    ),
                  ),
                ],
              ),
            ),

            /// Menu Items
            menuItems(
              context,
              "Delete Conversation",
              '$kStaticIconsUrl/delete_conv.png',
              onTap: () async {
                GoRouter.of(context).push("/error_dialog", extra: {
                  "title": "Delete this conversation?",
                  "subTitle":
                      "Deleting this conversation will permanently remove all messages. This action cannot be undone. Are you sure you want to proceed?",
                  "icon": kdeleteConfirmationImage,
                  "okButtonText": "Delete",
                  "cancelButtonText": "No",
                  "normalPadding": true,
                  "onPressed": () async {
                    viewModel.deleteConversation();
                  }
                });
              },
            ),

            if (user.id != null)
              menuItems(
                context,
                "Report User",
                '$kStaticIconsUrl/report_icon.png',
                onTap: () async {
                  GoRouter.of(context).push("/reportUserPostDialog", extra: {
                    "id": user.id ?? 0,
                    'onReportPost': (int postId) {
                      GoRouter.of(context).push("/error_dialog", extra: {
                        "title": "Are you sure you want to report?",
                        "subTitle": Text.rich(
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 16.sp,
                                  ),
                          TextSpan(
                            text: 'If you report ',
                            children: <TextSpan>[
                              TextSpan(
                                text: '${user.firstName}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const TextSpan(
                                text:
                                    ', our moderation team will review the report and take necessary action if needed.',
                              ),
                            ],
                          ),
                        ),
                        "icon": "$kFriendsUrl/warning1.png",
                        "okButtonText": "Yes",
                        "cancelButtonText": "No",
                        "onPressed": () {
                          viewModel.reportUser();
                        }
                      });
                    },
                    'onSelectItem': (int index, String title) {
                      viewModel.selectReportItem(index, title);
                    },
                    'reportItemId': viewModel.reportItemId,
                    'userName': user.firstName ?? "unknown",
                    'type': 'User',
                  });
                },
              ),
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
      },
    );
  }

  PopupMenuItem<dynamic> menuItems(
      BuildContext context, String title, String icon,
      {required VoidCallback onTap}) {
    return PopupMenuItem(
      padding: EdgeInsets.zero,
      height: 38.h,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(width: 10.w),
          SizedBox(
              height: 24.h,
              width: 24.w,
              child: Image.asset(
                icon,
                color: const Color(0xff374151),
              )),
          SizedBox(width: 10.w),
          Flexible(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xff200E32)),
            ),
          ),
          const Divider(
            color: kGreyColor,
          ),
        ],
      ),
    );
  }

  bool isRestricted(ChatViewModel viewModel) {
    return (viewModel.chatResponse?.body?.isRestricted ?? false);
  }

  bool cantChat(ChatViewModel viewModel) {
    return ((viewModel.createConversationResponse?.success ?? false) == false);
  }

  void navigateToFriendsProfile(BuildContext context) {
    GoRouter.of(context)
        .push(AppRoutes.friendsPath + AppRoutes.friendsProfilePath, extra: {
      "userId": user.id.validateNull,
    });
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

  ///can't send message widget
  Widget _buildCantSendMessageWidget(BuildContext context) => Container(
      height: 60.h,
      width: MediaQuery.of(context).size.width,
      color: kCyanBlueColor,
      child: Center(
        child: Text(
          "Messages have been disabled for this conversation.",
          textAlign: TextAlign.center,
          style: bodyTextStyle.copyWith(
              color: kNileBlueColor.withValues(alpha: 0.6)),
        ),
      ));

  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   // super.didChangeAppLifecycleState(state);
  //   if (state == AppLifecycleState.resumed) {
  //     CustomLogger(className: 'Chat').wtf("resumed in chat");
  //     chatViewModel?.setCurrentChatUserId();
  //     chatViewModel?.connectSocket();
  //   } else if (state == AppLifecycleState.paused ||
  //       state == AppLifecycleState.detached ||
  //       state == AppLifecycleState.inactive) {
  //     CustomLogger(className: 'Chat').wtf("paused in chat");
  //     ///reset current chat user
  //     // chatViewModel?.resetCurrentChatUserId();
  //     // chatViewModel?.clearSocketListeners();
  //   }
  // }
}
