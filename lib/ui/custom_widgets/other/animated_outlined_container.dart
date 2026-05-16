import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';

class AnimatedOutlineContainer extends StatefulWidget {
  const AnimatedOutlineContainer({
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
    this.borderColor,
    this.textColor,
    this.isSelected = false,
    this.iconWidth,
    this.iconHeight,
    this.textFontSize,
  });

  final String? message;
  final String? imageUrl;
  final VoidCallback? onTap;
  final double? height;
  final double? width;
  final Color buttonBackgroundColor;
  final bool includeBorder;
  final bool? isNetworkImage;
  final bool? isSvgNetworkImage;
  final Color? borderColor;
  final Color? textColor;
  final bool? isSelected;
  final double? iconWidth;
  final double? iconHeight;
  final double? textFontSize;

  @override
  State<AnimatedOutlineContainer> createState() =>
      _AnimatedOutlineContainerState();
}

class _AnimatedOutlineContainerState extends State<AnimatedOutlineContainer> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          border: Border.all(
              color: widget.isSelected ?? false
                  ? kCaribbeanCurrentColor
                  : widget.borderColor ?? kCaribbeanCurrentColor),
          color: _isPressed
              ? widget.buttonBackgroundColor.withValues(alpha: .8)
              : (widget.isSelected ?? false)
                  ? kCaribbeanCurrentColor
                  : widget.buttonBackgroundColor,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: _isPressed
              ? const [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 3))
                ]
              : [],
        ),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Image.asset(
                widget.imageUrl ?? "",
                color: widget.isSelected ?? false
                    ? kWhiteColor
                    : widget.textColor ?? kButton2Color,
                width: widget.iconWidth ?? 12.w,
                height: widget.iconHeight ?? 12.h,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
              SizedBox(width: 10.w),
              Flexible(
                child: Text(
                  widget.message ?? "",
                  softWrap: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        height: 1.2,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: widget.isSelected ?? false
                            ? kWhiteColor
                            : widget.textColor ?? kButton2Color,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
