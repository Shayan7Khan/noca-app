import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';

class InterestedFriendsWidget extends StatelessWidget {
  const InterestedFriendsWidget({
    Key? key,
    this.isMe = false,
    required this.interestedFriends,
  }) : super(key: key);

  final bool isMe;
  final List<TargetUser> interestedFriends;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            interestedFriends.isNotEmpty
                ? _buildFriendImage(interestedFriends[0].imageUrl.validateNull)
                : DefaultImageContainer(height: 18.h, width: 18.w),
            if (interestedFriends.length >= 2)
              Positioned(
                right: -10.w,
                child: _buildFriendImage(
                    interestedFriends[1].imageUrl.validateNull),
              ),
            if (interestedFriends.length >= 3)
              Positioned(
                right: -20.w,
                child: _buildFriendImage(
                    interestedFriends[2].imageUrl.validateNull),
              ),
          ],
        ),
        SizedBox(
          width: interestedFriends.length >= 3
              ? 20.w
              : interestedFriends.length >= 2
                  ? 12.w
                  : 3.w,
        ),
        Text(interestedFriends.length <= 3
            ? "Interested"
            : isSingleInterest
                ? "& ${interestedFriends.length - 3} other Interested"
                : ' & ${interestedFriends.length - 3} others Interested')
      ],
    );
  }

  bool get isSingleInterest => interestedFriends.length - 3 == 1;

  Widget _buildFriendImage(String url) {
    return Container(
      decoration: const BoxDecoration(
        color: kWhiteColor,
        shape: BoxShape.circle,
      ),
      padding: EdgeInsets.all(2.w),
      margin: EdgeInsets.only(right: 2.w, left: 2.w),
      child: NetworkImageWidget(width: 18.w, height: 18.h, url: url),
    );
  }
}
