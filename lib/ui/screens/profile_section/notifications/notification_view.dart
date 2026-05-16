import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/shimmers/list_shimmer.dart';
import 'package:noca/ui/screens/profile_section/notifications/notification_view_model.dart';
import 'package:provider/provider.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => NotificationViewModel(context),
      child: Consumer<NotificationViewModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                      height: 60.h,
                      width: MediaQuery.of(context).size.width,
                      color: kWhiteColor),
                  Container(
                    decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(8.r)),
                    margin: EdgeInsets.all(14.h),
                    padding:
                        EdgeInsets.only(left: 23.w, right: 21.w, top: 21.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              padding: EdgeInsets.only(right: 14.w),
                              onPressed: () {
                                GoRouter.of(context).pop();
                              },
                              icon: const Icon(Icons.arrow_back_ios, size: 17),
                            ),
                            Text(
                              "Notifications",
                              style: bodyTextStyle.copyWith(
                                  color: kNileBlueColor, fontSize: 18.sp),
                            ),
                            const Expanded(child: SizedBox()),
                            if ((model.earlierNotifications).isNotEmpty)
                              getPopUpMenu("Delete All", onTap: (val) {
                                ///
                                model.deleteAllNotifications();
                              }),
                          ],
                        ),

                        //////
                        //////
                        if (!model.isNotificationsLoaded)
                          const ListShimmer(itemCount: 5)
                        else if (model.newNotifications.isEmpty &&
                            model.earlierNotifications.isEmpty) ...[
                          SizedBox(height: 50.h),
                          emptyNotifications(),
                        ],
                        if (model.newNotifications.isNotEmpty) ...[
                          // SizedBox(height: 21.h),
                          SizedBox(height: 21.h),
                          Text(
                            "New Notifications".toUpperCase(),
                            style: bodyTextStyle.copyWith(
                              color: kSlateGreyColor.withValues(alpha: 0.7),
                              fontSize: 12.sp,
                              height: 1.5,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const Divider(
                            color: kCyanBlueColor,
                          ),
                          recentNotificationList(model),
                        ],
                        if (model.earlierNotifications.isNotEmpty) ...[
                          SizedBox(height: 21.h),
                          Text(
                            "Earlier Notifications".toUpperCase(),
                            style: bodyTextStyle.copyWith(
                                color: kSlateGreyColor.withValues(alpha: 0.7),
                                fontSize: 12.sp,
                                height: 1.5,
                                letterSpacing: 0.8),
                          ),
                          const Divider(
                            color: kCyanBlueColor,
                          ),
                          earlierNotificationList(model)
                        ]
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget earlierNotificationList(NotificationViewModel model) {
    model.log.w("earlier notifications ${model.earlierNotifications.length}");
    return ListView.separated(
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      itemCount: model.earlierNotifications.length,
      itemBuilder: (BuildContext context, int index) {
        final notification = model.earlierNotifications.validateNull[index];
        return
            //  isDifferentUser(notification)
            //     ?
            buildNotificationTile(
          context,
          kAzureColor.withValues(alpha: 0.2),
          onTap: () {
            ///
            if (notification.notificationType == "message") {
              ChatUser chatUser = ChatUser(
                id: notification.source?.id,
                firstName: notification.source?.firstName ?? '',
                lastName: notification.source?.lastName ?? '',
                imageUrl: notification.source?.imageUrl ?? '',
                chatId: notification.chatId ?? 0,
              );

              ///
              GoRouter.of(context).push(
                  "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
                  extra: {"user": chatUser});
            } else if (notification.notificationType == "friendRequest") {
              GoRouter.of(context).push(AppRoutes.friendsPath,
                  extra: {"index": 1, "friendsScreenTabIndex": 1});
            } else if (notification.notificationType == "requestAccept") {
              GoRouter.of(context).push(AppRoutes.friendsPath,
                  extra: {"index": 1, "friendsScreenTabIndex": 0});
            }
          },
          title:
              "${notification.source?.firstName} ${notification.source?.lastName}",
          description: notification.content ?? "",
          imageUrl: notification.source?.imageUrl ?? "",
          timeAgo: notification.timeAgo,
          onPopUpClick: (val) => model.deleteNotification(notification.id ?? 0),
        ); // : const SizedBox();
      },
      separatorBuilder: (BuildContext context, int index) {
        return const Divider(
          height: 0,
          color: kCyanBlueColor,
        );
      },
    );
  }

  Widget recentNotificationList(NotificationViewModel model) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      //
      itemCount: model.newNotifications.length,
      itemBuilder: (BuildContext context, int index) {
        final notification = model.newNotifications.validateNull[index];
        return
            // isDifferentUser(notification)
            //     ?
            buildNotificationTile(
          context,
          kAzureColor.withValues(alpha: 0.2),
          onTap: () {
            ///
            if (notification.notificationType == "message") {
              ChatUser chatUser = ChatUser(
                id: notification.source?.id,
                firstName: notification.source?.firstName ?? '',
                lastName: notification.source?.lastName ?? '',
                imageUrl: notification.source?.imageUrl ?? '',
                chatId: notification.chatId ?? 0,
              );

              ///
              // Get.to(() => ChatView(user: chatUser));
              GoRouter.of(context).push(
                  "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
                  extra: {"user": chatUser});
            } else if (notification.notificationType == "friendRequest") {
              GoRouter.of(context).push(AppRoutes.friendsPath,
                  extra: {"index": 1, "friendsScreenTabIndex": 1});
              // Get.to(const RootView(index: 1, friendsScreenTabIndex: 1));
            } else if (notification.notificationType == "requestAccept") {
              GoRouter.of(context).push(AppRoutes.friendsPath,
                  extra: {"index": 1, "friendsScreenTabIndex": 0});
              // Get.to(const RootView(index: 1));
            }
          },
          title:
              "${notification.source?.firstName} ${notification.source?.lastName}",
          description: notification.content ?? "",
          imageUrl: notification.source?.imageUrl ?? "",
          timeAgo: notification.timeAgo,
          onPopUpClick: (val) => model.deleteNotification(notification.id ?? 0),
        ); // : const SizedBox();
      },
      separatorBuilder: (BuildContext context, int index) {
        return const Divider(
          height: 0,
          color: kCyanBlueColor,
        );
      },
    );
  }

  Widget buildNotificationTile(BuildContext context, Color backgroundColor,
      {VoidCallback? onTap,
      required dynamic timeAgo,
      String? imageUrl,
      required String title,
      required String description,
      void Function(int)? onPopUpClick}) {
    return ListTile(
      onTap: onTap,
      visualDensity: const VisualDensity(horizontal: -4),
      contentPadding: EdgeInsets.symmetric(vertical: 15.h),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              title,
              textAlign: TextAlign.left,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              timeAgo,
              maxLines: 2,
              textAlign: TextAlign.right,
              style: bodyTextStyle.copyWith(
                fontSize: 11.sp,
                color: kCadetGreyColor,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      subtitle: Text(description.replaceAll(title, title),
          // replaceAll(title, title)
          //in some notification description contain a user full name which shown like Mohammad mohsin khan ....
          // then the requirement were if we have user name it every word first letter should be capital
          // So by the help of replaceAll(title, title) it fixed we received title in correct format.
          // timeAgo,
          style: bodyTextStyle.copyWith(
              color: kCadetGreyColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.w400)),
      leading: SizedBox(
          height: 40.h,
          width: 40.w,
          child: NetworkImageWidget(
              url: imageUrl ?? "", height: 40.h, width: 40.w)),
      trailing: getPopUpMenu("Delete", onTap: onPopUpClick),
    );
  }

  Widget emptyNotifications() {
    return Container(
      height: 660.h,
      padding: EdgeInsets.all(50.h),
      color: kWhiteColor,
      margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      child: Center(
        child: LottieAnimationWidget(
          file: kLottieNotification,
          description: "No Notifications",
          height: 200.h,
          width: 200.w,
        ),
      ),
    );
  }

  getPopUpMenu(String title, {void Function(int)? onTap}) {
    return PopupMenuButton<int>(
      itemBuilder: (context) => [
        // popup menu item 1
        PopupMenuItem(
          value: 1,
          // row has two child icon and text.
          child: Row(
            children: [
              const Icon(Icons.delete),
              SizedBox(width: 10.w),
              Text(title)
            ],
          ),
        ),
      ],
      onSelected: onTap,
      offset: const Offset(0, 40),
      color: kWhiteColor,
      elevation: 2,
      icon: Image.asset(
        kDotVertImage,
        width: 15.w,
        height: 15.h,
        color: kBlackColor,
      ),
    );
  }
}
