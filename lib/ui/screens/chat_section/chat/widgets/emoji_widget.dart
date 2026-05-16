import 'dart:io';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';

class EmojiWidget extends StatelessWidget {
  const EmojiWidget({super.key, required this.onEmojiSelected});
  final void Function(Category?, Emoji) onEmojiSelected;

  @override
  Widget build(BuildContext context) {
    return EmojiPicker(
      onEmojiSelected: onEmojiSelected,
      config: Config(
        emojiViewConfig: EmojiViewConfig(
          columns: 8,
          emojiSizeMax: 25.sp * (Platform.isIOS ? 1.30 : 1.0),
          verticalSpacing: 0,
          horizontalSpacing: 0,
          gridPadding: EdgeInsets.zero,
          recentsLimit: 28,
          noRecents: const Text(
            'No Recents',
            style: TextStyle(fontSize: 20, color: Colors.black26),
            textAlign: TextAlign.center,
          ),
          buttonMode: ButtonMode.MATERIAL,
        ),
        emojiTextStyle: const TextStyle(),
        categoryViewConfig: CategoryViewConfig(
          initCategory: Category.RECENT,
          backgroundColor: const Color(0xFFF2F2F2),
          indicatorColor: kBlueColor,
          iconColor: kGreyColor,
          iconColorSelected: kBlueColor,
          backspaceColor: kBlueColor,
          tabIndicatorAnimDuration: kTabScrollDuration,
          categoryIcons: const CategoryIcons(),
        ),
        bottomActionBarConfig: BottomActionBarConfig(enabled: false),
        skinToneConfig: SkinToneConfig(
          dialogBackgroundColor: Colors.white,
          indicatorColor: kGreyColor,
          enabled: true,
        ),
        viewOrderConfig: ViewOrderConfig(),
        searchViewConfig: SearchViewConfig(
          backgroundColor: Colors.transparent,
        ),
      ),
    );
  }
}
