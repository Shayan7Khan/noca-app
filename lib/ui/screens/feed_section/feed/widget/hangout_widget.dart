import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';

class HangoutWidget extends StatelessWidget {
  const HangoutWidget({super.key, required this.viewModel});
  final FeedViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () async {
          await GoRouter.of(context).push(AppRoutes.createPostPath);
          viewModel.postLoadingIndex = 0;
          viewModel.getPosts();
        },
        child: Container(
          height: 146.h,
          margin: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 14.h),
          decoration: BoxDecoration(
              color: kWhiteColor, borderRadius: BorderRadius.circular(5.r)),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 24.h, 15.w, 16.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    NetworkImageWidget(
                      url: viewModel.user?.imageUrl.validateNull ?? "",
                      height: 32.h,
                      width: 32.w,
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(
                        kFindSomeOneForHangout,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        // textAlign: TextAlign.justify,
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(color: kGreyTextColor),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 1.h,
                width: 305.w,
                decoration: const BoxDecoration(color: kCyanBlueColor),
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: 23.w, right: 13.h, top: 10.w, bottom: 10.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image(
                            image: const AssetImage(kUserImage),
                            width: 14.w,
                            height: 15.h),
                        SizedBox(width: 10.w),
                        Text(viewModel.visibleTo,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: kGreyTextColor))
                      ],
                    ),
                    Container(
                      height: 40.h,
                      width: 127.w,
                      decoration: BoxDecoration(
                        color: kBotticelliColor,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image(
                            image: const AssetImage(kPlusImage),
                            width: 16.w,
                            height: 18.h,
                          ),
                          SizedBox(width: 6.2.w),
                          Text(kCreateInviteTet,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary, //  kMidnightGreenColor
                                  )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
