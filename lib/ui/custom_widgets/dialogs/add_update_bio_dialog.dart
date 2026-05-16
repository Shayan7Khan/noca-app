import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/profile_section/edit_profile/edit_profile_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditProfileBioDialog extends StatefulWidget {
  const EditProfileBioDialog(
      {super.key, required this.viewModel, this.isUpdate = false});

  final EditProfileViewModel viewModel;
  final dynamic isUpdate;

  @override
  State<EditProfileBioDialog> createState() => _EditProfileBioDialogState();
}

class _EditProfileBioDialogState extends State<EditProfileBioDialog> {
  bool isLoad = false;

  @override
  Widget build(BuildContext context) {
    return CustomProgressIndicator(
      isLoading: isLoad,
      child: Container(
          // height: 400.h,
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.isUpdate ? "Update about me" : "Add about me",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: const Color(0xff0D0F23),
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    IconButton(
                      onPressed: () => GoRouter.of(context).pop(),
                      icon: Icon(Icons.close,
                          color: const Color(0xff42526E), size: 20.r),
                    ),
                  ],
                ),
                32.0.heightSizeBox,
                Text(
                  "Bio",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: const Color(0xffA0A1B4)),
                ),
                12.0.heightSizeBox,
                InputTextFormField(
                  hintText: 'About Me',
                  obscureText: false,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 3,
                  maxLength: 120,
                  controller: widget.viewModel.aboutMeCtrl,
                  onChanged: (val) {
                    setState(() {
                      widget.viewModel.aboutMe = val;
                    });
                  },
                  validator: (val) => null,
                ),
                32.0.heightSizeBox,
                CustomButton(
                  text:
                      widget.viewModel.user.aboutMe != null ? "Update" : "Add",
                  onPressed: widget.viewModel.aboutMeCtrl.text.isEmpty
                      ? null
                      : () async {
                          if (widget.viewModel.aboutMeCtrl.text.isNotEmpty) {
                            // setState(() {
                            //   isLoad = true;
                            // });
                            widget.viewModel.updateUserBio();
                            GoRouter.of(context).pop();
                            // setState(() {
                            //   isLoad = false;
                            // });
                          }
                        },
                ),
              ])),
    );
  }
}
