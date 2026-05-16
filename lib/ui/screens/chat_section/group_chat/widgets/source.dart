import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/source_message.dart';
import 'package:noca/ui/screens/chat_section/group_chat/group_chat_view_model.dart';

class SourceMessage extends StatelessWidget {
  const SourceMessage(
      {super.key,
      required this.message,
      required this.model,
      required this.color,
      this.post});
  final String message;
  final GroupChatViewModel model;
  final Color color;
  final PostModel? post;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (post != null) ...[
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: _buildEventPreviewContainer(context),
          ),
        ],
        if (message.isNotEmpty)
          Stack(
            clipBehavior: Clip.none,
            children: [
              _buildMessageWidget(context),
              Positioned(
                right: -5.w,
                bottom: 5.h,
                child: Image(
                    image: const AssetImage(kSeenImage),
                    width: 16.w,
                    height: 16.h,
                    color: color),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildEventPreviewContainer(BuildContext context) {
    return EventChatWidget(post: post, message: message, color: color);
  }

  Row _buildMessageWidget(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: SizedBox(width: 5)),
        Container(
          color: Colors.transparent,
          constraints:
              BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .8),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Container(
                  decoration: BoxDecoration(
                    color: kBotticelliColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                      bottomLeft: Radius.circular(16.r),
                      bottomRight: const Radius.circular(0),
                    ),
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    child:
                        //  Text(message)
                        RichText(
                      text: TextSpan(
                        children: _buildTextSpans(message),
                      ),
                    ),
                  ))),
        ),
      ],
    );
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
          style: chatTextStyle, // Style for normal text
        ));
      }

      // Add the mention part as a styled text span
      final mentionId = match.group(1);
      spans.add(TextSpan(
        text: getUsernameById(mentionId!), // Display text for mention
        style: chatTextStyle.copyWith(
          fontWeight: FontWeight.w500,
          color: const Color(0xff29B3CD),
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () {
            if (mentionId != model.authService.userProfile?.id.toString()) {
              // Handle mention tap (e.g., navigate to user profile)
              model.log.i('Mention tapped: $mentionId');
              model.navigateToFriendsProfile(getContext!, int.parse(mentionId));
            } else {
              // Handle mention tap (e.g., navigate to user profile)
              model.log.i('Mention tapped: $mentionId');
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
        style: chatTextStyle.copyWith(color: kChatMessageColor),
      ));
    }

    return spans;
  }

  String getUsernameById(String userId) {
    // Get username by user ID
    for (var user in model.group?.conversationUsers ?? []) {
      if (user.user?.id.toString() == userId) {
        return "@${user.user?.fullName ?? ''}";
      }
    }
    return '';
  }
}
