import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/chat_section/group_chat_detail/group_chat_detail_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UpdateGroupInfoDialog extends StatefulWidget {
  const UpdateGroupInfoDialog({super.key, required this.viewModel});

  final GroupChatDetailViewModel viewModel;

  @override
  State<UpdateGroupInfoDialog> createState() => _UpdateGroupInfoDialogState();
}

class _UpdateGroupInfoDialogState extends State<UpdateGroupInfoDialog> {
  @override
  Widget build(BuildContext context) {
    return Container(
      // height: 572.h,
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: CustomProgressIndicator(
        isLoading: widget.viewModel.state == ViewState.busy,
        bgColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            topBar(context),
            24.0.heightSizeBox,
            Align(alignment: Alignment.center, child: groupImage(context)),
            24.0.heightSizeBox,
            Text(
              "Group Name",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: const Color(0xffA0A1B4)),
            ),
            12.0.heightSizeBox,
            InputTextFormField(
              hintText: 'University friends',
              obscureText: false,
              textCapitalization: TextCapitalization.sentences,
              controller: widget.viewModel.groupNameCtrl,
              // onChanged: (val) => viewModel.updateProfileBody.aboutMe = val,
              validator: (val) => null,
            ),
            16.0.heightSizeBox,
            Text(
              "Description",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: const Color(0xffA0A1B4)),
            ),
            12.0.heightSizeBox,
            InputTextFormField(
              hintText:
                  'Welcome to our university squad! 🎓 Connect, stay updated with your fellow classmates in this lively chat',
              obscureText: false,
              maxLength: 120,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              controller: widget.viewModel.groupDescriptionCtrl,
              // onChanged: (val) => viewModel.updateProfileBody.aboutMe = val,
              validator: (val) => null,
            ),
            32.0.heightSizeBox,
            CustomButton(
              text: "Update",
              borderRadius: 38.r,
              maximumSize: Size(303.w, 48.h),
              onPressed:
                  // viewModel.aboutMeCtrl.text.isEmpty
                  //     ?
                  // null
                  // :
                  () async {
                if (widget.viewModel.groupNameCtrl.text.isNotEmpty) {
                  setState(() {
                    widget.viewModel.setState(ViewState.busy);
                  });
                  await widget.viewModel.updateGroupDetails();
                  setState(() {
                    widget.viewModel.setState(ViewState.idle);
                  });
                  // GoRouter.of(context).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Stack groupImage(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.viewModel.imageFile != null
            ? CircleAvatar(
                radius: 45.r,
                backgroundImage: FileImage(
                  File(widget.viewModel.imageFile!.path),
                ),
              )
            : NetworkImageWidget(
                isGroup: true,
                url: widget.viewModel.group.profilePicture,
                height: 85.h,
                width: 85.w,
              ),
        //
        Positioned(
          bottom: -4,
          right: -4,
          child: IconButton(
            padding: const EdgeInsets.all(0),
            visualDensity: VisualDensity.compact,
            onPressed: () => showBottomSheet(context, widget.viewModel),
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
    );
  }

  Row topBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Update Group details",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xff0D0F23),
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
        ),
        IconButton(
          onPressed: () => GoRouter.of(context).pop(),
          icon: Icon(Icons.close, color: const Color(0xff42526E), size: 20.r),
        ),
      ],
    );
  }

  showBottomSheet(_, GroupChatDetailViewModel model) {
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
            onTap: () async {
              GoRouter.of(context).pop();
              await model.getImageFromGallery();
              setState(() {});
            },
            title: const Text("Gallery"),
            leading: const Icon(Icons.image),
          ),
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          ListTile(
            onTap: () async {
              GoRouter.of(context).pop();
              await model.getImageFromCamera();
              setState(() {});
            },
            title: const Text("Camera"),
            leading: const Icon(Icons.camera),
          ),
        ],
      ),
    );
  }
}
