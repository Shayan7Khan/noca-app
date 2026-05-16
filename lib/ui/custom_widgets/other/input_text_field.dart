import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InputTextFormField extends StatelessWidget {
  const InputTextFormField({
    super.key,
    this.hintText,
    this.controller,
    this.suffixIcon,
    required this.obscureText,
    this.onChanged,
    this.focusNode,
    this.validator,
    this.autofocus = false,
    this.onTap,
    this.isCapitalize = true,
    this.readOnly = false,
    this.enabled = true,
    this.includeBorders = true,
    this.inputType,
    this.prefix,
    this.maxLines,
    this.maxLength,
    this.textCapitalization,
    this.inputFormatters,
  });

  final TextEditingController? controller;
  final Widget? suffixIcon;
  final TextInputType? inputType;
  final String? hintText;
  final dynamic onTap;
  final bool autofocus;
  final bool obscureText;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final dynamic focusNode;
  final bool isCapitalize;
  final bool readOnly;
  final bool enabled;
  final bool includeBorders;
  final Widget? prefix;
  final int? maxLines;
  final int? maxLength;
  final TextCapitalization? textCapitalization;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    BuildContext _ = context;
    return TextFormField(
      onTap: onTap,
      autofocus: autofocus,
      keyboardType: inputType,
      onChanged: onChanged,
      obscureText: obscureText,
      cursorColor: kCoralColor,
      validator: validator,
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      enabled: enabled,
      maxLines: maxLines ?? 1,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      style: inputTheme(context)
          .hintStyle
          ?.copyWith(fontSize: 15.sp, color: kNileBlueColor),
      textCapitalization: (textCapitalization) ??
          (isCapitalize ? TextCapitalization.words : TextCapitalization.none),
      decoration: InputDecoration(
        prefix: prefix ?? SizedBox(width: 10.w),
        suffixIcon: suffixIcon,
        fillColor: kWhiteColor,
        hintText: hintText,
        hintStyle: inputTheme(context).hintStyle,
        enabledBorder: includeBorders
            ? inputTheme(context).enabledBorder
            : noBorderTheme(context).enabledBorder,
        focusedBorder: includeBorders
            ? inputTheme(context).focusedBorder?.copyWith(
                  borderSide: const BorderSide(color: kCoralColor),
                )
            : noBorderTheme(context).focusedBorder,
        border: includeBorders
            ? inputTheme(context).border
            : noBorderTheme(context).border,
        filled: true,
      ),
    );
  }

  InputDecorationTheme inputTheme(BuildContext context) =>
      Theme.of(context).inputDecorationTheme;
  InputDecorationTheme noBorderTheme(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          );
}
