import 'package:flutter/material.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WidgetMarker extends StatelessWidget {
  const WidgetMarker(
      {super.key,
      this.isMe,
      this.isLive,
      this.timeAgo,
      required this.relation,
      required this.imageUrl,
      this.isSelected = false});
  final bool? isMe;
  final bool isSelected;
  final String imageUrl;
  final bool? isLive;
  final String? timeAgo;
  final FriendsRelation relation;

  @override
  Widget build(BuildContext context) {
    return isMe ?? false
        ? MyMarker(
            isMe: isMe,
            relation: relation,
            imageUrl: imageUrl,
          )
        : CustomUserIconMarker(
            isMe: isMe ?? false,
            imageUrl: imageUrl,
            timeAgo: timeAgo ?? "0",
            relation: relation,
            isLive: isLive ?? false,
            isSelected: isSelected,
          );
  }
}

class CustomUserIconMarker extends StatelessWidget {
  CustomUserIconMarker({
    super.key,
    required this.isMe,
    required this.timeAgo,
    this.relation = FriendsRelation.friend,
    required this.isLive,
    required this.imageUrl,
    required this.isSelected,
  });

  final bool isMe;
  final String imageUrl;
  final bool isLive;
  final String timeAgo;
  final FriendsRelation relation;
  final bool isSelected;
  final log = CustomLogger(className: "MarkerIcon");

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    bool isDevicePixelLarger = mediaQuery.devicePixelRatio > 2;
    return Center(
      child: Container(
        color: kTransparentColor,
        // color: Colors.red,
        height: isSelected
            ? 72.h
            : 74.h, // Selected a bit smaller, normal a bit larger
        width: isSelected ? 72.w : 74.w,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(100.r),
                child: NetworkImageWidget(
                  url: imageUrl,
                  height: isSelected
                      ? isDevicePixelLarger
                          ? 26.w
                          : 21.w
                      : isDevicePixelLarger
                          ? 24.w
                          : 18.w,
                  width: isSelected
                      ? isDevicePixelLarger
                          ? 26.h
                          : 21.h
                      : isDevicePixelLarger
                          ? 24.h
                          : 18.h,
                  // borderRadius: isSelected ? 20.r : 10.r,
                ),
              ),
              if (!isMe)
                Positioned(
                  top: -3.h,
                  left: -2.w,
                  child: Image(
                    image: AssetImage(
                      relation == FriendsRelation.bestFriend
                          ? kStarImage
                          : relation == FriendsRelation.friend
                              ? kFriendImage
                              : kFofImage,
                    ),
                    width: isSelected ? 16 : 12,
                    //  isDevicePixelLarger ? 10.w : 8.w,
                    height: isSelected ? 16 : 12,
                  ),
                ),
              if (!isMe)
                Positioned(
                  bottom: isSelected ? -7.h : -5.h,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: isSelected
                            ? isDevicePixelLarger
                                ? 3.h
                                : 2.h
                            : isDevicePixelLarger
                                ? 3.h
                                : 2.h,
                        horizontal: isSelected ? 4.w : 3.5.w,
                      ),
                      decoration: BoxDecoration(
                          color: isLive ? kCoralColor : kGainsColor,
                          borderRadius: BorderRadius.circular(8.r)),
                      child: Center(
                        child: Text(
                          isLive ? 'Live' : " $timeAgo",
                          style: bodyTextStyle1.copyWith(
                            color: isLive ? kWhiteColor : kGunSmokeColor,
                            letterSpacing: -0.4,
                            fontSize: isSelected
                                ? isDevicePixelLarger
                                    ? 5.5.sp
                                    : 4.sp
                                : isDevicePixelLarger
                                    ? 5.5.sp
                                    : 4.5.sp,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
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

class MyMarker extends StatelessWidget {
  const MyMarker({
    super.key,
    required this.isMe,
    required this.relation,
    required this.imageUrl,
  });

  final bool? isMe;
  final String imageUrl;
  final FriendsRelation relation;

  @override
  Widget build(BuildContext context) {
    // final mediaQuery = MediaQuery.of(context);
    // bool isDevicePixelSmaller = mediaQuery.devicePixelRatio > 2;
    return SizedBox();
    // RippleContainer(
    //   height: isDevicePixelSmaller ? 140.h : 100.h,
    //   width: isDevicePixelSmaller ? 140.h : 100.h,
    //   child: Center(
    //     child: RippleContainer(
    //       height: isDevicePixelSmaller ? 100.h : 70.h,
    //       width: isDevicePixelSmaller ? 100.h : 70.h,
    //       child: CustomUserIconMarker(
    //         isMe: isMe ?? false,
    //         imageUrl: imageUrl,
    //         relation: relation,
    //         timeAgo: '0',
    //         isLive: false,
    //       ),
    //     ),
    //   ),
    // );
  }
}

class RippleContainer extends StatelessWidget {
  const RippleContainer({
    super.key,
    required this.child,
    required this.height,
    required this.width,
  });
  final Widget child;
  final double height, width;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.all(
            Radius.circular(width.r),
          ),
          border: Border.all(color: kCoralColor)),
      height: height.h,
      width: width.w,
      child: child,
    );
  }
}
