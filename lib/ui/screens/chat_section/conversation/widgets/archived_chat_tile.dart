import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view_model.dart';

class ArchivedChatTileWidget extends StatelessWidget {
  final ConversationViewModel model;

  const ArchivedChatTileWidget({Key? key, required this.model})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 43.h,
      // width: 319.w,
      margin: EdgeInsets.only(left: 14.w, right: 14.w),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.r),
          topRight: Radius.circular(8.r),
        ),
      ),
      child: ListTile(
        onTap: () async {
          final result = await GoRouter.of(context).push(
            "${AppRoutes.conversationPath}${AppRoutes.archiveChatPath}",
            extra: {"viewModel": model},
          );
          if (result == true) {
            model.getConversations(isRefresh: false);
          }
        },
        leading: Padding(
          padding: EdgeInsets.only(left: 5.w, bottom: 7.h),
          child: Image.asset(
            "$kStaticIconsUrl/archieve_icon.png",
            height: 24.h,
            width: 24.w,
            color: kBlackColor,
          ),
        ),
        title: Padding(
          padding: EdgeInsets.only(bottom: 7.h),
          child: Text(
            "Archived",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: kNileBlueColor,
                ),
          ),
        ),
        trailing: Padding(
          padding: EdgeInsets.only(bottom: 7.h),
          child: CircleAvatar(
            radius: 10.r,
            backgroundColor: kPrimaryColor,
            child: Text(
              "${model.archivedCount}",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: kWhiteColor,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
