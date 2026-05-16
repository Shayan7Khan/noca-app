import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/source_message.dart';
import 'package:noca/ui/screens/chat_section/group_chat/group_chat_view_model.dart';

import '../../../../../core/services/auth_service.dart';
import '../../../../../locator.dart';

class TargetMessage extends StatelessWidget {
  const TargetMessage(
      {super.key,
      required this.message,
      required this.imageUrl,
      required this.userName,
      required this.onTap,
      this.post,
      required this.viewModel,
      this.backgroundColor = kCyanBlueColor});

  final String message, imageUrl;
  final String userName;
  final Color backgroundColor;
  final VoidCallback onTap;
  final GroupChatViewModel viewModel;
  final PostModel? post;

  @override
  Widget build(BuildContext context) {
    print(message);
    return Padding(
      padding: EdgeInsets.only(right: 30.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                  onPressed: onTap,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  icon: NetworkImageWidget(
                      url: imageUrl, width: 30.w, height: 30.h)),
            ],
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post != null) ...[
                  Padding(
                    padding: EdgeInsets.only(top: 5.h, left: 10.w, bottom: 5.h),
                    child: _buildEventPreviewContainer(context),
                  ),
                ],
                if (message.isNotEmpty)
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.only(
                          top: 6.h, bottom: 8.h, left: 10.w, right: 20.w),
                      margin: EdgeInsets.only(left: 10.w),
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        // borderRadius: BorderRadius.circular(10.r),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(0.r),
                          topRight: Radius.circular(16.r),
                          bottomLeft: Radius.circular(16.r),
                          bottomRight: Radius.circular(16.r),
                        ),
                      ),
                      // width: MediaQuery.of(context).size.width * .7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        // mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            userName,
                            style: chatTextStyle.copyWith(
                              color: const Color(0xffF68C5A),
                              fontSize: 10.sp,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          // Text(
                          //   message,
                          //   style: chatTextStyle,
                          //   textAlign: TextAlign.left,
                          // ),
                          RichText(
                            text: TextSpan(
                              children: _buildTextSpans(message),
                            ),
                          ),
                          // BubbleNormal(
                          //   constraints: BoxConstraints(
                          //       maxWidth: MediaQuery.of(context).size.width * .7),
                          //   text: message,
                          //   isSender: false,
                          //   color: backgroundColor,
                          //   tail: false,
                          //   textStyle: chatTextStyle,
                          //   // sent: true,
                          //   // delivered: true,
                          //   // seen: true,
                          // ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventPreviewContainer(BuildContext context) {
    return EventChatWidget(
        post: post, message: message, color: backgroundColor);
  }

// Function to build text spans from the processed message
  List<TextSpan> _buildTextSpans(String message) {
    final List<TextSpan> spans = [];
    final mentionRegex = RegExp(r'\[mention:(\d+)\]');
    int lastIndex = 0;

    // Match mentions in the message
    for (final match in mentionRegex.allMatches(message)) {
      // Add the non-mention part before the match
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: message.substring(lastIndex, match.start),
          style: chatTextStyle,
          // Style for normal text
        ));
      }

      // Add the mention part as a styled text span
      final mentionId = match.group(1);
      spans.add(TextSpan(
        text: getUsernameById(mentionId!), // Display text for mention
        style: chatTextStyle.copyWith(
            fontWeight: FontWeight.w500, color: const Color(0xff29B3CD)),
        recognizer: TapGestureRecognizer()
          ..onTap = () {
            if (mentionId != viewModel.authService.userProfile?.id.toString()) {
              // Handle mention tap (e.g., navigate to user profile)
              viewModel.log.i('Mention tapped: $mentionId');
              // go to profile view
              viewModel.navigateToFriendsProfile(
                  getContext!, int.parse(mentionId));
            } else {
              // Handle mention tap (e.g., navigate to user profile)
              viewModel.log.i('Mention tapped: $mentionId');
              // go to profile view
              GoRouter.of(getContext!).go(AppRoutes.profilePath);
            }
          },
      ));

      lastIndex = match.end; // Update lastIndex for the next iteration
    }

    // Add any remaining normal text after the last mention
    if (lastIndex < message.length) {
      spans.add(TextSpan(
        text: message.substring(lastIndex),
        style: chatTextStyle.copyWith(color: kChatMessageColor, height: 1.3),
      ));
    }

    return spans;
  }

  String getUsernameById(String userId) {
    // Get username by user ID
    if (userId == locator<AuthService>().userProfile?.id.toString()) {
      return "@${locator<AuthService>().userProfile?.fullName ?? ''}";
    }
    for (ConversationUserModel user
        in viewModel.group?.conversationUsers ?? []) {
      if (user.user?.id.toString() == userId) {
        return "@${user.user?.fullName ?? ''}";
      }
    }
    return '';
  }
}
