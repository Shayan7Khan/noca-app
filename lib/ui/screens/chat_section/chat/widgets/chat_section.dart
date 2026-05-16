// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/screens/chat_section/chat/chat_view_model.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/source_message.dart';
import 'package:noca/ui/screens/chat_section/chat/widgets/target_message.dart';

class ChatSection extends StatelessWidget {
  const ChatSection({super.key, required this.model, this.imageUrl});
  final ChatViewModel model;
  final String? imageUrl;
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: model.streamSocket.getResponse,
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        return Padding(
          padding: EdgeInsets.only(left: 15.w, right: 15.w, top: 2.h),
          child: _buildIncludeScrollBehavior(
            child: RefreshIndicator(
              key: model.refreshIndicatorKey,
              strokeWidth: 3,
              displacement: 10,
              edgeOffset: 10,
              color: kCoralColor,
              onRefresh: () async {
                model.getNextPage();
                return Future<void>.delayed(const Duration(seconds: 1));
              },
              child: ListView.separated(
                physics: Platform.isIOS ? const ClampingScrollPhysics() : null,
                addRepaintBoundaries: false,
                controller: model.scrollController,
                padding: EdgeInsets.only(bottom: 0.h, right: 3.w, top: 10.h),
                itemCount: model.messages.length,
                shrinkWrap: true,
                itemBuilder: (BuildContext context, int index) {
                  return model.messages[index].conversationUsers?.fkUserId ==
                          locator<AuthService>().userProfile?.id
                      ? SourceMessage(
                          message: model.messages[index].message.validateNull,
                          post: model.messages[index].post != null &&
                                  model.messages[index].conversationUsers
                                          ?.fkUserId ==
                                      model.myId
                              ? model.messages[index].post
                              : null,
                          color: model.messages[index].status == "delivered"
                              ? kSlateGrayColor
                              : model.messages[index].status == "seen"
                                  ? Theme.of(context)
                                      .colorScheme
                                      .secondary // kMidnightGreenColor
                                  : kBlackColor,
                        )
                      : TargetMessage(
                          backgroundColor:
                              model.messages[index].id == model.scrollableChatId
                                  // ignore: deprecated_member_use
                                  ? kDarkGunmetal.withOpacity(0.3)
                                  : kCyanBlueColor,
                          message: model.messages[index].message.validateNull,
                          imageUrl: imageUrl.validateNull,
                          post: model.messages[index].post,
                        );
                },
                separatorBuilder: (BuildContext context, int index) {
                  return 8.0.heightSizeBox;
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIncludeScrollBehavior({required Widget child}) {
    return Platform.isAndroid
        ? ScrollConfiguration(behavior: CustomScrollBehavior(), child: child)
        : child;
  }
}
