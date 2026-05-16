// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';

class AddUpdateEducationDialog extends StatefulWidget {
  const AddUpdateEducationDialog(
      {super.key,
      required this.schoolCtrl,
      required this.degreeCtrl,
      required this.subString,
      this.onDelete,
      this.onUpdate,
      this.onAdd,
      this.isUpdate = false});

  final TextEditingController schoolCtrl;
  final TextEditingController degreeCtrl;
  final String subString;
  final bool isUpdate;
  final VoidCallback? onDelete;
  final VoidCallback? onAdd;
  final VoidCallback? onUpdate;

  @override
  State<AddUpdateEducationDialog> createState() =>
      _AddUpdateEducationDialogState();
}

class _AddUpdateEducationDialogState extends State<AddUpdateEducationDialog> {
  @override
  initState() {
    value1 = widget.schoolCtrl.text;
    value2 = widget.degreeCtrl.text;
    super.initState();
  }

  String value1 = '';
  String value2 = '';
  @override
  Widget build(BuildContext context) {
    return Container(
        // height: widget.isUpdate ? 460.h : 420.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(12.r),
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
                    widget.isUpdate ? "Update education" : "Add education",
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
              28.0.heightSizeBox,
              Text(
                "School Name",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: const Color(0xffA0A1B4)),
              ),
              12.0.heightSizeBox,
              InputTextFormField(
                  hintText: 'Harvard University',
                  obscureText: false,
                  textCapitalization: TextCapitalization.sentences,
                  controller: widget.schoolCtrl,
                  validator: (val) => null,
                  onChanged: (p0) {
                    setState(() {
                      value2 = p0;
                    });
                  }),
              12.0.heightSizeBox,
              Text(
                "Degree",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: const Color(0xffA0A1B4)),
              ),
              12.0.heightSizeBox,
              InputTextFormField(
                  hintText: 'Business',
                  obscureText: false,
                  textCapitalization: TextCapitalization.sentences,
                  controller: widget.degreeCtrl,
                  validator: (val) => null,
                  onChanged: (p0) {
                    setState(() {
                      value1 = p0;
                    });
                  }),
              40.0.heightSizeBox,
              CustomButton(
                  text: widget.isUpdate ? "Update" : "Add",
                  onPressed:
                      value1.trimRight().isEmpty && value2.trimRight().isEmpty
                          ? null
                          : () {
                              if (widget.isUpdate) {
                                widget.onUpdate!();
                              } else if (widget.onAdd != null) {
                                widget.onAdd!();
                              }
                              GoRouter.of(context).pop(true);
                            }),
              if (widget.isUpdate) ...[
                20.0.heightSizeBox,
                Center(
                  child: TextButton(
                    onPressed: () async {
                      bool? isDelete = await GoRouter.of(context).push(
                          "/delete_confirmation_dialog",
                          extra: {"subString": widget.subString}) as bool;

                      if (isDelete) {
                        widget.onDelete!();
                        GoRouter.of(context).pop(true);
                      }
                    },
                    child: Text(
                      "Delete Education",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xff0D0F23).withValues(alpha: .7),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ]));
  }
}
