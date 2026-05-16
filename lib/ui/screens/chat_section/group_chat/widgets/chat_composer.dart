import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/emoji_widget.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/ui/screens/chat_section/group_chat/group_chat_view_model.dart';

import '../../../../custom_widgets/other/profile_network_image.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({super.key, required this.viewModel});
  final GroupChatViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: !viewModel.showSuggestions
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .1),
                        offset: const Offset(0, 0),
                        blurRadius: 2.0,
                        spreadRadius: 0.0,
                      ),
                    ]),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ///
              Visibility(
                  visible: viewModel.showSuggestions, child: _buildUsersList()),

              ///
              Container(
                // height: 44.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.r),
                  color: kCyanBlueColor,
                ),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  IconButton(
                    icon: Image.asset(kEmojiImage,
                        height: 24.h,
                        width: 24.w,
                        color: viewModel.isEmojiSelected
                            ? Theme.of(context)
                                .colorScheme
                                .secondary //  kMidnightGreenColor
                            : kBlackColor),
                    onPressed: () => viewModel.toggleEmoji(),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: viewModel.messageController,
                      focusNode: viewModel.messageFocusNode,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      style: TextStyle(fontSize: 14.sp),
                      onChanged: viewModel.onTextChanged,
                      decoration: InputDecoration(
                        hintText: 'Start typing…',
                        hintMaxLines: 10,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 10.h),
                        hintStyle: TextStyle(
                            fontSize: 14.sp,
                            height: 1.66.h,
                            color: kGreyTextColor),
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
                      onPressed: viewModel.hasMessageContent
                          ? () {
                              viewModel.sendMessage();
                            }
                          : null,
                      icon: Image(
                          image: const AssetImage(kSentImage),
                          width: 24.w,
                          height: 24.h,
                          color: viewModel.hasMessageContent
                              ? kPrimaryColor
                              : kGreyTextColor),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
        Visibility(
          visible: viewModel.isEmojiSelected,
          child: SizedBox(
              height: 220.h,
              child: EmojiWidget(onEmojiSelected: (category, emoji) {
                viewModel.messageController.text =
                    viewModel.messageController.text + emoji.emoji;
              })),
        )
      ],
    );
  }

  Container _buildUsersList() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15.r),
          topRight: Radius.circular(15.r),
        ),
      ),
      child: ListView.separated(
        itemCount: viewModel.showSuggestions
            ? viewModel.filteredUsers.length
            : (viewModel.group?.conversationUsers ?? []).length,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          final convUser = viewModel.showSuggestions
              ? viewModel.filteredUsers[index]
              : viewModel.group?.conversationUsers[index];
          return ListTile(
            onTap: () {
              viewModel.addMentionUser(convUser!);
            },
            title: Text(
              // 'Sami Jan',
              "${convUser?.user?.firstName ?? ""} ${convUser?.user?.lastName ?? ""}",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                  height: 14 / 20,
                  letterSpacing: -0.2,
                  color: const Color(0xff172B4D)),
            ),
            subtitle: Text(
              '@${convUser?.user?.userName ?? '${convUser?.user?.firstName}'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
            ),
            leading: Stack(
              clipBehavior: Clip.none,
              children: [
                NetworkImageWidget(
                  url: convUser?.user?.imageUrl ?? "",
                  height: 40.h,
                  width: 40.w,
                ),
                Positioned(
                  top: -7,
                  right: -7,
                  child: Image.asset(
                      convUser?.user?.relation == FriendsRelation.bestFriend
                          ? kBestFriendImage
                          : convUser?.user?.relation == FriendsRelation.friend
                              ? kFriendImage
                              : kFofImage,
                      width: 20.w,
                      height: 20.h),
                )
              ],
            ),
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return Padding(
            padding: EdgeInsets.only(right: 28.w, left: 12.w),
            child: const Divider(
              height: 0,
              color: kCyanBlueColor,
            ),
          );
        },
      ),
    );
  }
}

class MentionTextInputFormatter extends TextInputFormatter {
  final List<ConversationUserModel> _users;
  final GroupChatViewModel viewModel;

  MentionTextInputFormatter(this._users, this.viewModel);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    ///
    viewModel.log.i("oldValue: ${oldValue.text}");
    viewModel.log.i("newValue: ${newValue.text}");

    /// Check if the input contains a mention (@)
    final mentionIndex = newValue.text.lastIndexOf('@');

    if (mentionIndex != -1) {
      final mentionQuery = newValue.text.substring(mentionIndex + 1);

      // Only allow letters and numbers for the mention after '@'
      final isValidMention = RegExp(r'^[a-zA-Z0-9_]*$').hasMatch(mentionQuery);
      if (!isValidMention) {
        // Restrict the input to valid characters
        return oldValue;
      }

      // Find users that match the mention query
      final matchedUsers = _users
          .where((user) => (user.user?.fullName ?? '')
              .toLowerCase()
              .contains(mentionQuery.toLowerCase()))
          .toList();

      viewModel.log.i("match users");
      for (var element in matchedUsers) {
        viewModel.log.w(element.user?.fullName ?? '');
      }

      // If the mention doesn't match any user, don't format the text
      if (matchedUsers.isEmpty) {
        viewModel.log.w("mention doesn't match any user");
        return newValue;
      }
    }

    return newValue; // Allow the new value if it's valid
  }
}
