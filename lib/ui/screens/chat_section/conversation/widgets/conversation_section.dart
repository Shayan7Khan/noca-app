import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/src/extensions/string_extensions.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/custom_widgets/other/section_no_internet_widget.dart';
import 'package:noca/ui/custom_widgets/shimmers/list_shimmer.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view_model.dart';

class ConversationSection extends StatelessWidget {
  final ConversationViewModel model;

  const ConversationSection({Key? key, required this.model}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Show shimmer while loading AND no data from cache
    if (!model.isConversationLoaded && !model.hasDataFromCache) {
      return const ListShimmer();
    }

    // Show "No Internet" widget when offline AND no cache
    if (model.hasNoDataToShow) {
      return noInternetNoDataWidget();
    }

    // Show empty state when online but no conversations
    if (model.conversationList.isEmpty && !model.isOffline) {
      return noConversations();
    }

    // Show conversation list (works for both online and offline with cache)
    return Card(
      elevation: 0,
      margin: EdgeInsets.only(left: 14.w, right: 14.w),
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
        child: ConversationList(viewModel: model),
      ),
    );
  }

  Widget noInternetNoDataWidget() {
    return const SectionNoInternetWidget(sectionName: "conversations");
  }

  Widget noConversations() {
    return ScrollConfiguration(
      behavior: CustomScrollBehavior(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: EdgeInsets.only(top: 100.h),
            child: LottieAnimationWidget(
              file: kLottieNoConversation,
              description: "No Conversations",
              height: 250.h,
              width: 250.w,
            ),
          ),
        ],
      ),
    );
  }
}

class ConversationList extends StatelessWidget {
  const ConversationList({super.key, required this.viewModel});
  final ConversationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final conversationList = viewModel.isSearchStarted
        ? viewModel.searchconversationList
        : viewModel.conversationList;

    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels ==
                notification.metrics.maxScrollExtent &&
            !viewModel.isLoadingMoreChats) {
          viewModel.getMoreConversations();
        }
        // Don't consume the notification so RefreshIndicator can work
        return false;
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: conversationList.length,
        shrinkWrap: true,
        itemBuilder: (BuildContext context, int index) {
          var conversation = conversationList[index];
          ConversationUserModel? user;
          if (!checkIfGroupConversation(conversation)) {
            user = viewModel.getTargetUser(conversation);
          }

          final isGroup = checkIfGroupConversation(conversation);

          return Dismissible(
            key: Key(conversation.id.toString()),
            secondaryBackground: _leftSwipeBackground(context),
            background: _rightSwipeBackgroup(context),
            confirmDismiss: (direction) =>
                _handleDismissConfirmation(direction, conversation, context),
            child: ConversationTile(
              title: _getTitle(conversation, user),
              subTitle: _getSubTitle(conversation, user),
              imageUrl: _getImage(conversation, user),
              trailing: conversation.timeAgo ?? "",
              isOnline: (user?.user?.isOnline ?? false),
              isGroup: isGroup,
              friendTypeImage: user?.user?.id != null
                  ? _getFriendsIcon(conversation, user)
                  : null,
              onTap: () => _handleTileClick(context, conversation, viewModel),
              onLeadingTap: user?.user?.id != null
                  ? () => _handleLeadingIconClick(
                      context, conversation, viewModel, user)
                  : () {},
              unRead: _unRead(conversation, user),
              tileColor: _handleTileColor(viewModel, conversation),
            ),
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Divider(height: 0.h, color: kCyanBlueColor),
          );
        },
      ),
    );
  }

  _getImage(ConversationModel conversation, ConversationUserModel? user) {
    final isGroup = checkIfGroupConversation(conversation);
    return isGroup
        ? conversation.profilePicture ?? ""
        : user?.user?.imageUrl ?? "";
  }

  String _getTitle(
      ConversationModel conversation, ConversationUserModel? user) {
    if (checkIfGroupConversation(conversation)) {
      return conversation.name ?? 'Noca Group';
    }
    if (user?.user == null) {
      return "Noca User";
    }
    return "${user!.user!.firstName?.capitalize ?? ''} ${user.user!.lastName?.capitalize ?? ''}"
        .trim();
  }

  _getSubTitle(ConversationModel conversation, ConversationUserModel? user) {
    return checkIfGroupConversation(conversation)
        ? conversation.lastMessage ?? ""
        : conversation.isUserTYping
            ? "typing..."
            : conversation.lastMessage.validateNull;
  }

  _unRead(ConversationModel conversation, ConversationUserModel? user) {
    final currentUserFromConversation = viewModel.getCurrentUser(conversation);
    return !(currentUserFromConversation?.lastMessageStatus ?? false) &&
        conversation.lastMessage != null &&
        viewModel.authService.userProfile?.id != conversation.lastMessageFrom;
  }

  _getFriendsIcon(ConversationModel conversation, ConversationUserModel? user) {
    if (conversation.isBestFriend == true) return kBestFriendImage;
    if (conversation.isFriend == true) return kFriendImage;

    if (conversation.isFriend == false &&
        conversation.hasMutualFriends == false) {
      return kUnkownuserImage;
    }

    return kFofImage;
  }

  _handleDismissConfirmation(
      DismissDirection direction, ConversationModel conversation, context) {
    if (direction.name == "endToStart") {
      if (!checkIfGroupConversation(conversation)) {
        _deleteConversationActionDialog(conversation, viewModel, context);
      }
    } else {
      _archiveConversationActionDialog(conversation, viewModel, context);
    }

    return Future(() => false);
  }

  _deleteConversationActionDialog(
      ConversationModel conversation, ConversationViewModel model, context) {
    return GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Delete this conversation?",
      "subTitle":
          "Deleting this conversation will permanently remove all messages. This action cannot be undone. Are you sure you want to proceed?",
      "icon": kdeleteConfirmationImage,
      "okButtonText": "Delete",
      "cancelButtonText": "No",
      "normalPadding": true,
      "onPressed": () async {
        bool isDeleted = await model.actionDeleteConversation(conversation);
        if (isDeleted) {
          return Future(() => true);
        }
      }
    });
  }

  _archiveConversationActionDialog(
      ConversationModel conversation, ConversationViewModel model, context) {
    return GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Archive this conversation?",
      "subTitle": kArchivedConfirmationText,
      "icon": kArchiveImage,
      "okButtonText": "Archive",
      "cancelButtonText": "No",
      "normalPadding": true,
      "onPressed": () async {
        bool isArchive = await model.actionArchieveConversation(conversation);
        if (isArchive) {
          return Future(() => true);
        }
      }
    });
  }

  _handleLeadingIconClick(context, ConversationModel conversation,
      ConversationViewModel model, user) async {
    GroupModel group = GroupModel(
        id: conversation.id!,
        groupName: conversation.name ?? "",
        description: conversation.description ?? "",
        adminId: conversation.adminId ?? 0,
        updatedAt: conversation.updatedAt.toString(),
        createdAt: conversation.createdAt.toString(),
        conversationUsers: conversation.conversationUsers ?? [],
        profilePicture: conversation.profilePicture ?? "");
    if (checkIfGroupConversation(conversation)) {
      GroupModel? updatedGroup = await GoRouter.of(context).push(
          "${AppRoutes.conversationPath}${AppRoutes.groupDetailPath}",
          extra: {"group": group}) as GroupModel?;

      if (updatedGroup != null) {
        conversation.name = updatedGroup.groupName;
        conversation.description = updatedGroup.description;
        conversation.profilePicture = updatedGroup.profilePicture;
        model.notifyListeners();
      }
      model.getConversations(isRefresh: false);
    } else {
      model.navigateToFriendsProfile(context, user?.user?.id);
    }
  }

  Color _handleTileColor(
      ConversationViewModel model, ConversationModel conversation) {
    final currentUserFromConversation = viewModel.getCurrentUser(conversation);

    final isUnread =
        (currentUserFromConversation?.lastMessageStatus == false) &&
            (conversation.lastMessage != null) &&
            (model.authService.userProfile?.id != conversation.lastMessageFrom);

    return isUnread ? kWhiteColor : kCyanBlueColor.withValues(alpha: 0.5);
  }

  void _handleTileClick(context, ConversationModel conversation,
      ConversationViewModel model) async {
    if (checkIfGroupConversation(conversation)) {
      if (conversation.adminId == null) return;
      conversation.lastMessageStatus = true;
      model.notifyListeners();
      model.readMessage(conversation);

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
      model.handleOnRefresh(isRefresh: false);
    } else {
      conversation.lastMessageStatus = true;
      model.notifyListeners();
      model.readMessage(conversation);
      model.referenceToChatScreen(conversation);
      model.socketListening();
    }
  }

  bool isConversationSeen(ConversationModel conversation) =>
      conversation.lastMessageStatus ?? false;

  _rightSwipeBackgroup(context) {
    return Container(
      width: 100.w,
      color: kPrimaryColor,
      child: Padding(
        padding: EdgeInsets.only(left: 45.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              "$kStaticIconsUrl/archieve_icon.png",
              height: 28.h,
              width: 28.w,
              color: kWhiteColor,
            ),
            20.w.horizontalSpace,
            Text(
              "Archive",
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

  _leftSwipeBackground(context) {
    return Container(
      width: 100.w,
      color: kVentageColor,
      child: Padding(
        padding: EdgeInsets.only(right: 40.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              "Delete",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: kWhiteColor,
                  ),
            ),
            25.w.horizontalSpace,
            Image.asset(
              "$kStaticIconsUrl/delete_conversation.png",
              height: 28.h,
              width: 28.w,
              color: kWhiteColor,
            ),
          ],
        ),
      ),
    );
  }

  bool checkIfGroupConversation(ConversationModel conversation) =>
      conversation.type == "group";

  Color getTileColor(
      ConversationViewModel model, ConversationModel conversation) {
    return model.authService.userProfile?.id.validateNull ==
            conversation.lastMessageFrom
        ? kCyanBlueColor.withValues(alpha: .5)
        : conversation.lastMessageStatus.isTrue == true
            ? kCyanBlueColor.withValues(alpha: .5)
            : conversation.lastMessage.isEmpty
                ? kCyanBlueColor.withValues(alpha: .5)
                : kWhiteColor;
  }
}

class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.title,
    required this.subTitle,
    required this.imageUrl,
    required this.isOnline,
    required this.isGroup,
    this.friendTypeImage,
    required this.onTap,
    required this.trailing,
    required this.unRead,
    required this.tileColor,
    required this.onLeadingTap,
  });
  final String title, subTitle, imageUrl, trailing;
  final String? friendTypeImage;
  final bool isOnline, isGroup, unRead;
  final void Function() onTap, onLeadingTap;
  final Color tileColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
        onTap: onTap,
        tileColor: tileColor,
        title: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontSize: 14.sp, color: kGreyTextColor),
        ),
        subtitle: Text(subTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kNileBlueColor,
                  overflow: TextOverflow.ellipsis,
                )),
        leading: InkWell(
          onTap: onLeadingTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              NetworkImageWidget(
                isGroup: isGroup,
                url: imageUrl,
                height: 40.h,
                width: 40.w,
              ),
              if (!isGroup) ...[
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: -3.w,
                    child: Container(
                      height: 8.h,
                      width: 8.w,
                      decoration: ShapeDecoration(
                        color: Theme.of(context).colorScheme.secondary,
                        shape: const CircleBorder(),
                      ),
                    ),
                  ),
                if (friendTypeImage != null)
                  Positioned(
                    bottom: -4,
                    left: -4,
                    child: Image.asset(friendTypeImage ?? '',
                        width: 20.w, height: 20.h),
                  )
              ]
            ],
          ),
        ),
        trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                trailing,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 10.sp,
                      height: 1.2.h,
                      letterSpacing: -0.2,
                      color: kGreyTextColor,
                      overflow: TextOverflow.ellipsis,
                    ),
              ),
              9.0.heightSizeBox,
              if (!isGroup)
                Visibility(
                  visible: unRead,
                  child: Container(
                    height: 8.h,
                    width: 8.w,
                    decoration: const ShapeDecoration(
                      color: kCoralColor,
                      shape: CircleBorder(),
                    ),
                  ),
                ),
            ]));
  }
}
