import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  const DeleteConfirmationDialog({super.key, required this.subString});
  final String subString;
  // final VoidCallback? onTapDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
        // height: 430.h,
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 0.h),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              20.0.heightSizeBox,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Delete Confirmation",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: const Color(0xff0D0F23),
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  IconButton(
                    onPressed: () => GoRouter.of(context).pop(false),
                    icon: Icon(Icons.close,
                        color: const Color(0xff42526E), size: 20.r),
                  ),
                ],
              ),
              32.0.heightSizeBox,
              Center(
                child: Image.asset(
                  "$kProfileUrl/delete.png",
                  height: 76.h,
                  width: 76.w,
                ),
              ),
              24.0.heightSizeBox,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 27.w),
                child: Text(
                  "Are you sure you want to delete your $subString?",
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: const Color(0xffA0A1B4)),
                ),
              ),
              12.0.heightSizeBox,
              40.0.heightSizeBox,
              CustomButton(
                text: "Delete",
                onPressed: () {
                  // if (onTapDelete != null) onTapDelete!();
                  // GoRouter.of(context).pop();
                  GoRouter.of(context).pop(true);
                },
                isGradientAdded: false,
                bgColor: const Color(0xffE94043),
              ),
              12.0.heightSizeBox,
              CustomButton(
                text: "No",
                onPressed: () {
                  GoRouter.of(context).pop(false);
                },
                textColor: const Color(0xff0D0F23),
                isGradientAdded: false,
                bgColor: const Color(0xffF4F5F7),
              ),
              10.0.heightSizeBox,
            ]));
  }
}
