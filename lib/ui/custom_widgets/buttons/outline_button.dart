import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomOutlineButton extends StatelessWidget {
  const CustomOutlineButton({
    super.key,
    required this.imageUrl,
    this.message,
    this.onTap,
    required this.height,
    this.width,
    required this.buttonBackgroundColor,
    required this.includeBorder,
    this.isNetworkImage = false,
    this.isSvgNetworkImage = false,
  });
  final String? message;
  final String? imageUrl;
  final VoidCallback? onTap;
  final double height;
  final double? width;

  final Color buttonBackgroundColor;
  final bool includeBorder;
  final bool? isNetworkImage;
  final bool? isSvgNetworkImage;
  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.zero,
        foregroundColor: kWhiteColor,
        shadowColor: Colors.transparent,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
      child: Container(
        height: height == 0 ? null : height,
        width: width,
        decoration: BoxDecoration(
          border:
              includeBorder ? Border.all(color: kCaribbeanCurrentColor) : null,
          color: buttonBackgroundColor,
          borderRadius: BorderRadius.circular(20.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (imageUrl?.isNotEmpty ?? false) ...[
                (isSvgNetworkImage ?? false)
                    ? SvgPicture.network(
                        imageUrl ?? "",
                        placeholderBuilder: (BuildContext context) =>
                            const SizedBox(),
                        width: 12.w,
                        height: 12.h,
                        // ignore: deprecated_member_use
                        color: kButton2Color,
                      )
                    : (isNetworkImage ?? false)
                        ? Image.network(
                            imageUrl ?? "",
                            width: 12.w,
                            height: 12.h,
                            color: kButton2Color,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(),
                          )
                        : Image.asset(
                            imageUrl ?? "",
                            color: kButton2Color,
                            width: 12.w,
                            height: 12.h,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(),
                          ),
                SizedBox(width: 10.w),
              ],
              Flexible(
                child: Text(message ?? "",
                    softWrap: false,
                    maxLines: 1,
                    // overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          height: 1.2,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: kButton2Color,
                        )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
