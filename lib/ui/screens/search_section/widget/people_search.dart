import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/models/responses/search_response.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/screens/search_section/search_view_model.dart';

class PeopleSearchWidget extends StatelessWidget {
  const PeopleSearchWidget({super.key, required this.viewModel});
  final SearchViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: buildSearchedUserList(viewModel),
    );
  }

  Widget buildSearchedUserList(SearchViewModel model) {
    return Container(
      color: kWhiteColor,
      margin: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
      child: ListView.separated(
        // key: model.scaffoldKey,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: model.users.length,
        itemBuilder: (BuildContext context, int index) {
          Users user = model.users.validateNull[index];
          return ListTile(
            dense: true,
            onTap: () {
              GoRouter.of(context).push(
                AppRoutes.friendsProfilePath,
                extra: {
                  "isRequestReceived": user.requestReceived.validateNull,
                  "isRequested": user.requestSent.validateNull,
                  "userId": user.id.validateNull
                },
              );
            },
            tileColor: kTransparentColor,
            title: Text(
                // "John Doe",
                '${user.firstName.validateNull} ${user.lastName.validateNull}',
                style: bodyTextStyle1.copyWith(color: kNileBlueColor)),
            subtitle: Text(
              "${user.listOfMutualFriends?.length} mutual friends",
              style: bodyTextStyle1.copyWith(
                  fontSize: 10.sp, color: kGreyTextColor),
            ),
            leading: SizedBox(
                height: 40.h,
                width: 40.w,
                child: NetworkImageWidget(
                  url: user.imageUrl.validateNull,
                  height: 40.h,
                  width: 40.w,
                )),
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return const Divider(height: 0, color: kCyanBlueColor);
        },
      ),
    );
  }

  // String getSubtitleText(SearchUser user) {
  //   if (user.bestFriend == 1) {
  //     return "best friend";
  //   } else if (user.friends == "true") {
  //     return "friend";
  //   } else if (user.requestReceived == "true") {
  //     return "received request";
  //   } else if (user.requestSent == "true") {
  //     return "request already sent";
  //   } else {
  //     return "${user.listOfMutualFriends.validateNull.length} mutual friends";
  //   }
  // }
}
