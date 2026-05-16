import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class EditFieldWidget extends StatelessWidget {
  final String field;
  final bool fieldEnabled;
  final FocusNode? focusNode;
  final VoidCallback onIconTap;
  final VoidCallback? onRemoveIconTap;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextEditingController controller;
  final TextInputType? inputType;
  final String? hint;
  final bool isCapitalize;
  final bool isSocialAuth;
  final int? maxLength;
  final double bottomPadding;
  final double topPadding;
  final double horizontalPadding;
  final bool isIncludeTitle;
  final VoidCallback? onEditFieldTap;
  final bool includeRemoveButton;
  final bool autoFocus;
  const EditFieldWidget({
    super.key,
    required this.field,
    required this.fieldEnabled,
    this.focusNode,
    required this.onIconTap,
    this.onRemoveIconTap,
    required this.onChanged,
    required this.controller,
    this.isSocialAuth = false,
    this.includeRemoveButton = false,
    this.inputType,
    this.isCapitalize = true,
    this.maxLength,
    this.validator,
    this.hint,
    this.onEditFieldTap,
    this.bottomPadding = 7,
    this.topPadding = 7,
    this.horizontalPadding = 16,
    this.isIncludeTitle = true,
    this.autoFocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: horizontalPadding.w,
          bottom: bottomPadding.h,
          top: topPadding.h,
          right: horizontalPadding.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isIncludeTitle)
                  Text(field,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 13.sp, color: kMetallicSilver)),
                TextFormField(
                  onTap: onEditFieldTap,
                  keyboardType: inputType,
                  validator: validator,
                  onChanged: onChanged,
                  focusNode: focusNode,
                  enabled: fieldEnabled,
                  autofocus: autoFocus,
                  textCapitalization: isCapitalize
                      ? TextCapitalization.words
                      : TextCapitalization.none,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    hintText: hint.validateNull,
                    focusColor: kAtomicTangerineColor,
                    border: _inputDecoration(context).border,
                    enabledBorder: _inputDecoration(context).border,
                    focusedBorder: _inputDecoration(context).border,
                  ),
                  controller: controller,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xff0D0F23), fontSize: 13.sp),
                  maxLength: maxLength,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecorationTheme _inputDecoration(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(
            border: InputBorder.none,
          );
}
