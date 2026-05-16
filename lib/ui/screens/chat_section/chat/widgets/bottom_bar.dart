import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/emoji_widget.dart';
import 'package:noca/ui/screens/chat_section/chat/chat_view_model.dart';
import 'package:noca/core/constants/assets.dart';

class ChatBottomBar extends StatelessWidget {
  const ChatBottomBar({super.key, required this.model});
  final ChatViewModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        8.0.heightSizeBox,
        Container(
          //height: 44.h,
          width: 354.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.r),
            color: kCyanBlueColor,
          ),
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
            IconButton(
              // splashRadius: 10.r,
              icon: Image.asset(
                kEmojiImage,
                height: 24.h,
                width: 24.w,
                color: model.isEmojiSelected
                    ? Theme.of(context).colorScheme.secondary
                    : kBlackColor,
              ),
              onPressed: () => model.toggleEmoji(),
            ),
            Expanded(
              child: TextFormField(
                controller: model.messageController,
                focusNode: model.messageFocusNode,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 4,
                style: TextStyle(fontSize: 14.sp),
                onChanged: (val) => model.onTypingStart(val),
                decoration: InputDecoration(
                  hintText: 'Start typing…',
                  hintMaxLines: 10,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
                  hintStyle: TextStyle(
                      fontSize: 14.sp, height: 1.66.h, color: kGreyTextColor),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.r),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.r),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.w),
              child: IconButton(
                splashRadius: 20.r,
                onPressed: model.hasMessageContent
                    ? () {
                        model.stopTyping();
                        model.sendMessage();
                      }
                    : null,
                icon: Image(
                    image: const AssetImage(kSentImage),
                    width: 24.w,
                    height: 24.h,
                    color: model.hasMessageContent
                        ? kPrimaryColor
                        : kGreyTextColor),
              ),
            ),
          ]),
        ),
        8.0.heightSizeBox,
        if (model.isEmojiSelected)
          SizedBox(
              height: 220.h,
              child: EmojiWidget(onEmojiSelected: (category, emoji) {
                model.messageController.text =
                    model.messageController.text + emoji.emoji;
              }))
      ],
    );
  }
}
