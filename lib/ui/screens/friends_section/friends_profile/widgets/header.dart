import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/filled_tonal_button.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';
import 'package:noca/ui/custom_widgets/dialogs/friend_request_dialogue.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/friends_profile_view_model.dart';

import '../../../../../core/models/other_models/friends_model.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.viewModel,
    this.isRequested = "false",
    this.isRequestReceived = "false",
  });
  final FriendsProfileViewModel viewModel;
  final String? isRequested;
  final String? isRequestReceived;
  @override
  Widget build(BuildContext context) {
    FriendsUserDataModel userData =
        viewModel.profileResponse!.userProfile!.userData;

    return Container(
      margin: EdgeInsets.only(left: 14.w, right: 14.w, top: 14.w),
      padding: EdgeInsets.only(left: 0.w, right: 14.w, top: 14.w),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
              onPressed: () {
                GoRouter.of(context).pop();
              },
              icon: Icon(Icons.arrow_back_ios_sharp, size: 14.sp)),
          buildLeadingWidget(userData),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title
                                  buildTitleWidget(userData),
                                  // Subtitle
                                  buildSubtitleWidget(userData),
                                ],
                              ),

                              // Trailing widget (buttons like message or call)
                              buildTrailingWidget(userData, context),
                            ],
                          ),

                          ///
                          SizedBox(height: 10.h),

                          ///if user is your friend you can call and chat him/her
                          if (viewModel
                                  .profileResponse?.userProfile?.isMyFriend ??
                              false)
                            buildContactSection(context)
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTrailingWidget(
      FriendsUserDataModel userData, BuildContext context) {
    //if received request from this user, show 'request received button',
    return isRequestReceived == "true"
        ? buildRequestReceivedButton()
        //if user is your friend then show 'pop up menu' else request user button
        : viewModel.profileResponse?.userProfile?.isMyFriend ?? false
            ? buildPopupMenu(context,
                model: viewModel,
                index: 0,
                userData: viewModel.profileResponse!.userProfile!.userData)
            : buildRequestButton(context);
  }

  Widget buildTitleWidget(FriendsUserDataModel userData) {
    return Padding(
        padding: EdgeInsets.only(bottom: 3.h),
        child: Text(
          '${userData.firstName?.trim() ?? 'Unknown'} ${userData.lastName?.trim() ?? 'User'}',
          style: bodyTextStyle.copyWith(color: kBlackColor, fontSize: 13.sp),
        ));
  }

  Widget buildSubtitleWidget(FriendsUserDataModel userData) {
    return Text(
      "@${userData.userName ?? "userName"}",
      style: bodyTextStyle.copyWith(color: kGreyTextColor, fontSize: 12.sp),
    );
  }

  Widget buildLeadingWidget(FriendsUserDataModel userData) {
    return userData.imageUrl != null
        ? NetworkImageWidget(
            url: userData.imageUrl ?? "",
            width: 48.w,
            height: 48.h,
          )
        : DefaultImageContainer(
            width: 48.w,
            height: 48.h,
          );
  }

  Widget buildContactSection(BuildContext context) {
    return Row(
      // mainAxisAlignment: MainAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: ContactButton(
            // width: 80.w,
            color: kCyanBlueColor,
            imageUrl: kPhoneImage,
            onTap: () async {
              viewModel.dialPhone(viewModel
                  .profileResponse!.userProfile!.userData.mobile.validateNull);
            },
            title: "Call",
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: ContactButton(
            // width: 80.w,
            color: kCyanBlueColor,
            imageUrl: kSendImage,
            onTap: () {
              ///user
              FriendsUserDataModel user =
                  viewModel.profileResponse!.userProfile!.userData;

              ///chat user
              ChatUser chatUSer = ChatUser(
                firstName: user.firstName.validateNull,
                id: user.id.validateNull,
                imageUrl: user.imageUrl.validateNull,
                lastName: user.lastName.validateNull,
              );

              ///chat screen
              // Get.to(ChatView(user: chatUSer));
              GoRouter.of(context).go(
                  "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
                  extra: {"user": chatUSer});
            },
            title: "Chat",
          ),
        ),
        SizedBox(width: 10.w)
      ],
    );
  }

  ///pop up menu
  Widget buildPopupMenu(BuildContext context,
      {required FriendsProfileViewModel model,
      index,
      required FriendsUserDataModel userData}) {
    return PopupMenuButton(
      splashRadius: 40,
      initialValue: 0,
      color: kWhiteColor,
      position: PopupMenuPosition.under,
      onSelected: (val) async {
        if (val == 1) {
          model.toggleBestFriend();
        } else if (val == 2) {
          buildUnfriendDialog(userData, context);
        } else if (val == 3) {
          //show report user dialog
          bool result = false;
          await GoRouter.of(context).push("/reportUserPostDialog", extra: {
            "id": userData.id ?? 0,
            "onReportPost": (int postId) {
              // viewModel.reportPost(postId);
              result = true;
            },
            "onSelectItem": (int index, String title) {
              viewModel.selectReportItem(index, title);
            },
            "reportItemId": viewModel.reportItemId,
            "userName": userData.firstName.validateNull,
            "type": 'User',
          });
          // showDialog(
          //     context: context,
          //     builder: (context) => ReportUserPostDialogue(
          //           id: userData.id ?? 0,
          //           onReportPost: (int index) {
          //             // viewModel.reportPost(postId);
          //             result = true;
          //           },
          //           onSelectItem: (int index, String title) {
          //             viewModel.selectReportItem(index, title);
          //           },
          //           reportItemId: viewModel.reportItemId,
          //           userName: userData.firstName.validateNull,
          //           type: 'User',
          //         ));

          if (result) {
            GoRouter.of(context).push("/error_dialog", extra: {
              "title": "Are you sure you want to report ?",
              "subTitle": Text.rich(
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 16.sp),
                TextSpan(
                  text: 'If you report ',
                  children: <TextSpan>[
                    TextSpan(
                      text: '${userData.firstName}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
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
              // "isIncludeCancelButton": false,
              "onPressed": () {
                // GoRouter.of(context).pop();
                model.reportUser(userData.id.validateNull);
              }
            });
          }
          // buildReportDialog(userData, context);
        }
      },
      constraints: BoxConstraints(maxWidth: 160.w),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10.r))),
      itemBuilder: (context) => <PopupMenuEntry>[
        menuHeader(),
        menuItems(
            title: model.isMyBestFriend(
                    model.profileResponse?.userProfile?.friend ??
                        FriendsModel(friend: FriendsModelUser.dummyUser()))
                ? "Remove best Friend"
                : "Add as best friend",
            imageUrl: kBestImage,
            value: 1),
        menuDivider(),
        menuItems(title: "Unfriend", imageUrl: kUnfriendImage, value: 2),
        menuDivider(),
        menuItems(title: "Report", imageUrl: kDangerImage, value: 3),
      ],
      offset: const Offset(5, -10),
      icon: buildMenuIcon(),
    );
  }

  PopupMenuDivider menuDivider() {
    return const PopupMenuDivider(
      height: 0,
    );
  }

  PopupMenuItem menuHeader() {
    return PopupMenuItem(
      padding: const EdgeInsets.all(0),
      height: 30.h,
      child: Stack(
        alignment: AlignmentDirectional.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -16.h,
            right: 20.w,
            child: CustomPaint(
              size: Size(15.0, 10.h),
              painter: TrianglePainter(
                strokeColor: kGreyTextColor,
                strokeWidth: 10,
                paintingStyle: PaintingStyle.fill,
              ),
            ),
          ),
          Positioned(
            top: -8,
            child: Container(
              height: 18.h,
              width: 160.w,
              decoration: BoxDecoration(
                  color: kGreyTextColor,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10.r),
                      topRight: Radius.circular(10.r))),
            ),
          ),
          Container(
            height: 30.h,
            width: 168.w,
            decoration: BoxDecoration(
              color: kGreyTextColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(5.r),
                topRight: Radius.circular(5.r),
              ),
            ),
            padding: EdgeInsets.only(top: 4.h, left: 16.w),
            child: Text(
              'Manage Friendship',
              style: bodyTextStyle1.copyWith(fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMenuIcon() {
    return Image.asset(
      kDotImage,
      height: 5.h,
      width: 20.w,
    );
  }

  PopupMenuItem<dynamic> menuItems(
      {required String imageUrl, required String title, required int value}) {
    return PopupMenuItem(
      value: value,
      enabled: true,
      height: 30.h,
      padding: EdgeInsets.only(left: 14.w, right: 10.r, top: 0, bottom: 0),
      child: Row(
        children: [
          Image(
            image: AssetImage(imageUrl),
            width: 15.w,
            height: 12.h,
            color: const Color(0xff546A79),
          ),
          SizedBox(width: 20.w),
          Text(
            title,
            style: bodyTextStyle.copyWith(
              color: kNileBlueColor,
              fontSize: 10.sp,
              letterSpacing: -0.2,
              height: 2,
            ),
          ),
        ],
      ),
    );
  }

  buildUnfriendDialog(FriendsUserDataModel? friend, BuildContext context) {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Are you sure you want to unfriend?",
      "subTitle": Text.rich(
        textAlign: TextAlign.center,
        style:
            Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
        TextSpan(
          text: 'Once you unfriend ',
          children: <TextSpan>[
            TextSpan(
              text: '${friend?.firstName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const TextSpan(
              text:
                  ', you will no longer be able to see their posts or interact with their profile.',
            ),
          ],
        ),
      ),
      "icon": "$kFriendsUrl/warning1.png",
      "okButtonText": "Yes",
      "cancelButtonText": "No",
      "onPressed": () {
        viewModel.unFriendUser(friend!.id.validateNull);
      }
    });
  }

  buildReportDialog(FriendsUserDataModel? friend, BuildContext context) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Report User"),
              content: Text(
                  "Do you want to report ${friend?.firstName.validateNull}"),
              actions: [
                TextButton(
                  style: ButtonStyle(
                      foregroundColor: WidgetStateProperty.all(kCoralColor)),
                  onPressed: () => GoRouter.of(context).pop(),
                  child: const Text("No"),
                ),
                TextButton(
                  style: ButtonStyle(
                      foregroundColor: WidgetStateProperty.all(kCoralColor)),
                  onPressed: () =>
                      viewModel.reportUser(friend!.id.validateNull),
                  child: const Text("Yes"),
                ),
              ],
            ));
  }

  ///request button
  Widget buildRequestButton(BuildContext context) {
    return CustomElevatedButton(
      height: 38.h,
      width: 90.w,
      icon: kSendImage,
      iconColor: isRequested == "true" ? kBlackColor : kWhiteColor,
      title: isRequested == "true" ? "Requested" : 'Request',
      backgroundColor:
          isRequested == "true" ? kGreyColor : kCaribbeanCurrentColor,
      includeIcon: true,
      fontColor: isRequested == "true" ? kBlackColor : kWhiteColor,
      onTap: isRequested == "true"
          ? null
          : () {
              showDialog(
                context: context,
                builder: (context) => FriendRequestDialog(
                  userData: viewModel.userData,
                  viewModel: viewModel,
                  mutualFriendsCount: viewModel
                      .profileResponse?.userProfile?.listOfMutualFriends.length,
                ),
              );
            },
      fontSize: 10.sp,
      iconHeight: 12.h,
      iconWidth: 12.h,
    );
  }

  ///request received button
  Widget buildRequestReceivedButton() {
    return CustomElevatedButton(
      height: 38.h,
      width: 97.w,
      icon: kSendImage,
      iconColor: kBlackColor,
      title: "Accept Request",
      backgroundColor: kCaribbeanCurrentColor,
      includeIcon: false,
      fontColor: kWhiteColor,
      onTap: () {
        viewModel.showAcceptDialog();
      },
      fontSize: 10.sp,
      iconHeight: 12.h,
      iconWidth: 12.h,
    );
  }
}
