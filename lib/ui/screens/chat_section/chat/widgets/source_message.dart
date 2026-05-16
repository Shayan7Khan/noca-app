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

class SourceMessage extends StatelessWidget {
  const SourceMessage(
      {Key? key, required this.message, required this.color, this.post})
      : super(key: key);
  final String message;

  final Color color;
  final PostModel? post;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (post != null) ...[
          post?.fkPostTypeId != 4
              ? _buildPostPreviewContainer(context)
              : Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: _buildEventPreviewContainer(context),
                ),
        ],
        if (message.isNotEmpty)
          Stack(
            clipBehavior: Clip.none,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: BubbleNormal(
                  tail: false,
                  text: message,
                  color: kBotticelliColor,
                  textStyle: chatTextStyle,
                ),
              ),
              Positioned(
                right: -5.w,
                bottom: 5.h,
                child: Image(
                    image: const AssetImage(kSeenImage),
                    width: 16.w,
                    height: 16.h,
                    color: color),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildPostPreviewContainer(BuildContext context) {
    return GestureDetector(
      onTap: () {
        GoRouter.of(context).push(
            "${AppRoutes.feedPath}${AppRoutes.postPreviewPath}",
            extra: {"id": post?.id ?? 0});
        // Get.to(PostPreview(id: post!.id.validateNull));
      },
      child: Container(
        width: 220.w,
        margin: EdgeInsets.only(right: 11.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          color: kBotticelliColor,
        ),
        child: Column(
          children: [
            Container(
              height: 31.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  Image.asset(kReplyImage, width: 12.w, height: 12.h),
                  6.0.widthSizeBox,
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
                      12.0.widthSizeBox,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${post?.user.firstName.validateNull} ${post?.user.lastName.validateNull}",
                              style: postPreviewTitleStyle,
                            ),
                            3.0.heightSizeBox,
                            Text(
                                "${post?.timeAgo} ·  ${post?.postLocation?.name}",
                                style: postPreviewSubtitleStyle.copyWith(
                                  overflow: TextOverflow.ellipsis,
                                ))
                          ],
                        ),
                      ),
                    ],
                  ),
                  10.0.heightSizeBox,
                  Text(
                    post?.description ?? '',
                    maxLines: 4,
                    // overflow: TextOverflow.ellipsis,
                    style: bodyTextStyle.copyWith(
                        color: kNileBlueColor,
                        overflow: TextOverflow.ellipsis,
                        fontSize: 10.sp,
                        height: 1.5),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventPreviewContainer(BuildContext context) {
    return EventChatWidget(
        post: post,
        message: message,
        color: color,
        borderRadius: message.isNotEmpty
            ? BorderRadius.only(
                topLeft: Radius.circular(15.r),
                topRight: Radius.circular(15.r),
              )
            : null);
  }
}

class EventChatWidget extends StatelessWidget {
  const EventChatWidget({
    super.key,
    required this.post,
    required this.message,
    required this.color,
    this.borderRadius,
  });

  final PostModel? post;
  final String message;
  final Color color;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        GoRouter.of(context).push(
            "${AppRoutes.feedPath}${AppRoutes.eventPreviewPath}",
            extra: {"id": post?.id ?? 0});
      },
      child: Stack(children: [
        Container(
          width: 240.w,
          margin: EdgeInsets.only(right: 15.w),
          decoration: BoxDecoration(
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                offset: Offset(0, 2.18),
                blurRadius: 21.82,
              ),
            ],
            borderRadius: borderRadius ?? BorderRadius.circular(15.r),
            color: kWhiteColor,
          ),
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
                            url: post?.image ?? "",
                            height: 102.h,
                            width: double.infinity,
                            borderRadius: const BorderRadius.all(Radius.zero)),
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
                          style: eventPreviewTitleStyle,
                          overflow: TextOverflow.ellipsis,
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
        if (message.isEmpty)
          Positioned(
            right: -2.7.w,
            bottom: 5.h,
            child: Image(
                image: const AssetImage(kSeenImage),
                width: 16.w,
                height: 16.h,
                color: color),
          ),
      ]),
    );
  }
}
