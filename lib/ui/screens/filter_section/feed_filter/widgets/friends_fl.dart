import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/widgets/filter_check_box.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/feed_filter_view_model.dart';

class FilterByFriends extends StatelessWidget {
  const FilterByFriends({super.key, required this.viewModel});
  final FeedFilterViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FriendsTileWidget(
            title: 'Friends',
            icon: kFriendsImage,
            value: viewModel.showFriends),
        FriendsTileWidget(
          title: 'Friends of Friends',
          icon: kFriendOfFriendImage,
          value: viewModel.showFriendsOfFriends,
        ),
        FriendsTileWidget(
          title: 'Best Friends',
          value: viewModel.showBestFriends,
          icon: kBestFriendsImage,
        ),
        FriendsTileWidget(
          title: 'All of these',
          value: viewModel.showAllFriends,
          icon: kAllFriendsImage,
        ),
      ],
    );
  }
}

class FriendsTileWidget extends StatelessWidget {
  const FriendsTileWidget({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
  });
  final String title;
  final String icon;
  final bool value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != "noIcon")
              Image.asset(icon,
                  width: 13.w, height: 14.h, color: kNileBlueColor),
            SizedBox(width: 15.w),
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: kNileBlueColor, letterSpacing: -0.2)),
          ],
        ),
        const FeedFilterCheckBox(),
      ],
    );
  }
}
