import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';

class NoInternetWidget extends StatelessWidget {
  const NoInternetWidget({
    super.key,
    this.title = "No Internet Connection",
    this.description = "Please check your connection and try again",
    this.onRetry,
    this.showRetryButton = true,
    this.height,
  });

  /// The main title to display
  final String title;

  /// The description/subtitle to display
  final String description;

  /// If null and showRetryButton is true, button will still show but do nothing
  final VoidCallback? onRetry;

  /// Whether to show the retry button
  final bool showRetryButton;

  /// Optional custom height for the container
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ?? 460.h,
      padding: EdgeInsets.all(30.h),
      color: kWhiteColor,
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              kNoInternetImage,
              height: 120.h,
              width: 120.w,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.wifi_off_rounded,
                  size: 100.sp,
                  color: kGreyColor,
                );
              },
            ),
            SizedBox(height: 24.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: kNileBlueColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 18.sp,
                  ),
            ),
            SizedBox(height: 12.h),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kGreyColor,
                    fontWeight: FontWeight.w400,
                    fontSize: 14.sp,
                    height: 1.4,
                  ),
            ),
            if (showRetryButton) ...[
              SizedBox(height: 24.h),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text("Try Again"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 12.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NoInternetBanner extends StatelessWidget {
  const NoInternetBanner({
    super.key,
    this.message = "No internet connection",
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: kCoralColor.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            color: kWhiteColor,
            size: 18.sp,
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              message,
              style: TextStyle(
                color: kWhiteColor,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onRetry != null) ...[
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: onRetry,
              child: Icon(
                Icons.refresh_rounded,
                color: kWhiteColor,
                size: 18.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
