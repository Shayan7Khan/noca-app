// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/screens/chat_section/group_chat/group_chat_view_model.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/source.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/target.dart';
import 'package:provider/provider.dart';

class ChatSection extends StatelessWidget {
  const ChatSection({super.key, required this.model, this.imageUrl});
  final GroupChatViewModel model;
  final String? imageUrl;
  @override
  Widget build(BuildContext context) {
    return Consumer<GroupChatViewModel>(
      builder: (context, viewModel, child) => StreamBuilder(
        stream: viewModel.streamSocket.getResponse,
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          return Padding(
            padding: EdgeInsets.only(
                left: 15.w, top: 20.h, right: 15.w, bottom: 30.h),
            child: _buildIncludeScrollBehavior(
              child: RefreshIndicator(
                key: viewModel.refreshIndicatorKey,
                strokeWidth: 3,
                displacement: 10,
                edgeOffset: 10,
                color: kCoralColor,
                onRefresh: () async {
                  // model.getNextPage();
                  return Future<void>.delayed(const Duration(seconds: 1));
                },
                child: ListView.separated(
                  physics:
                      Platform.isIOS ? const ClampingScrollPhysics() : null,
                  addRepaintBoundaries: false,
                  controller: model.scrollController,
                  padding: EdgeInsets.only(bottom: 60.h, right: 3.w),
                  itemCount: viewModel.chatList.length,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    return isCurrentUserIsSender(viewModel, index)
                        ? SourceMessage(
                            post: model.chatList[index].post,
                            message: (viewModel.chatList[index].plainMessage
                                        .trim()
                                        .isNotEmpty
                                    ? viewModel.chatList[index].plainMessage
                                        .trim()
                                    : viewModel.chatList[index].message.trim())
                                .validateNull,
                            model: viewModel,
                            color: Theme.of(context)
                                .colorScheme
                                .secondary //  kMidnightGreenColor
                            )
                        : TargetMessage(
                            post: model.chatList[index].post,
                            backgroundColor: kCyanBlueColor,
                            message:
                                // (viewModel.chatList[index].plainMessage
                                //             .trim()
                                //             .isNotEmpty
                                // ?
                                viewModel.chatList[index].plainMessage.trim(),
                            //     : viewModel.chatList[index].message.trim())
                            // .validateNull,
                            imageUrl:
                                viewModel.chatList[index].user?.imageUrl ?? "",
                            userName:
                                ("${viewModel.chatList[index].user?.firstName ?? "Unknown"} ${viewModel.chatList[index].user?.lastName ?? ""}"),
                            onTap: () {
                              if (viewModel.chatList[index].user?.id != null) {
                                viewModel.navigateToFriendsProfile(context,
                                    viewModel.chatList[index].user?.id);
                              } else {
                                viewModel.log.i(viewModel.chatList[index].user);
                                // show toast user not found
                                Fluttertoast.showToast(msg: "User not found");
                              }
                            },
                            viewModel: viewModel,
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
      ),
    );
  }

  bool isCurrentUserIsSender(GroupChatViewModel viewModel, int index) {
    return viewModel.chatList[index].user?.id ==
        viewModel.authService.userProfile?.id;
  }

  Widget _buildIncludeScrollBehavior({required Widget child}) {
    return Platform.isAndroid
        ? ScrollConfiguration(behavior: CustomScrollBehavior(), child: child)
        : child;
  }
}
