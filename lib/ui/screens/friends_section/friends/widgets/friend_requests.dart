import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/core/models/other_models/friends_request_model.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';
import 'package:noca/ui/custom_widgets/animation/staggered_list_animation.dart';
import 'package:noca/ui/custom_widgets/dialogs/friend_request_validation_dialog.dart';
import 'package:noca/ui/screens/friends_section/friends/friends_view_model.dart';

class FriendRequests extends StatelessWidget {
  const FriendRequests({super.key, required this.friendRequests});
  final List<FriendRequest> friendRequests;

  @override
  Widget build(BuildContext context) {
    return Consumer<FriendsViewModel>(
      builder: (context, model, child) => friendRequests.isEmpty
          ? ListView(
              padding: EdgeInsets.only(right: 90.w, top: 70.h),
              children: [
                buildNoRequestsWidget(),
                Padding(
                  padding: EdgeInsets.only(left: 70.w),
                  child: Text(
                    "You have no friend requests",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: kNileBlueColor.withValues(alpha: 1),
                        fontWeight: FontWeight.w300,
                        fontSize: 14.sp),
                  ),
                )
              ],
            )
          : Container(
              decoration: BoxDecoration(
                  // color: kWhiteColor,
                  borderRadius: BorderRadius.circular(5.r)),
              margin: EdgeInsets.only(left: 15.w, top: 14.h, right: 15.w),
              child: buildRequestsListWidget(model),
            ),
    );
  }

  Widget buildRequestsListWidget(FriendsViewModel model) {
    return ListView.separated(
      // physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: friendRequests.length,
      shrinkWrap: true,
      itemBuilder: (BuildContext context, int index) => AnimationList(
        index: index,
        child: buildFriendRequestTile(index, model, context),
      ),
      separatorBuilder: (BuildContext context, int index) => const Divider(
        height: 0,
        color: kCyanBlueColor,
      ),
    );
  }

  Widget buildFriendRequestTile(
      int index, FriendsViewModel model, BuildContext context) {
    final friendRequest = friendRequests[index];
    final user = friendRequest.source;

    return Container(
      color: kWhiteColor,
      child: ListTile(
        onTap: () {
          GoRouter.of(context).push(
            AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
            extra: {
              "isRequestReceived": 'true',
              "userId": user?.id,
            },
          );
        },
        tileColor: kWhiteColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
        title: Padding(
          padding: EdgeInsets.only(top: 12.h, bottom: 5.h),
          child: RichText(
            text: TextSpan(
              text: "${user?.firstName?.trim()} ${user?.lastName?.trim()} ",
              style: bodyTextStyle.copyWith(
                color: kBlackColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                height: 1.2,
                letterSpacing: -0.2,
              ),
              children: <TextSpan>[
                TextSpan(
                  text: kSentAFriendRequest,
                  style: friendRequestDescriptionStyle.copyWith(
                      overflow: TextOverflow.ellipsis),
                )
              ],
            ),
          ),
        ),
        subtitle: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                friendRequest.listOfMutualFriends != null
                    ? "${friendRequest.timeAgo} . ${friendRequest.listOfMutualFriends?.length.toString()} Mutual"
                    : "0 Mutual",
                style: friendRequestSubtitle),
            Expanded(child: buildFriendRequestButtons(index, model, context)),
          ],
        ),
        leading: user?.imageUrl != null
            ? NetworkImageWidget(
                url: user?.imageUrl ?? '', height: 40.h, width: 40.w)
            : DefaultImageContainer(height: 40.h, width: 40.h),
      ),
    );
  }

  Widget buildFriendRequestButtons(
      int index, FriendsViewModel model, BuildContext context) {
    final friendRequest = friendRequests[index];
    bool isNumeric(String? s) {
      if (s == null) {
        return false;
      }
      return double.tryParse(s) != null;
    }

    String excludeNonNumericCharacters(String inputString) {
      String outputString = "";
      for (int i = 0; i < inputString.length; i++) {
        if (isNumeric(inputString[i])) {
          outputString += inputString[i];
        }
      }
      return outputString;
    }

    showAcceptDialog() async {
      await GoRouter.of(context)
          .push("/friendRequestAcceptRejectDialog", extra: {
        'friendImageUrl': friendRequest.source?.imageUrl ?? '',
        'friendName': '${friendRequest.source?.firstName?.trim()} '
            '${friendRequest.source?.lastName?.trim()}',
        'note': friendRequest.note ?? "No notes attached",
        'onAccept': (String phoneNumber) async {
          if (model.requestValidationTextCntrl.text.isNotEmpty) {
            await model.acceptFriendRequest(friendRequest.fkSourceId!);
          }
        },
        'onReject': () {
          GoRouter.of(context).pop();
          model.showRejectConfirmationDialogue(friendRequest.fkSourceId);
        },
        'onCodeChange': (code) {
          model.acceptBody.code = "+${code.dialCode}";
        },
        'onPhoneNumberChanged': (phone) {
          // /exclude non numeric characters
          String outputString =
              excludeNonNumericCharacters(phone.number.toString());
          model.log.d(outputString);

          ///phone number is updated
          phone.number = outputString;

          ///assign to controller
          model.requestValidationTextCntrl.text = outputString;
          model.acceptBody.code = phone.countryCode;
          model.acceptBody.phone = phone.number;

          ///move cursor to the end
          model.requestValidationTextCntrl.selection =
              TextSelection.fromPosition(TextPosition(
                  offset: model.requestValidationTextCntrl.text.length));
        },
        'numberDoesntMatch': model.numberDoesntMatch,
        'phoneController': model.requestValidationTextCntrl,
      });
      // showDialog(
      //   context: context,
      //   builder: (context) => AnimatedContainer(
      //     duration: const Duration(milliseconds: 700),
      //     curve: Curves.bounceIn,
      //     child: RequestValidationDialogue(
      //       friendImageUrl: friendRequest.source?.imageUrl ?? '',
      //       friendName: '${friendRequest.source?.firstName} '
      //           '${friendRequest.source?.lastName}',
      //       note: friendRequest.note ?? "No notes attached",
      //       onAccept: (String phoneNumber) async {
      //         if (model.requestValidationTextCntrl.text.isNotEmpty) {
      //           await model.acceptFriendRequest(friendRequest.fkSourceId!);
      //         }
      //       },
      //       onReject: () {
      //         GoRouter.of(context).pop();
      //         model.showRejectConfirmationDialogue(friendRequest.fkSourceId);
      //       },
      //       onCodeChange: (code) {
      //         model.acceptBody.code = "+${code.dialCode}";
      //       },
      //       onPhoneNumberChanged: (phone) {
      //         // /exclude non numeric characters
      //         String outputString =
      //             _excludeNonNumericCharacters(phone.number.toString());
      //         model.log.d(outputString);
      //         ///phone number is updated
      //         phone.number = outputString;
      //         ///assign to controller
      //         model.requestValidationTextCntrl.text = outputString;
      //         model.acceptBody.code = phone.countryCode;
      //         model.acceptBody.phone = phone.number;
      //         ///move cursor to the end
      //         model.requestValidationTextCntrl.selection =
      //             TextSelection.fromPosition(TextPosition(
      //                 offset: model.requestValidationTextCntrl.text.length));
      //       },
      //       numberDoesntMatch: model.numberDoesntMatch,
      //       phoneController: model.requestValidationTextCntrl,
      //     ),
      //   ),
      // );
      model.requestValidationTextCntrl.text = '';
      model.numberDoesntMatch = false;
      isnumberMismatch = false;
      model.notifyListeners();
    }

    showRejectDialog() {
      GoRouter.of(context).push("/error_dialog", extra: {
        "title": "Reject Friend Request",
        "subTitle":
            "Are you sure you want to Reject Friend Request? This action can not be undone.",
        "icon": "$kFriendsUrl/warning1.png",
        "okButtonText": "Yes",
        "cancelButtonText": "No",
        "onPressed": () {
          model.rejectFriendRequest(friendRequest.fkSourceId!);
        }
      });
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ApprovalButton(
          index: index,
          onTap: showAcceptDialog,
          title: kAcceptText,
        ),
        SizedBox(width: 8.w),
        ApprovalButton(
          index: index,
          onTap: showRejectDialog,
          title: kReject,
        ),
      ],
    );
  }

  Widget buildNoRequestsWidget() {
    return Center(
      child: LottieAnimationWidget(
        // description: "You Have No Friend Requests",
        description: "",
        file: kLottieRequest,
        height: 200.h,
        width: 200.w,
      ),
    );
  }
}

class ApprovalButton extends StatelessWidget {
  const ApprovalButton(
      {super.key, required this.index, this.onTap, required this.title});
  final int index;
  final dynamic onTap;
  final String title;
  @override
  Widget build(BuildContext context) {
    return CustomElevatedButton(
        backgroundColor:
            title == kAcceptText ? kCaribbeanCurrentColor : kCyanBlueColor,
        icon: title == kAcceptText ? kTikImage : kCrossImage,
        iconColor: title == kAcceptText ? kWhiteColor : kSquidInkColor,
        fontColor: title == kAcceptText ? kWhiteColor : kSquidInkColor,
        includeIcon: true,
        height: 24.h,
        title: title,
        width: 66.w,
        fontSize: 10.sp,
        iconHeight: 12.h,
        iconWidth: 12.h,
        onTap: onTap);
  }
}
