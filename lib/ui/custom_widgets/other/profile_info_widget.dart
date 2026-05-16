import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/models/other_models/user_work_model.dart';
import 'package:noca/ui/custom_widgets/other/mutual_friends_widget.dart';

class UserInformationWidget extends StatelessWidget {
  const UserInformationWidget(
      {super.key,
      required this.work,
      required this.livesIn,
      required this.userProfileId,
      required this.dateOfBirth,
      this.listOfMutualFriends = const [],
      this.isMe = false});

  final int userProfileId;
  final UserWorkObject? work;
  final UserPlace? livesIn;
  final bool isMe;
  final String? dateOfBirth;
  final List<MutualFriendModel> listOfMutualFriends;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 36.h,
              width: 36.w,
              decoration: const ShapeDecoration(
                color: kCyanBlueColor,
                shape: CircleBorder(),
              ),
              child: Center(
                child: Image(
                  image: const AssetImage(kWorkImage),
                  width: 18.w,
                  height: 18.h,
                ),
              ),
            ),
            14.0.widthSizeBox,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Work",
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: kSlateGreyColor)),
                  // .animate(delay: 500.ms)
                  // .fade(begin: 0.2),
                  6.0.heightSizeBox,

                  if (work != null)
                    ((work?.job ?? "").isNotEmpty &&
                            (work?.company ?? "").isNotEmpty)

                        // if show job title and company name
                        ? RichText(
                            text: TextSpan(
                              // text: 'Marketing Expert ',
                              text: work?.job ?? "".trim(),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      overflow: TextOverflow.ellipsis,
                                      color: kNileBlueColor,
                                      fontWeight: FontWeight.w400),
                              children: <TextSpan>[
                                if ((work?.job ?? "").isNotEmpty &&
                                    (work?.company ?? "").isNotEmpty)
                                  TextSpan(
                                      text: ' at ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: kSlateGreyColor)),
                                TextSpan(
                                  // text: ' AntonX',
                                  text: ' ${work?.company ?? ""}'.trim(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          overflow: TextOverflow.ellipsis,
                                          color: kNileBlueColor,
                                          fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                          )
                        : (work?.job ?? "").isNotEmpty
                            // check is job is not empty show it else show company name
                            // because this case we must have one empty
                            ? Text(
                                // text: 'Marketing Expert ',
                                work?.job ?? "".trim(),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        overflow: TextOverflow.ellipsis,
                                        color: kNileBlueColor,
                                        fontWeight: FontWeight.w400),
                              )
                            : Text(
                                // text: 'Marketing Expert ',
                                work?.company ?? "".trim(),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        overflow: TextOverflow.ellipsis,
                                        color: kNileBlueColor,
                                        fontWeight: FontWeight.w400),
                              )
                  else
                    _notAdded(context),
                ],
              ),
            ),
          ],
        ),
        // buildProfileInfoItem(
        //     kWorkImage, "Work", work?.job ?? "not added", context),
        14.0.heightSizeBox,
        buildProfileInfoItem(
            kHomeImage, "Lives in", livesIn?.placeName ?? "not added", context),
        14.0.heightSizeBox,
        buildProfileInfoItem(
            kBirthdayImage,
            "Birthday",
            dateOfBirth.validateNull.isNotEmpty
                ? dateOfBirth.validateNull
                : "not added",
            context,
            isRichText: false),
        14.0.heightSizeBox,
        if (isDifferentUser()) mutualFriendWidget(listOfMutualFriends, context),
      ],
    );
  }

  Text _notAdded(BuildContext context) {
    return Text(
        // "29th October, 1995",
        "not added",
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
            overflow: TextOverflow.ellipsis,
            color: kNileBlueColor,
            fontWeight: FontWeight.w400));
  }

  Widget buildProfileInfoItem(
      String imageUrl, String title, String subtitle, BuildContext context,
      {isRichText = true}) {
    return Row(
      children: [
        Container(
          height: 36.h,
          width: 36.w,
          decoration: const ShapeDecoration(
            color: kCyanBlueColor,
            shape: CircleBorder(),
          ),
          child: Center(
            child: Image(
              image: AssetImage(imageUrl),
              width: 18.w,
              height: 18.h,
            ),
          ),
        ),
        14.0.widthSizeBox,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: kSlateGreyColor)),
              // .animate(delay: 500.ms)
              // .fade(begin: 0.2),
              6.0.heightSizeBox,

              // isRichText
              //     ? RichText(
              //         text: TextSpan(
              //           // text: 'Marketing Expert ',
              //           text: 'Marketing Expert ',
              //           style: Theme.of(context).textTheme.bodySmall?.copyWith(
              //               overflow: TextOverflow.ellipsis,
              //               color: kNileBlueColor,
              //               fontWeight: FontWeight.w400),
              //           children: <TextSpan>[
              //             TextSpan(
              //                 text: 'at',
              //                 style: Theme.of(context)
              //                     .textTheme
              //                     .bodySmall
              //                     ?.copyWith(color: kSlateGreyColor)),
              //             TextSpan(
              //               text: ' AntonX',
              //               style: Theme.of(context)
              //                   .textTheme
              //                   .bodySmall
              //                   ?.copyWith(
              //                       overflow: TextOverflow.ellipsis,
              //                       color: kNileBlueColor,
              //                       fontWeight: FontWeight.w400),
              //             ),
              //           ],
              //         ),
              //       )
              //     :
              Text(
                  // "29th October, 1995",
                  subtitle.validateNull,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      overflow: TextOverflow.ellipsis,
                      color: kNileBlueColor,
                      fontWeight: FontWeight.w400)),
              // .animate(delay: 500.ms)
              // .fade(begin: 0.2),
            ],
          ),
        ),
      ],
    );
  }

  Widget mutualFriendWidget(
      List<MutualFriendModel> listOfMutualFriends, BuildContext context) {
    return MutualFriendsWidget(
      listOfMutualFriends: listOfMutualFriends.validateNull,
      isMe: isMe,
      userProfileId: userProfileId,
    );
  }

  isDifferentUser() {
    return isMe == false ? true : false;
  }
}
