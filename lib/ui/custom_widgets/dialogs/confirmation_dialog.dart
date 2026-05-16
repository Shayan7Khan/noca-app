import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';

class ConfirmationDialog<T> extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.onPressed,
    this.okButtonText = 'Ok',
    this.cancelButtonText = "Cancel",
    this.isIncludeCancelButton = true,
    this.normalPadding = false,
  });
  final String title, icon;
  final T subTitle;
  final void Function() onPressed;
  final String okButtonText;
  final String cancelButtonText;
  final bool isIncludeCancelButton;
  final bool normalPadding;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(
        // width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.all(17.w),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(icon,
                  height: 159.h, width: 198.w, alignment: Alignment.center),
            ],
          ),
          12.0.heightSizeBox,
          FittedBox(
            fit: BoxFit.contain,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xff0D0F23),
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          10.0.heightSizeBox,

          buildSubTitleWidget(subTitle, context),
          //

          30.0.heightSizeBox,
          getActionButtons(context),
        ]),
      ),
      Positioned(
        top: 12.h,
        right: 12.w,
        child: Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () {
                GoRouter.of(context).pop();
              },
              icon: Image.asset(
                kCrossImage,
                height: 20.h,
                width: 20.w,
              ),
            )),
      )
    ]);
  }

  /// A function to build the subtitle widget of the confirmation dialog.
  ///
  /// It takes a generic type [T] as an argument, which can be either a [String]
  /// or a [Widget].
  ///
  /// If [subTitle] is a [String], it returns a [Text] widget with the provided
  /// string and a font size of 16.
  ///
  /// If [subTitle] is a [Widget], it returns the provided widget.
  ///
  /// If [subTitle] is neither a [String] nor a [Widget], it returns an empty
  /// [SizedBox].
  Widget buildSubTitleWidget(T? subTitle, BuildContext context) {
    if (subTitle is Widget) {
      return subTitle;
    } else if (subTitle is String) {
      return Text(
        subTitle,
        textAlign: TextAlign.center,
        style:
            Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
      );
    } else {
      return const SizedBox(); // Return an empty widget if subTitle is neither String nor Widget
    }
  }

  Widget getActionButtons(context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        if (isIncludeCancelButton)
          CustomElevatedButton(
            backgroundColor: const Color(0xffE5E7EB),
            icon: kCrossImage,
            iconColor: const Color(0xff42526E),
            fontColor: const Color(0xff7A869A),
            height: 40.h,
            title: cancelButtonText,
            width: 120.w,
            includeIcon: false,
            fontSize: 14.sp,
            iconHeight: 14.h,
            iconWidth: 14.w,
            onTap: () {
              GoRouter.of(context).pop();
              // setState(() {
              //   state = ViewState.busy;
              // });
              // widget.viewModel.rejectFriendRequest(
              //     widget.friendRequest.fkSourceId.validateNull);
              // setState(() {
              //   state = ViewState.idle;
              // });
            },
          ),
        CustomElevatedButton(
            backgroundColor: kPrimaryColor,
            icon: kTikImage,
            iconColor: kWhiteColor,
            fontColor: kWhiteColor,
            height: !isIncludeCancelButton ? 44.h : 40.w,
            title: okButtonText,
            width: !isIncludeCancelButton
                ? MediaQuery.of(context).size.width * .76
                : 120.w,
            fontSize: 14.sp,
            iconHeight: 14.h,
            iconWidth: 14.w,
            includeIcon: false,
            onTap: () {
              GoRouter.of(context).pop();
              onPressed();
            }),
      ],
    );
  }
}
