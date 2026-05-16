import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/filled_tonal_button.dart';
import 'package:noca/ui/custom_widgets/dialogs/interested_user_list.dart';
import 'package:noca/ui/custom_widgets/other/animated_outlined_container.dart';
import 'package:noca/ui/custom_widgets/other/event_interested_people.dart';
import 'package:noca/ui/custom_widgets/other/image_container.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
import 'package:visibility_detector/visibility_detector.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    Key? key,
    required this.post,
    required this.onTapShowMore,
    required this.onToggleInterested,
    required this.interestedFriends,
    this.eventReach,
    this.isClickable = true,
    this.isEventPreview = false,
    this.onNotInterested,
    this.onReport,
    this.onRefreshFeed,
  }) : super(key: key);
  final PostModel post;
  final bool isClickable;
  final VoidCallback onTapShowMore;
  final VoidCallback onToggleInterested;
  final List<TargetUser> interestedFriends;
  final Function(VisibilityInfo)? eventReach;
  final bool isEventPreview;
  final VoidCallback? onNotInterested;
  final VoidCallback? onReport;
  final VoidCallback? onRefreshFeed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isClickable
          ? () {
              GoRouter.of(context).push(
                  AppRoutes.feedPath + AppRoutes.eventPreviewPath,
                  extra: {
                    "id": post.id ?? 0,
                    "onRefreshFeed": onRefreshFeed,
                  });
            }
          : null,
      child: VisibilityDetector(
        key: Key('${post.id ?? 0}'),
        onVisibilityChanged: eventReach,
        child: Card(
          margin: EdgeInsets.symmetric(horizontal: 15.w, vertical: 7.h),
          shadowColor: kTransparentColor,
          surfaceTintColor: kTransparentColor,
          color: kWhiteColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (post.image != null) _EventImage(post: post),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 10.h),
                child: _EventDetails(
                  isEventPreview: isEventPreview,
                  post: post,
                  onTapShowMore: onTapShowMore,
                  onToggleInterested: onToggleInterested,
                  interestedFriends: interestedFriends,
                  onNotInterested: onNotInterested,
                  onReport: onReport,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventImage extends StatelessWidget {
  const _EventImage({
    required this.post,
  });
  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ImageContainer(
          height: 150.h,
          width: double.infinity,
          url: post.image,
          color: kWhiteColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(5.r),
            topRight: Radius.circular(5.r),
          ),
        ),
        Positioned(
          top: 8.h,
          left: 10.w,
          child: ContactButton(
            height: 26.h,
            width: 60.w,
            // padding: EdgeInsets.symmetric(horizontal: 10.w),
            imageUrl: kcalenderOutlineImage,
            title: 'Event',
            titleFont: 9.sp,
            onTap: () {
              print("${post.image}");
            },
          ),
        ),
      ],
    );
  }
}

class _EventDetails extends StatelessWidget {
  const _EventDetails({
    required this.post,
    required this.onTapShowMore,
    required this.onToggleInterested,
    required this.interestedFriends,
    required this.isEventPreview,
    this.onNotInterested,
    this.onReport,
  });
  final VoidCallback onTapShowMore;
  final VoidCallback onToggleInterested;
  final PostModel post;
  final List<TargetUser> interestedFriends;
  final bool isEventPreview;
  final VoidCallback? onNotInterested;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    // getInterestedFriends(post);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _EventTitle(
          post: post,
          isEventPreview: isEventPreview,
          onNotInterested: onNotInterested,
          onReport: onReport,
        ),
        SizedBox(height: 5.h),
        if (post.expireAt?.isNotEmpty ?? false)
          EventInfoTile(
              icon: kcalenderOutlineImage, detail: post.expireAt ?? ''),
        if (post.postLocation?.name?.isNotEmpty ?? false)
          EventInfoTile(
              icon: kEventLocIcon, detail: post.postLocation?.name ?? ''),
        if (interestedFriends.isEmpty) ...[
          const EventInfoTile(
              icon: kStarOutlineicon, detail: "Be the first to show interest"),
          SizedBox(height: 5.h),
        ] else ...[
          InkWell(
            onTap: () {
              showDialog(
                  context: context,
                  builder: (context) => InterestedFriendsDialogue(
                        title: 'People Interested in This Event',
                        subTitle: "Connect with interested attendees!",
                        count: interestedFriends.validateNull.length,
                        postId: post.id,
                        interestedUsers: interestedFriends,
                      ));
            },
            child:
                InterestedFriendsWidget(interestedFriends: interestedFriends),
          ),
        ],
        SizedBox(height: 5.h),
        if (post.isShowMore) ...[
          Text(
            'Description',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: kTitleColor,
                  letterSpacing: 0.15,
                ),
          ),
          Text(
            post.description ?? '',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.sp,
                  height: 1.5,
                  color: kBlackColor,
                ),
          ),
        ],
        _ShowMoreButton(
          post: post,
          onTapShowMore: onTapShowMore,
        ),
        SizedBox(height: 5.h),
        _EventActions(
          post: post,
          onToggleInterested: onToggleInterested,
        ),
      ],
    );
  }
}

class _EventTitle extends StatelessWidget {
  const _EventTitle({
    required this.post,
    required this.isEventPreview,
    this.onNotInterested,
    this.onReport,
  });

  final PostModel post;
  final bool isEventPreview;
  final VoidCallback? onNotInterested;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.eventTitle?.isNotEmpty ?? false)
          Row(
            children: [
              Expanded(
                child: Text(
                  (post.eventTitle ?? 'Title'),
                  maxLines: !isEventPreview ? 2 : null,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kBlackColor,
                        fontWeight: FontWeight.w600,
                        overflow:
                            !isEventPreview ? TextOverflow.ellipsis : null,
                        letterSpacing: 0.15,
                        fontSize: 16.sp,
                        // height: 28.8 / 18,
                      ),
                ),
              ),
              // Three-dot menu for event actions (always visible)
              // EventActionMenu(
              //   post: post,
              //   onNotInterested: onNotInterested,
              //   onReport: onReport,
              // ),
              CustomPopUpMenu(
                title: 'Event Actions',
                topics: ['Not Interested', 'Report'],
                action: (value) {
                  if (value == 1) {
                    onNotInterested?.call();
                  } else if (value == 2) {
                    onReport?.call();
                  }
                },
                icons: [
                  kNotInterestedImage,
                  kDangerImage,
                ],
                menuIcon: Image.asset(
                  kDotVertImage,
                  height: 20.h,
                  width: 20.w,
                  color: kBlackColor,
                ),
              ),
            ],
          ),
        if (post.user.businessProfile?.businessName?.isNotEmpty ?? false)
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Event by ',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: kBlackColor, height: 1.2),
                ),
                TextSpan(
                  text: post.user.businessProfile?.businessName ?? 'AntonX',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: const Color(0xffF89D57),
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ShowMoreButton extends StatelessWidget {
  const _ShowMoreButton({
    required this.post,
    required this.onTapShowMore,
  });

  final PostModel post;
  final VoidCallback onTapShowMore;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapShowMore,
      child: Row(
        children: [
          Text(
            post.isShowMore ? 'less' : 'more',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: const Color(0xffF89D57),
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                  height: 1.2,
                ),
          ),
          Icon(
            post.isShowMore
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down_outlined,
            size: 22.sp,
            color: const Color(0xffF89D57),
          ),
        ],
      ),
    );
  }
}

class _EventActions extends StatelessWidget {
  const _EventActions({required this.post, required this.onToggleInterested});

  final PostModel post;
  final VoidCallback onToggleInterested;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AnimatedOutlineContainer(
          message: "Interested",
          imageUrl: kStarOutlineicon,
          iconHeight: 20.h,
          iconWidth: 20.w,
          textFontSize: 14.sp,
          includeBorder: true,
          borderColor: kGrayColor,
          textColor: kGrayColor,
          buttonBackgroundColor: kWhiteColor,
          height: 40.h,
          width: 140.w,
          isSelected: post.isInterested,
          onTap: onToggleInterested,
        ),
        AnimatedOutlineContainer(
          message: "Share",
          imageUrl: kShareIcon,
          iconHeight: 20.h,
          iconWidth: 20.w,
          textFontSize: 14.sp,
          includeBorder: true,
          borderColor: kGrayColor,
          textColor: kGrayColor,
          buttonBackgroundColor: kWhiteColor,
          height: 40.h,
          width: 140.w,
          onTap: () async {
            await GoRouter.of(context).push(AppRoutes.shareListPath,
                extra: {"addNewMembers": false, "post": post});
          },
        ),
      ],
    );
  }
}

class EventInfoTile extends StatelessWidget {
  const EventInfoTile({super.key, this.icon, this.detail});

  final String? icon;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            icon ?? kcalenderOutlineImage,
            width: 20.w,
            height: 20.h,
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Text(
              detail ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kBlackColor,
                    height: 1.2,
                    textBaseline: TextBaseline.alphabetic,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
