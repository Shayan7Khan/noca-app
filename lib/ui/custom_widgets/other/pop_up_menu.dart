// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/models/other_models/friends_model.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:noca/core/extensions/list.extension.core.dart';

class CustomPopUpMenu extends StatelessWidget {
  CustomPopUpMenu({
    super.key,
    required this.title,
    required this.topics,
    required this.action,
    required this.icons,
    required this.menuIcon,
  });
  final String title;
  final List<String> topics;

  final void Function(dynamic) action;
  final List<String> icons;
  final Image menuIcon;

  late BuildContext context;
  @override
  Widget build(BuildContext context) {
    this.context = context;
    return popupMenu();
  }

  Widget popupMenu({index, List<FriendsModel>? friends}) {
    return PopupMenuButton(
      splashRadius: 40,
      initialValue: 0,
      color: kWhiteColor,
      position: PopupMenuPosition.under,
      onSelected: action,
      onCanceled: () {
        if (GoRouter.of(context).canPop()) {
          // GoRouter.of(context).pop();
        }
      },
      constraints: BoxConstraints(maxWidth: 160.w),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10.r))),
      itemBuilder: (context) => <PopupMenuEntry<dynamic>>[
        buildMenuUpperPart(),

        ///items
        for (int i = 0; i < topics.length; i++) ...[
          menuTopicWidget(title: topics[i], imageUrl: icons[i], value: i + 1),
          if (i < topics.length - 1) const PopupMenuDivider(height: 0),
        ],
      ],
      offset: const Offset(5, 0),
      icon: menuIcon,
    );
  }

  PopupMenuItem<dynamic> buildMenuUpperPart() {
    return PopupMenuItem(
      padding: const EdgeInsets.all(0),
      height: 30.h,
      child: Stack(
        alignment: AlignmentDirectional.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -16.h,
            right: 20,
            child: CustomPaint(
              size: Size(15.0, 10.h),
              painter: TrianglePainter(
                strokeColor: kGreyTextColor,
                strokeWidth: 10,
                paintingStyle: PaintingStyle.fill,
              ),
            ),
          ),
          Positioned(
            top: -8,
            child: Container(
              height: 18.h,
              width: 160.w,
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
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: kGreyTextColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(5.r),
                topRight: Radius.circular(5.r),
              ),
            ),
            child: Text(
              title,
              style: bodyTextStyle1.copyWith(fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<dynamic> menuTopicWidget(
      {required String imageUrl, required String title, required int value}) {
    return PopupMenuItem(
      value: value,
      enabled: true,
      height: 30.h,
      padding: EdgeInsets.only(left: 14.w, right: 10.r),
      child: Row(
        children: [
          Container(
            height: 12.h,
            width: 12.w,
            alignment: Alignment.center,
            child: Image.asset(
              imageUrl,
              fit: BoxFit.contain,
              color: const Color(0xff374151),
              errorBuilder: (context, error, stackTrace) => const SizedBox(),
            ),
          ),
          SizedBox(width: 10.w),
          Flexible(
            child: Text(title,
                textAlign: TextAlign.center,
                style: audienceMenuTextStyle.copyWith(
                  color: kNileBlueColor,
                )),
          ),
        ],
      ),
    );
  }
}
