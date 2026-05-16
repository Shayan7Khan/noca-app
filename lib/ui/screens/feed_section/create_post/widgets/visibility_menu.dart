import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/ui/custom_widgets/buttons/outline_button.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:noca/ui/screens/feed_section/create_post/create_post_vm.dart';

class PostVisibilityMenu extends StatelessWidget {
  final CreatePostViewModel model;
  const PostVisibilityMenu({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      splashRadius: 0,
      color: kWhiteColor,
      position: PopupMenuPosition.under,
      onSelected: (val) {
        int index = int.parse(val.toString());
        model.toggleVisibleOptions(index - 1);
        model.setPostVisibilityIndex(index);
      },
      constraints: BoxConstraints(maxWidth: 150.w),
      padding: EdgeInsets.all(0.h),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
        Radius.circular(10.r),
      )),
      itemBuilder: (context) => <PopupMenuEntry>[
        PopupMenuItem(
          padding: EdgeInsets.zero,
          height: 30.h,
          child: Stack(
            alignment: AlignmentDirectional.center,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -16.h,
                right: 40,
                child: CustomPaint(
                    size: Size(15.0, 10.h),
                    painter: TrianglePainter(
                      strokeColor: kGreyTextColor,
                      strokeWidth: 10,
                      paintingStyle: PaintingStyle.fill,
                    )),
              ),
              Positioned(
                top: -8,
                child: Container(
                  height: 18.h,
                  width: 150.w,
                  decoration: BoxDecoration(
                      color: kGreyTextColor,
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10.r),
                          topRight: Radius.circular(10.r))),
                ),
              ),
              Container(
                height: 30.h,
                width: 168.w,
                padding: EdgeInsets.symmetric(horizontal: 13.w),
                margin: EdgeInsets.zero,
                decoration: BoxDecoration(
                  color: kGreyTextColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5.r),
                    topRight: Radius.circular(5.r),
                  ),
                ),
                child: Text(
                  'Only visible to ',
                  style: bodyTextStyle1.copyWith(fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),
        for (var i = 0;
            i < model.visibilityOptions!.options.validateNull.length;
            i++) ...[
          popUpMenuPostVisibility(i, model),
          const PopupMenuDivider(height: 0),
        ]
      ],
      initialValue: 0,
      iconSize: 90.h,
      offset: const Offset(0, 15),
      child: CustomOutlineButton(
        isSvgNetworkImage: true,
        buttonBackgroundColor: kBotticelliColor,
        imageUrl: model
            .visibilityOptions?.options![model.selectedVisibleIndex - 1].icon,
        includeBorder: false,
        isNetworkImage: true,
        message: model
            .visibilityOptions?.options![model.selectedVisibleIndex - 1].name,
        height: 40.h,
      ),
    );
  }

  PopupMenuItem<dynamic> popUpMenuPostVisibility(
      int i, CreatePostViewModel model) {
    return PopupMenuItem(
      value: i + 1,
      enabled: true,
      height: 30.h,
      padding: EdgeInsets.zero,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        height: 30.h,
        width: 180.w,
        color: model.visibilityOptions!.options.validateNull[i].isSelect
            ? kBotticelliColor
            : kWhiteColor,
        child: Row(
          children: [
            ///
            CachedNetworkSVGImage(
              model.visibilityOptions?.options.validateNull[i].icon ?? "",
              placeholderBuilder: (BuildContext context) => const SizedBox(),
              width: 12.w,
              height: 12.h,
              // ignore: deprecated_member_use
              color: kAudienceMenuTextColor,
            ),

            SizedBox(width: 10.w),
            Text(
              model.visibilityOptions?.options.validateNull[i].name ?? "",
              style: audienceMenuTextStyle,
            ),
            Expanded(child: Container()),
            model.visibilityOptions!.options.validateNull[i].isSelect
                ? Icon(
                    Icons.check,
                    color: kCaribbeanCurrentColor,
                    size: 14.h,
                  )
                : Container(),
          ],
        ),
      ),
    );
  }
}
