import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';

class ConversationFilterChips extends StatelessWidget {
  ConversationFilterChips(
      {super.key,
      required this.conversationViewModel,
      this.chipsContainerColor = kWhiteColor,
      this.height,
      this.isArchivedFilters = false});
  // ignore: prefer_typing_uninitialized_variables
  final conversationViewModel;
  final Color chipsContainerColor;
  final double? height;
  final bool isArchivedFilters;
  final List<Map<String, dynamic>> filterItems = [
    {'title': 'All', 'icon': ConversationType.all},
    {'title': 'Best Friends', 'icon': ConversationType.bestfriend},
    {'title': 'Friends', 'icon': ConversationType.friends},
    {'title': 'Friends of Friends', 'icon': ConversationType.friendOfFriends},
    {'title': 'Group', 'icon': ConversationType.group},
    {'title': 'Unread', 'icon': ConversationType.unread},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ?? 65.h,
      color: chipsContainerColor,
      child: ListView.separated(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemBuilder: (context, index) => chip(
            context, filterItems[index]['title'], filterItems[index]['icon']),
        separatorBuilder: (context, index) => SizedBox(width: 10.w),
        itemCount: filterItems.length,
      ),
    );
  }

  FilterChip chip(BuildContext context, String text, ConversationType filter) {
    return FilterChip(
      side: BorderSide(color: kTransparentColor),
      selectedColor: isCurrentlySelected(filter) ? kPrimaryColor : null,
      showCheckmark: false,
      backgroundColor: kAntiFlashWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      label: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 12.sp,
            color: isCurrentlySelected(filter) ? kWhiteColor : null),
      ),
      selected: isCurrentlySelected(filter),
      onSelected: (bool selected) {
        isArchivedFilters
            ? conversationViewModel.updateArchivedFilter(filter)
            : conversationViewModel.updateConversationFilter(filter);
      },
    );
  }

  bool isCurrentlySelected(ConversationType filter) {
    return isArchivedFilters
        ? conversationViewModel.archivedSelectedFilter == filter
        : conversationViewModel.selectedFilter == filter;
  }
}

enum ConversationType {
  all,
  friends,
  bestfriend,
  friendOfFriends,
  group,
  unread
}
