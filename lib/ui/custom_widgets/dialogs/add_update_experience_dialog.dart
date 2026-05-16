import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';

class AddUpdateWorkDialog extends StatefulWidget {
  const AddUpdateWorkDialog(
      {super.key,
      required this.jobCtrl,
      required this.companyCtrl,
      required this.subString,
      this.onDelete,
      this.onUpdate,
      this.onAdd,
      this.isUpdate = false});

  final TextEditingController jobCtrl;
  final TextEditingController companyCtrl;
  final String subString;
  final bool isUpdate;
  final VoidCallback? onDelete;
  final VoidCallback? onAdd;
  final VoidCallback? onUpdate;

  @override
  State<AddUpdateWorkDialog> createState() => _AddUpdateWorkDialogState();
}

class _AddUpdateWorkDialogState extends State<AddUpdateWorkDialog> {
  @override
  initState() {
    value1 = widget.jobCtrl.text;
    value2 = widget.companyCtrl.text;
    super.initState();
  }

  String value1 = '';
  String value2 = '';
  @override
  Widget build(BuildContext context) {
    return Container(
        // height: widget.isUpdate ? 470.h : 400.h,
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
              // 20.0.heightSizeBox,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isUpdate ? "Update experience" : "Add experience",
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
                "Job Title",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: const Color(0xffA0A1B4)),
              ),
              12.0.heightSizeBox,
              InputTextFormField(
                  hintText: 'Finance',
                  obscureText: false,
                  textCapitalization: TextCapitalization.sentences,
                  controller: widget.jobCtrl,
                  // onChanged: (val) => viewModel.updateProfileBody.aboutMe = val,
                  validator: (val) => null,
                  onChanged: (p0) {
                    setState(() {
                      value1 = p0;
                    });
                  }),
              12.0.heightSizeBox,
              Text(
                "Company",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: const Color(0xffA0A1B4)),
              ),
              12.0.heightSizeBox,
              InputTextFormField(
                  hintText: 'Morgan Stanley',
                  obscureText: false,
                  textCapitalization: TextCapitalization.sentences,
                  controller: widget.companyCtrl,
                  // onChanged: (val) => viewModel.updateProfileBody.aboutMe = val,
                  validator: (val) => null,
                  onChanged: (p0) {
                    setState(() {
                      value2 = p0;
                    });
                  }),
              40.0.heightSizeBox,
              CustomButton(
                  text: widget.isUpdate ? "Update" : "Add",
                  onPressed:
                      value1.trimRight().isEmpty && value2.trimRight().isEmpty
                          ? null
                          : () async {
                              if (widget.isUpdate) {
                                widget.onUpdate!();
                              } else if (widget.onAdd != null) {
                                widget.onAdd!();
                              }
                              GoRouter.of(context).pop(true);
                            }),
              if (widget.isUpdate) ...[
                24.0.heightSizeBox,
                Center(
                  child: TextButton(
                    onPressed: () async {
                      bool? isDelete = await GoRouter.of(context).push(
                          "/delete_confirmation_dialog",
                          extra: {"subString": widget.subString}) as bool;

                      if (isDelete) {
                        ///
                        widget.onDelete!();
                        GoRouter.of(context).pop(true);
                      }
                    },
                    child: Text(
                      "Delete experience",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xff0D0F23).withValues(alpha: .7),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
              // 10.0.heightSizeBox,
            ]));
  }
}
