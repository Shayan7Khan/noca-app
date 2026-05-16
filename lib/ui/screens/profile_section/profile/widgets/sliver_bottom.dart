import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SliverBottomWidget extends StatelessWidget
    implements PreferredSizeWidget {
  const SliverBottomWidget(
      {super.key, required this.isDataLoaded, required this.child});
  final bool isDataLoaded;
  final Widget child;
  @override
  Size get preferredSize => Size.fromHeight(60.h);

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: preferredSize,
      child: isDataLoaded
          ? Container(
              color: kWhiteColor,
              margin: EdgeInsets.fromLTRB(14.w, 0, 14.w, 0.h),
              child: child,
            )
          : Container(),
    );
  }
}
