import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/custom_widgets/shimmers/list_shimmer.dart';
import 'package:noca/ui/screens/chat_section/archiveChat/archive_chat_view_model.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view_model.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/filter_chips.dart';
import 'package:provider/provider.dart';

class ArchieveChatView extends StatefulWidget {
  const ArchieveChatView({super.key, required this.model});
  final ConversationViewModel model;

  @override
  State<ArchieveChatView> createState() => ArchieveChatViewState();
}

class ArchieveChatViewState extends State<ArchieveChatView> {
  @override
  void initState() {
    super.initState();
    widget.model.addListener(_onModelUpdate);
  }

  @override
  void dispose() {
    widget.model.removeListener(_onModelUpdate);
    super.dispose();
  }

  void _onModelUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (BuildContext context) =>
            ArchivedConversationViewModel(context),
        child: Consumer<ArchivedConversationViewModel>(
          builder: (context, model, child) => CustomProgressIndicator(
              isLoading: model.state == ViewState.busy,
              child: Scaffold(
                backgroundColor: kBackgroundColor,
                appBar: AppBar(
                  title: Center(
                    child: Padding(
                      padding: EdgeInsets.only(right: 50.w),
                      child: Text(
                        "Archived",
                        style: bodyTextStyle.copyWith(
                          color: kNileBlueColor,
                          fontSize: 18.sp,
                        ),
                      ),
                    ),
                  ),
                  elevation: 0,
                  surfaceTintColor: kWhiteColor,
                  shadowColor: kWhiteColor,
                  titleSpacing: 0,
                  backgroundColor: kWhiteColor,
                  leading: Padding(
                    padding: EdgeInsets.only(left: 20.w),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios_new_outlined),
                      onPressed: () {
                        GoRouter.of(context).pop();
                      },
                    ),
                  ),
                  // leadingWidth: 0,
                ),
                body: SafeArea(
                  child: Column(children: [
                    // 10.h.verticalSpace,
                    Container(
                      color: kWhiteColor,
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      child: ConversationFilterChips(
                        conversationViewModel: model,
                        chipsContainerColor: kWhiteColor,
                        height: 32.h,
                        isArchivedFilters: true,
                      ),
                    ),

                    conversationNotLoaded(model)
                        ? const ListShimmer()
                        : conversationIsEmpty(model)
                            ? noConversations()
                            : conversationList(model),

                    // Add minimum height to ensure refresh indicator works
                    if (model.isLoadingMoreChats)
                      SizedBox(
                          height: MediaQuery.of(context).size.height * 0.02),
                    // if (model.isLoadingMoreChats)
                    SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                  ]),
                ),
              )),
        ));
  }

  Widget conversationList(ArchivedConversationViewModel model) {
    final conversationList = model.archivedConversationList;

    return Card(
      elevation: 0,
      margin: EdgeInsets.only(left: 14.w, right: 14.w, top: 14.h),
      shape: RoundedRectangleBorder(
        borderRadius: model.archivedCount != 0
            ? BorderRadius.only(
                bottomLeft: Radius.circular(8.r),
                bottomRight: Radius.circular(8.r),
              )
            : BorderRadius.circular(8.r),
      ),
      child: ScrollConfiguration(
          behavior: CustomScrollBehavior(),
          child: RefreshIndicator(
            key: model.refreshIndicatorKey,
            onRefresh: () async {
              await model.handleOnRefresh();
            },
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (notification) {
                if (notification.metrics.pixels ==
                        notification.metrics.maxScrollExtent &&
                    !model.isLoadingMoreChats) {
                  model.getMoreArchiveChats();
                }
                // Don't consume the notification so RefreshIndicator can work
                return false;
              },
              child: Container(
                decoration: BoxDecoration(
                  // color: kCyanBlueColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                // margin: EdgeInsets.all(14.w),
                child: ListView.separated(
                  // physics: const NeverScrollableScrollPhysics(),
                  // padding: EdgeInsets.all(14.w),
                  padding: EdgeInsets.zero,
                  itemCount: conversationList.length,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    var conversation = conversationList[index];
                    ConversationUserModel? user;
                    if (!isGroup(conversation)) {
                      user = model.getTargetUser(conversation);
                    }
                    return Dismissible(
                      key: Key(conversation.id.toString()),
                      secondaryBackground: slideLeftBackground(context),
                      background: slideRightBackground(context),
                      onDismissed: (direction) {},
                      confirmDismiss: (direction) async {
                        await GoRouter.of(context)
                            .push("/error_dialog", extra: {
                          "title": "Unarchive this conversation?",
                          "subTitle": kUnarchiveConfirmationText,
                          "icon": kUnarchiveImage,
                          "okButtonText": "Unarchive",
                          "cancelButtonText": "No",
                          "normalPadding": true,
                          "onPressed": () async {
                            bool isUnarchive =
                                await model.archiveConversation(conversation);
                            setState(() {
                              if (isUnarchive) {
                                model.archivedConversationList.removeWhere(
                                    (element) => element.id == conversation.id);
                                widget.model.conversationList.addIf(
                                    (element) => element.id == conversation.id,
                                    conversation);

                                widget.model.notifyListeners();
                                widget.model.handleOnRefresh();

                                // widget.model.getConversations(isRefresh: false);
                              }
                            });
                            if (model.archivedConversationList.isEmpty) {
                              model.archivedCount = 0;
                              model.notifyListeners();
                            }
                            model.getArchiveChats(isRefresh: false);
                            return Future(() => true);
                          }
                        });

                        return Future(() => false);
                      },
                      child: ListTile(
                        onTap: () =>
                            _handleTileClick(conversation, model, context),
                        tileColor: model.handleTileColor(conversation),
                        // _handleTileColor(model, conversation),
                        leading: InkWell(
                          onTap: user?.user?.id != null
                              ? () {
                                  _handleLeadingIconClick(
                                      conversation, model, user, context);
                                }
                              : null,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              NetworkImageWidget(
                                isGroup: isGroup(conversation),
                                url: isGroup(conversation)
                                    ? conversation.profilePicture ?? ""
                                    : user?.user?.imageUrl ?? "",
                                height: 40.h,
                                width: 40.w,
                              ),
                              if (!isGroup(conversation)) ...[
                                if (user?.user?.isOnline ?? false)
                                  Positioned(
                                    bottom: 0,
                                    right: -3.w,
                                    child: Container(
                                      height: 8.h,
                                      width: 8.w,
                                      decoration: ShapeDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        shape: const CircleBorder(),
                                      ),
                                    ),
                                  ),
                                if (user?.user?.id != null)
                                  Positioned(
                                    bottom: -4,
                                    left: -4,
                                    child: Image.asset(
                                        conversation.isBestFriend == true
                                            ? kBestFriendImage
                                            : conversation.isFriend == true
                                                ? kFriendImage
                                                : (conversation.hasMutualFriends ==
                                                            false &&
                                                        conversation.isFriend ==
                                                            false)
                                                    ? kUnkownuserImage
                                                    : kFofImage,
                                        width: 20.w,
                                        height: 20.h),
                                  )
                              ]
                            ],
                          ),
                        ),
                        title: Text(
                          isGroup(conversation)
                              ? conversation.name ?? 'Noca Group'
                              : user?.user == null
                                  ? "Noca User"
                                  : "${user?.user?.firstName?.capitalize ?? ''} "
                                      "${user?.user?.lastName?.capitalize ?? ''}",
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                  fontSize: 14.sp, color: kGreyTextColor),
                        ),
                        subtitle: Text(
                            isGroup(conversation)
                                ? conversation.lastMessage ?? ""
                                : conversation.isUserTYping
                                    ? "typing..."
                                    : conversation.lastMessage.validateNull,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: kNileBlueColor,
                                  overflow: TextOverflow.ellipsis,
                                )),
                        trailing: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              // "",
                              conversation.timeAgo ?? "",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: 10.sp,
                                    height: 1.2.h,
                                    letterSpacing: -0.2,
                                    color: kGreyTextColor,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            ),
                            // .animate(delay: 800.ms).fade(begin: 0.2),

                            9.0.heightSizeBox,
                            if (!isGroup(conversation))
                              if (model.isUnread(conversation: conversation))
                                Container(
                                  height: 8.h,
                                  width: 8.w,
                                  decoration: const ShapeDecoration(
                                    color: kCoralColor,
                                    shape: CircleBorder(),
                                  ),
                                ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Divider(
                        height: 0.h,
                        color: kCyanBlueColor,
                      ),
                    );
                  },
                ),
              ),
            ),
          )),
    );
  }

  // _unRead(ConversationModel conversation, ConversationUserModel? user,
  //     ArchivedConversationViewModel viewModel) {
  //   final currentUserFromConversation = viewModel.getCurrentUser(conversation);
  //   return !(currentUserFromConversation?.lastMessageStatus ?? false) &&
  //       conversation.lastMessage != null &&
  //       viewModel.authService.userProfile?.id != conversation.lastMessageFrom;
  // }

  unRead(ArchivedConversationViewModel viewModel,
      ConversationModel conversation, ConversationUserModel? user) {
    final currentUserFromConversation = viewModel.getCurrentUser(conversation);
    print(
        "currentUserFromConversation?.lastMessageStatus => ${currentUserFromConversation?.lastMessageStatus}");

    return !(currentUserFromConversation?.lastMessageStatus ?? false);
  }

  Padding noConversations() {
    return Padding(
      padding: EdgeInsets.only(top: 100.h),
      child: LottieAnimationWidget(
        file: kLottieNoConversation,
        description: "No Archives",
        height: 250.h,
        width: 250.w,
      ),
    );
  }

  bool conversationIsEmpty(ArchivedConversationViewModel model) {
    return model.archivedConversationList.isEmpty;
  }

  conversationNotLoaded(ArchivedConversationViewModel model) {
    return !model.isArchivedLoaded;
  }

  void _handleTileClick(ConversationModel conversation,
      ArchivedConversationViewModel model, context) async {
    if (isGroup(conversation)) {
      if (!(isConversationSeen(conversation))) {
        conversation.lastMessageStatus = true;
        model.chatService.socket
            .emit("conversation_last_message", conversation.id);
      }

      ///group chat screen
      GroupModel? updatedGroup = await GoRouter.of(context).push(
          "${AppRoutes.conversationPath}${AppRoutes.groupChatPath}",
          extra: {
            "group": GroupModel(
                adminId: conversation.adminId!,
                groupName: conversation.name ?? "",
                profilePicture: conversation.profilePicture ?? "",
                id: conversation.id!,
                description: conversation.description ?? "",
                updatedAt: conversation.updatedAt.toString(),
                createdAt: conversation.createdAt.toString(),
                conversationUsers: conversation.conversationUsers ?? [])
          }) as GroupModel?;
      if (updatedGroup != null) {
        conversation.name = updatedGroup.groupName;
        conversation.description = updatedGroup.description;
        conversation.profilePicture = updatedGroup.profilePicture;
        model.notifyListeners();
      }
      model.getArchiveChats(isRefresh: false);
    } else {
      // print(conversation.targetUser?.user?.firstName);
      conversation.lastMessageStatus = true;
      model.notifyListeners();
      await model.readMessage(conversation);
      model.referenceToChatScreen(conversation);
      model.socketListening();
    }
  }

  _handleLeadingIconClick(
      ConversationModel conversation,
      ArchivedConversationViewModel model,
      ConversationUserModel? user,
      context) async {
    // if (model.users[index].id != 0) {
    GroupModel group = GroupModel(
        id: conversation.id!,
        groupName: conversation.name ?? "",
        description: conversation.description ?? "",
        adminId: conversation.adminId ?? 0,
        updatedAt: conversation.updatedAt.toString(),
        createdAt: conversation.createdAt.toString(),
        conversationUsers: conversation.conversationUsers ?? [],
        profilePicture: conversation.profilePicture ?? "");
    if (isGroup(conversation)) {
      GroupModel? updatedGroup = await GoRouter.of(context).push(
          "${AppRoutes.conversationPath}${AppRoutes.groupDetailPath}",
          extra: {"group": group}) as GroupModel?;

      if (updatedGroup != null) {
        conversation.name = updatedGroup.groupName;
        conversation.description = updatedGroup.description;
        conversation.profilePicture = updatedGroup.profilePicture;
        model.notifyListeners();
      }
      model.getArchiveChats(isRefresh: false);
    } else {
      model.navigateToFriendsProfile(context, user?.user?.id);
    }
  }

  bool isConversationSeen(ConversationModel conversation) =>
      conversation.lastMessageStatus ?? false;

  slideRightBackground(BuildContext context) {
    return Container(
      width: 100.w,
      color: kPrimaryColor,
      child: Padding(
        padding: EdgeInsets.only(left: 45.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              "$kStaticIconsUrl/unarchive_icon.png",
              height: 28.h,
              width: 28.w,
              color: kWhiteColor,
            ),
            25.w.horizontalSpace,
            Text(
              "Unarchive",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: kWhiteColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  slideLeftBackground(BuildContext context) {
    return Container(
      width: 100.w,
      color: kPrimaryColor,
      child: Padding(
        padding: EdgeInsets.only(right: 40.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              "Unarchive",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: kWhiteColor,
                  ),
            ),
            20.w.horizontalSpace,
            Image.asset(
              "$kStaticIconsUrl/unarchive_icon.png",
              height: 28.h,
              width: 28.w,
              color: kWhiteColor,
            ),
          ],
        ),
      ),
    );
  }

  bool isGroup(ConversationModel conversation) => conversation.type == "group";
}
