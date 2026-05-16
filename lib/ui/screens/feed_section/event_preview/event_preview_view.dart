import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';
import 'package:noca/ui/custom_widgets/dialogs/friend_request_dialogue.dart';
import 'package:noca/ui/custom_widgets/other/event_card.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/shimmers/post_shimmer.dart';
import 'package:noca/ui/screens/feed_section/event_preview/event_preview_view_model.dart';
import 'package:provider/provider.dart';

//T0D0: work on this
class EventPreview extends StatelessWidget {
  final CustomLogger log = CustomLogger(className: 'Event Preview Class');

  EventPreview({Key? key, required this.id, this.onRefreshFeed})
      : super(key: key);
  final int id;
  final VoidCallback? onRefreshFeed;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          EventPreviewViewModel(id)..onRefreshFeed = onRefreshFeed,
      child:
          Consumer<EventPreviewViewModel>(builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: AppBar(
            backgroundColor: kWhiteColor,
            surfaceTintColor: kWhiteColor,
            title: Text(
              'Event Preview',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(fontSize: 18.sp, color: kSquidInkColor),
            ),
            centerTitle: true,
            leadingWidth: 60.w,
            automaticallyImplyLeading: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 10.h),
                  isLoading(viewModel)
                      ? shimmerList()
                      : EventCard(
                          isEventPreview: true,
                          post: viewModel.post,
                          onTapShowMore: () {
                            viewModel.toggleShowMore();
                          },
                          onToggleInterested: () {
                            viewModel.toggleInterested();
                          },
                          interestedFriends: viewModel.interestedUsers,
                          eventReach: (info) {},
                          isClickable: false,
                          onNotInterested: () {
                            viewModel.markEventAsNotInterested();
                          },
                          onReport: () {
                            GoRouter.of(context)
                                .push("/reportUserPostDialog", extra: {
                              "id": viewModel.post.id,
                              'onReportPost': (int postId) {
                                viewModel.reportEvent(postId, "");
                              },
                              'onSelectItem': (int index, String title) {
                                viewModel.selectReportItem(index, title);
                              },
                              'reportItemId': viewModel.reportItemId,
                              'userName': viewModel.post.user.businessProfile
                                      ?.businessName ??
                                  '',
                              'type': 'Event',
                            });
                          },
                        ),

                  ///
                  Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: 15.w, vertical: 10.h),
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Column(
                        children: [
                          buildHeader(context, viewModel),
                          listViewWidget(viewModel),
                          // SizedBox(height: 10.h),
                        ],
                      )),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  bool isLoading(EventPreviewViewModel viewModel) {
    return viewModel.state == ViewState.busy;
  }

  buildHeader(BuildContext context, EventPreviewViewModel viewModel) {
    List<TargetUser> pResponses = viewModel.interestedUsers;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0.w, vertical: 7.h),
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
      child: Row(
        children: [
          // Title and CircleAvatar
          Text(
            "People Interested in This Event",
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 14.sp,
                  color: kSquidInkColor,
                  height: 19.6.toFigmaHeight(14),
                ),
          ),
          SizedBox(width: 5.w),

          // CircleAvatar
          CircleAvatar(
            backgroundColor: kAtomicTangerineColor,
            radius: 10.r,
            child: Text(
              pResponses.length.toString(),
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: kDimWhiteColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget listViewWidget(EventPreviewViewModel viewModel) {
    List<TargetUser> pResponses = viewModel.interestedUsers;
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      itemCount: pResponses.length,
      itemBuilder: (BuildContext context, int index) {
        return MutualFriendsListTile(
          count: pResponses.length,
          user: pResponses[index],
          onAddFriend: (userId) => viewModel.addFriend(userId),
          viewModel: viewModel,
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return Divider(height: 0);
      },
    );
  }

  Widget shimmerList() {
    return ListView.builder(
        itemCount: 4,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemBuilder: (BuildContext context, int index) => const PostShimmer());
  }
}

class MutualFriendsListTile extends StatelessWidget {
  MutualFriendsListTile({
    super.key,
    required this.count,
    required this.user,
    required this.onAddFriend,
    required this.viewModel,
  });
  final TargetUser user;
  final int count;
  final CustomLogger log = CustomLogger(className: 'Event Preview Class');
  final Function(String userId) onAddFriend;
  final EventPreviewViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    bool isMe = user.id == locator<AuthService>().userProfile?.id;
    return ListTile(
        // contentPadding: EdgeInsets.zero,
        onTap: () {
          log.d("YOLO ${AppRoutes.friendsPath}${AppRoutes.friendsProfilePath}");
          if (!isMe) {
            GoRouter.of(context).push(
                '${AppRoutes.friendsPath}${AppRoutes.friendsProfilePath}',
                extra: {"userId": user.id});
          }
        },
        leading: Container(
          width: 32.w,
          height: 32.h,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
          child: NetworkImageWidget(
            url: user.imageUrl.validateNull,
            // 'https://www.seekpng.com/png/detail/258-2585262_girl-with-laptop-png.png',
            height: 40.h,
            width: 40.w,
          ),
        ),
        title: Text(
          '${user.firstName} ${user.lastName}',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: kNileBlueColor, fontWeight: FontWeight.w600),
        ),
        // .animate(delay: 800.ms).fade(begin: 0.2),
        subtitle: Text(
          isMe ? "You" : '$count mutuals friends',
          style: Theme.of(context)
              .textTheme
              .displaySmall
              ?.copyWith(fontSize: 10.sp, color: kGreyTextColor),
        ),
        // .animate(delay: 800.ms).fade(begin: 0.2),
        trailing: isDifferentUser()
            ? SizedBox(
                width: 97.w,
                height: 32.h,
                child: buildTrailingWidget(context),
              )
            : SizedBox(width: 1.w));
  }

  isDifferentUser() {
    return user.id != locator<AuthService>().userProfile?.id;
  }

  Widget buildTrailingWidget(BuildContext context) {
    if (user.requestReceived ?? false) {
      return buildRequestReceivedButton();
    }

    if (user.requestSent ?? false) {
      return buildRequestSendButton(context);
    }

    return buildRequestButton(context, user.requestSent ?? false);

    // return CustomOutlineButton(
    //   onTap: () {
    //     if ((user.isFriend ?? false)) {
    //       GoRouter.of(context).push(
    //           "${AppRoutes.friendsPath}${AppRoutes.friendsProfilePath}",
    //           extra: {"userId": user.id});
    //     } else {
    //       ///show friend request confirmation dialog
    //       _showFriendRequestDialog(
    //           context, user, (userId) => onAddFriend(userId), viewModel);
    //     }
    //   },
    //   imageUrl: "",
    //   message: (user.isFriend ?? false) ? 'View Profile' : "Request",
    //   includeBorder: false,
    //   height: 32.h,
    //   width: 105.w,
    //   buttonBackgroundColor: kBotticelliColor,
    // );
  }

  ///request send button
  Widget buildRequestSendButton(BuildContext context) {
    return CustomElevatedButton(
      height: 38.h,
      width: 90.w,
      icon: '',
      iconColor: kWhiteColor,
      title: "Requested",
      backgroundColor: kGreyColor,
      includeIcon: false,
      fontColor: kWhiteColor,
      onTap: () {
        // if ((user.isFriend ?? false)) {
        //   GoRouter.of(context).push(
        //       "${AppRoutes.friendsPath}${AppRoutes.friendsProfilePath}",
        //       extra: {"userId": user.id});
        // } else {
        //   ///show friend request confirmation dialog
        //   _showFriendRequestDialog(
        //       context, user, (userId) => onAddFriend(userId), viewModel);
        // }
      },
      fontSize: 10.sp,
      iconHeight: 12.h,
      iconWidth: 12.h,
    );
  }

  Widget buildRequestButton(BuildContext context, bool isRequested) {
    return CustomElevatedButton(
      height: 38.h,
      width: 90.w,
      icon: '',
      iconColor: kWhiteColor,
      title: (user.isFriend ?? false) ? 'View Profile' : "Request",
      backgroundColor: kCaribbeanCurrentColor,
      includeIcon: false,
      fontColor: kWhiteColor,
      onTap: isRequested
          ? null
          : () {
              if ((user.isFriend ?? false)) {
                GoRouter.of(context).push(
                    "${AppRoutes.friendsPath}${AppRoutes.friendsProfilePath}",
                    extra: {"userId": user.id});
              } else {
                ///show friend request confirmation dialog
                _showFriendRequestDialog(
                    context, user, (userId) => onAddFriend(userId), viewModel);
              }
            },
      fontSize: 10.sp,
      iconHeight: 12.h,
      iconWidth: 12.h,
    );
  }

  Widget buildRequestReceivedButton() {
    return CustomElevatedButton(
      height: 38.h,
      width: 110.w,
      icon: kSendImage,
      iconColor: kBlackColor,
      title: "Request Received",
      backgroundColor: kGreyColor,
      includeIcon: false,
      fontColor: kWhiteColor,
      onTap: () {
        // viewModel.showAcceptDialog();
      },
      fontSize: 10.sp,
      iconHeight: 12.h,
      iconWidth: 12.h,
    );
  }

  void _showFriendRequestDialog(
      BuildContext context,
      TargetUser user,
      Function(String userId) onAddFriend,
      EventPreviewViewModel mainViewModel) {
    // Mark dialog as active
    mainViewModel.markDialogActive();

    showDialog(
      context: context,
      builder: (dialogContext) => FriendRequestDialog(
        userData: user,
        viewModel: mainViewModel,
        mutualFriendsCount: null,
        // We don't have mutual friends info in event preview
      ),
    ).then((_) {
      // Mark dialog as inactive when it's closed
      mainViewModel.markDialogInactive();
    });
  }
}
