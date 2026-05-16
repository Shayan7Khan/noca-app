import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/chat_section/create_group_chat/create_group_chat_view_model.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';

class CreateGroupChatView extends StatelessWidget {
  const CreateGroupChatView(
      {super.key, required this.selectedUsers, required this.postId});
  final List<User> selectedUsers;
  final int? postId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) =>
          CreateGroupChatViewModel(selectedUsers, context, postId),
      child: Consumer<CreateGroupChatViewModel>(
        builder: (context, viewModel, child) {
          return CustomProgressIndicator(
            isLoading: viewModel.state == ViewState.busy,
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              floatingActionButton: floatingButton(viewModel, context),
              body: Form(
                key: viewModel.formKey,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    upparPart(context, viewModel),

                    ///
                    8.0.verticalSpace,
                    lowerPart(context, viewModel),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Container lowerPart(
      BuildContext context, CreateGroupChatViewModel viewModel) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      decoration: const BoxDecoration(color: kWhiteColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ///
          TextFormField(
            controller: viewModel.groupDescriptionController,
            style: Theme.of(context).textTheme.bodyLarge,
            maxLines: 3,
            maxLength: 120,
            decoration: InputDecoration(
              hintText: "Group Description (Optional) ",
              hintStyle: inputDecorationTheme(context)
                  .hintStyle
                  ?.copyWith(color: kGreyTextColor),
              border: inputDecorationTheme(context).border,
              focusedBorder: inputDecorationTheme(context).border,
              enabledBorder: inputDecorationTheme(context).border,
            ),
          ),
          12.0.verticalSpace,

          ///
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                kFriendsTwoImage,
                color: kCaribbeanCurrentColor,
                height: 20.h,
                width: 20.w,
              ),
              10.0.horizontalSpace,
              Text(
                "Members (${selectedUsers.length})",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 14 / 12,
                    color: kCaribbeanCurrentColor),
              ),
            ],
          ),
          16.0.verticalSpace,

          ///
          Wrap(
            spacing: 15.h,
            runSpacing: 15.w,
            alignment: WrapAlignment.start,
            runAlignment: WrapAlignment.start,
            children: List.generate(
              selectedUsers.length,
              (index) => Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      NetworkImageWidget(
                        url: selectedUsers[index].imageUrl ?? "",
                        height: 40.h,
                        width: 40.w,
                      ),

                      ///
                      Positioned(
                        bottom: -4,
                        left: -4,
                        child: Image.asset(
                            selectedUsers[index].relation ==
                                    FriendsRelation.bestFriend
                                ? kBestFriendImage
                                : selectedUsers[index].relation ==
                                        FriendsRelation.friend
                                    ? kFriendImage
                                    : kFofImage,
                            width: 20.0,
                            height: 20.0),
                      )
                    ],
                  ),
                  // ),
                  SizedBox(height: 6.h),
                  Text(
                    selectedUsers[index].firstName ?? "",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          overflow: TextOverflow.ellipsis,
                          color: kBestFriendTextColor,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w400,
                        ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Container upparPart(
      BuildContext context, CreateGroupChatViewModel viewModel) {
    return Container(
      width: 375.w,
      color: kWhiteColor,
      padding:
          EdgeInsets.only(top: 50.h, left: 20.w, right: 20.w, bottom: 15.h),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => GoRouter.of(context).pop(),
                icon: Icon(Icons.arrow_back_ios,
                    size: 16.sp, color: kNileBlueColor),
              ),
              Text(
                "New group",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    height: 21 / 18,
                    color: kNileBlueColor),
              )
            ],
          ),
          10.0.verticalSpace,
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          10.0.verticalSpace,
          Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  viewModel.profileImageFile != null
                      ? CircleAvatar(
                          radius: 50.r,
                          backgroundImage: FileImage(
                            viewModel.profileImageFile!,
                          ),
                        )
                      : CircleAvatar(
                          radius: 50.r,
                          backgroundColor: kGreyColor,
                          child: const Icon(Icons.camera_alt_outlined,
                              color: kCaribbeanCurrentColor),
                        ),
                  Positioned(
                    bottom: -4,
                    right: -4,
                    child: IconButton(
                      padding: const EdgeInsets.all(0),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showBottomSheet(context, viewModel),
                      icon: CircleAvatar(
                          radius: 14.r,
                          backgroundColor: kWhiteColor,
                          child: Image.asset(
                            kUpdateProfileImage,
                            height: 20.h,
                            width: 20.w,
                          )),
                    ),
                  ),
                ],
              )),
          20.0.heightSizeBox,

          ///
          Row(
            children: [
              Expanded(
                child: InputTextFormField(
                  autofocus: false,
                  controller: viewModel.groupNameController,
                  hintText: 'Group Name',
                  obscureText: false,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter group name";
                    }
                    return null;
                  },
                  onChanged: (val) {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget floatingButton(
      CreateGroupChatViewModel viewModel, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: [0.01, 1],
          colors: [
            kPrimaryColor,
            kSandyBrownColor,
          ],
        ),
      ),
      child: FloatingActionButton(
        highlightElevation: 0,
        onPressed: () {
          if (viewModel.formKey.currentState!.validate()) {
            viewModel.formKey.currentState!.save();
            viewModel.createGroupChat();
          }
        },
        backgroundColor: kTransparentColor,
        elevation: 0,
        child: const Icon(Icons.check, color: kWhiteColor),
      ),
    );
  }

  showBottomSheet(context, CreateGroupChatViewModel viewModel) {
    showModalBottomSheet<void>(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(height: 30.h),
          ListTile(
            onTap: () {
              GoRouter.of(context).pop();
              viewModel.getImageFromGallery();
            },
            title: const Text("Gallery"),
            leading: const Icon(Icons.image),
          ),
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          ListTile(
            onTap: () {
              GoRouter.of(context).pop();
              viewModel.getImageFromCamera();
            },
            title: const Text("Camera"),
            leading: const Icon(Icons.camera),
          ),
        ],
      ),
    );
  }

  InputDecorationTheme inputDecorationTheme(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith();
}
