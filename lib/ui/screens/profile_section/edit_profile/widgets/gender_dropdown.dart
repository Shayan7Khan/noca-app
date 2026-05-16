import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/ui/screens/profile_section/edit_profile/edit_profile_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GenderDropDown extends StatelessWidget {
  const GenderDropDown({
    super.key,
    required this.model,
  });
  final EditProfileViewModel model;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      isExpanded: true,
      // value: model.genders.first.type,
      value: model.updateProfileBody.gender?.type ?? model.genders.first.type,
      elevation: 2,
      hint: const Text("Select Gender"),
      borderRadius: BorderRadius.circular(10.r),
      iconEnabledColor: _inputBorder(context).hintStyle?.color,
      decoration: InputDecoration(
        constraints: BoxConstraints(maxWidth: 73.w),
        isDense: true,
        contentPadding: EdgeInsets.zero,
        border: _inputBorder(context).border,
        focusedBorder: _inputBorder(context).border,
        enabledBorder: _inputBorder(context).border,
        hintText: 'gender',
        hintStyle: _inputBorder(context).hintStyle,
        filled: true,
        fillColor: kWhiteColor,
      ),
      dropdownColor: kWhiteColor,
      onChanged: (val) => model.onGenderChange(val.toString()),
      items: model.genders.map<DropdownMenuItem<String>>((Gender value) {
        return DropdownMenuItem<String>(
          value: value.type,
          child: Text(
            value.type ?? "",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
        );
      }).toList(),
    );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(border: InputBorder.none);
}
