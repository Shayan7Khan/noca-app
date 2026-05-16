import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view_model.dart';

class FabWithOptions extends StatefulWidget {
  final ConversationViewModel viewModel;
  const FabWithOptions({super.key, required this.viewModel});
  @override
  FabWithOptionsState createState() => FabWithOptionsState();
}

class FabWithOptionsState extends State<FabWithOptions>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        // The two options that appear above the FAB
        if (_isExpanded)
          Positioned(
            bottom: 80.h,
            right: 10.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(8.r)),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      stops: [0.5, 1],
                      colors: [Color(0xffF8E8E1), Color(0xffF8E8E1)],
                    ),
                  ),
                  child: FloatingActionButton.extended(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    highlightElevation: 0,
                    onPressed: () async {
                      _toggle();
                      await GoRouter.of(context).push(
                          "${AppRoutes.conversationPath}${AppRoutes.contactsPath}",
                          extra: {
                            "addNewMembers": false,
                            "alreadyMembers": <User>[]
                          });
                      widget.viewModel.getConversations(isRefresh: false);
                    },
                    label: Row(
                      children: [
                        Text(
                          "Group Chat",
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: kNileBlueColor,
                                  ),
                        ),
                        SizedBox(width: 12.w),
                        Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              stops: [0.1, 0.9],
                              colors: [kPrimaryColor, kSandyBrownColor],
                            ),
                          ),
                          padding: EdgeInsets.all(8.h),
                          child: Image.asset(kFriendOfFriendImage,
                              width: 15.w, height: 15.h, color: kWhiteColor),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(8.r)),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      stops: [1, 1],
                      colors: [Color(0xffF8E8E1), Color(0xffF8E8E1)],
                    ),
                  ),
                  child: FloatingActionButton.extended(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    highlightElevation: 0,
                    onPressed: () async {
                      _toggle();
                      await GoRouter.of(context).push(
                          "${AppRoutes.conversationPath}${AppRoutes.newMessagePath}");
                      widget.viewModel.getConversations(isRefresh: false);
                    },
                    label: Row(
                      children: [
                        Text(
                          "Individual Chat",
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: kNileBlueColor,
                                  ),
                        ),
                        SizedBox(width: 12.w),
                        Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              stops: [0.1, 0.9],
                              colors: [kPrimaryColor, kSandyBrownColor],
                            ),
                          ),
                          padding: EdgeInsets.all(8.h),
                          child: Icon(Icons.person,
                              color: kWhiteColor, size: 15.w),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        // The FAB that toggles between the icon/text and the cross
        Positioned(
          bottom: 10.h,
          right: 10.h,
          child: _isExpanded
              ? Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      stops: [0.1, 0.9],
                      colors: [kPrimaryColor, kSandyBrownColor],
                    ),
                  ),
                  child: FloatingActionButton(
                    onPressed: _toggle,
                    highlightElevation: 0,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    child: const Icon(Icons.close, color: kWhiteColor),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(8.r)),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      stops: [0.1, 0.9],
                      colors: [kPrimaryColor, kSandyBrownColor],
                    ),
                  ),
                  child: FloatingActionButton.extended(
                    elevation: 0,
                    onPressed: _toggle,
                    highlightElevation: 0,
                    backgroundColor: Colors.transparent,
                    label: Row(
                      children: [
                        Image.asset(
                          "$kMessageUrl/new_conv.png",
                          height: 19.h,
                          width: 19.w,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          "New Conversation",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: kWhiteColor,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
