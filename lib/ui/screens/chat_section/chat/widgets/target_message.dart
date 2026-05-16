import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/filled_tonal_button.dart';
import 'package:noca/ui/custom_widgets/other/image_container.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';

import '../../../../../core/others/logger_customizations/custom_logger.dart';

class TargetMessage extends StatelessWidget {
  const TargetMessage(
      {super.key,
      required this.message,
      required this.imageUrl,
      this.post,
      this.backgroundColor = kCyanBlueColor});
  final PostModel? post;
  final String message, imageUrl;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        NetworkImageWidget(url: imageUrl, width: 27.w, height: 27.h),
        SizedBox(width: 10.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (post != null) ...[
              post?.fkPostTypeId != 4
                  ? _buildPostPreviewContainer(context)
                  : _buildEventPreviewContainer(context),
            ],
            if (message.isNotEmpty)
              BubbleNormal(
                text: message,
                isSender: false,
                color: backgroundColor,
                tail: false,
                textStyle: chatTextStyle,
                padding: EdgeInsets.only(top: 10.h),
              ),
          ],
        )
      ],
    );
  }

  Widget _buildEventPreviewContainer(
    BuildContext context,
  ) {
    return GestureDetector(
      onTap: () {
        GoRouter.of(context).push(
            "${AppRoutes.feedPath}${AppRoutes.eventPreviewPath}",
            extra: {"id": post?.id ?? 0});
      },
      child: Container(
        width: 240.w,
        margin: EdgeInsets.only(left: 0.w),
        decoration: BoxDecoration(boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 2.18),
            blurRadius: 21.82,
          ),
        ], borderRadius: BorderRadius.circular(15.r), color: kWhiteColor),
        child: Column(
          children: [
            Container(
              height: 31.h,
              decoration: BoxDecoration(
                  color: const Color(0xff114953),
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(13.09.r),
                      topRight: Radius.circular(13.09.r))),
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  Image.asset(
                    kReplyImage,
                    width: 12.w,
                    height: 12.h,
                    color: kWhiteColor,
                  ),
                  6.0.widthSizeBox,
                  Text(
                    "Event Preview",
                    style: eventPreviewHeadingStyle,
                  )
                ],
              ),
            ),
            Column(
              children: [
                if (post?.image != null)
                  Stack(
                    children: [
                      ImageContainer(
                        url: post?.image,
                        height: 102.h,
                        width: double.infinity,
                        borderRadius: const BorderRadius.all(Radius.zero),
                      ),
                      Positioned(
                        top: 8.h,
                        left: 10.w,
                        child: ContactButton(
                          height: 16.5.h,
                          imageUrl: kcalenderOutlineImage,
                          title: 'Event',
                          titleFont: 7.sp,
                          iconHeight: 10.43.h,
                          iconWidth: 10.43.w,
                          radius: 4.7.r,
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                12.0.widthSizeBox,
                Padding(
                  padding: const EdgeInsets.all(8.73),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (post?.eventTitle ?? '').toUpperCase(),
                        overflow: TextOverflow.ellipsis,
                        style: eventPreviewTitleStyle,
                        maxLines: 2,
                      ),
                      3.0.heightSizeBox,
                      Row(
                        children: [
                          Image.asset(
                            kcalenderOutlineImage,
                            width: 17.45.w,
                            height: 17.45.h,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Text(post?.expireAt ?? "",
                                style: eventPreviewSubtitleStyle),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostPreviewContainer(BuildContext context) {
    return GestureDetector(
      onTap: () {
        CustomLogger(className: "@_buildPostPreviewContainer").w(post?.id);
        GoRouter.of(context).push(
            "${AppRoutes.feedPath}${AppRoutes.postPreviewPath}",
            extra: {"id": post?.id ?? 0});
      },
      child: Container(
        width: 220.w,
        margin: EdgeInsets.only(left: 0.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          color: kCyanBlueColor,
        ),
        child: Column(
          children: [
            Container(
              height: 31.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  Image.asset(kReplyImage, width: 12.w, height: 12.h),
                  SizedBox(width: 6.w),
                  Text(
                    "Post Preview",
                    style: postPreviewHeadingStyle,
                  )
                ],
              ),
            ),
            Container(height: 1.h, width: 167.w, color: kWhiteColor),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
              // height: 110.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      NetworkImageWidget(
                        url: post?.user.imageUrl ?? "",
                        width: 26.w,
                        height: 26.h,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${post?.user.firstName.validateNull} ${post?.user.lastName.validateNull}",
                              style: postPreviewTitleStyle,
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              "${post!.timeAgo} ·  ${post!.postLocation?.name.validateNull}",
                              style: postPreviewSubtitleStyle.copyWith(
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    post?.description ?? '',
                    textAlign: TextAlign.start,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: bodyTextStyle.copyWith(
                        color: kNileBlueColor, fontSize: 10.sp, height: 1.5),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
