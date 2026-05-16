import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/auth_section/sign_up/sign_up/sign_up_view.dart';
import 'package:noca/ui/screens/auth_section/sign_up/user_info/user_information_view.dart';
import 'package:noca/ui/screens/profile_section/edit_profile/edit_profile_view_model.dart';

class UpdatePersonalInfoDialog extends StatefulWidget {
  const UpdatePersonalInfoDialog({super.key, required this.viewModel});

  final EditProfileViewModel viewModel;

  @override
  State<UpdatePersonalInfoDialog> createState() =>
      _UpdatePersonalInfoDialogState();
}

class _UpdatePersonalInfoDialogState extends State<UpdatePersonalInfoDialog> {
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    return CustomProgressIndicator(
      isLoading: busy,
      child: Container(
          width: MediaQuery.of(context).size.width,
          padding:
              EdgeInsets.only(top: 14.w, bottom: 20.h, left: 20.w, right: 20.w),
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: widget.viewModel.personalInfoFormKey,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    20.0.heightSizeBox,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Update Personals Info",
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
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
                    fieldsTitleWidget(context, "First Name"),
                    4.0.heightSizeBox,
                    InputTextFormField(
                      hintText: 'Linh',
                      obscureText: false,
                      // textCapitalization: TextCapitalization.sentences,
                      controller: widget.viewModel.fNameCtrl,
                      inputFormatters: [
                        NoMultipleSpacesFormatter(),
                        FilteringTextInputFormatter.deny(
                            RegExp(r'^ ')), // Disallow leading space
                      ],
                      onChanged: (val) {
                        // String trimmedValue = removeExtraSpaces(val);
                        widget.viewModel.updateProfileBody.firstName =
                            val.trim();
                        // print(trimmedValue);

                        // widget.viewModel.fNameCtrl.text = trimmedValue;
                      },
                      validator: (val) {
                        if ((val ?? '').isEmpty) {
                          return "Please enter your first name";
                        }
                        return null;
                      },
                    ),
                    12.0.heightSizeBox,
                    fieldsTitleWidget(context, "Last Name"),
                    4.0.heightSizeBox,
                    InputTextFormField(
                      hintText: 'Nguyen',
                      obscureText: false,
                      // textCapitalization: TextCapitalization.sentences,
                      controller: widget.viewModel.lNameCtrl,
                      inputFormatters: [
                        NoMultipleSpacesFormatter(),
                        FilteringTextInputFormatter.deny(
                            RegExp(r'^ ')), // Disallow leading space
                      ],
                      onChanged: (val) {
                        // String trimmedValue = removeExtraSpaces(val);

                        widget.viewModel.updateProfileBody.lastName =
                            val.trim();
                        // print(trimmedValue);
                        // widget.viewModel.lNameCtrl.text = trimmedValue;
                      },
                      validator: (val) {
                        if ((val ?? '').isEmpty) {
                          return "Please enter your last name";
                        }
                        return null;
                      },
                    ),
                    12.0.heightSizeBox,

                    // fieldsTitleWidget(context, "Username"),
                    // 4.0.heightSizeBox,
                    // InputTextFormField(
                    //   hintText: 'linh.nguyen',
                    //   obscureText: false,
                    //   textCapitalization: TextCapitalization.sentences,
                    //   controller: viewModel.userNameCtrl,
                    //   readOnly: true,
                    //   onChanged: (val) =>
                    //       viewModel.updateProfileBody.userName = val,
                    //   validator: (val) => null,
                    // ),
                    // 12.0.heightSizeBox,
                    if (!(widget.viewModel.user.isSocialAuth ?? false)) ...[
                      fieldsTitleWidget(context, "Email"),
                      4.0.heightSizeBox,
                      InputTextFormField(
                        hintText: 'linh.nguyen@me.com',
                        obscureText: false,
                        // textCapitalization: TextCapitalization.sentences,
                        readOnly: (widget.viewModel.user.isSocialAuth ?? false),
                        controller: widget.viewModel.emailCtrl,
                        onChanged: (val) =>
                            widget.viewModel.updateProfileBody.email = val,
                        validator: (val) {
                          if ((val ?? '').isEmpty) {
                            return "Please enter your email";
                          }
                          return null;
                        },
                      ),
                      12.0.heightSizeBox,
                    ],
                    fieldsTitleWidget(context, "Phone Number"),
                    4.0.heightSizeBox,
                    InputPhoneNumberField(
                      controller: widget.viewModel.phoneCtrl,
                      // disableLengthCheck: false,
                      initialCountryCode:
                          widget.viewModel.updateProfileBody.countryCode ??
                              "US",
                      onCodeChange: (code) => widget.viewModel.updateProfileBody
                          .countryCode = code.dialCode,
                      onChanged: (phone) {
                        widget.viewModel.updateProfileBody.mobile =
                            phone.number;
                        widget.viewModel.updateProfileBody.countryCode =
                            phone.countryCode;
                      },
                    ),

                    // InputTextFormField(
                    //   hintText: '+92 3121234567',
                    //   obscureText: false,
                    //   // textCapitalization: TextCapitalization.sentences,
                    //   controller: widget.viewModel.phoneCtrl,
                    //   onChanged: (val) =>
                    //       widget.viewModel.updateProfileBody.mobile = val,
                    //   validator: (val) {
                    //     if ((val ?? '').isEmpty) {
                    //       return "Please enter your phone number";
                    //     }
                    //     return null;
                    //   },
                    // ),
                    12.0.heightSizeBox,
                    fieldsTitleWidget(context, "Date of birth"),
                    4.0.heightSizeBox,
                    InputTextFormField(
                      hintText: 'March 12, 1997',
                      obscureText: false,
                      readOnly: true,
                      // textCapitalization: TextCapitalization.sentences,
                      controller: widget.viewModel.dobCtrl,
                      onTap: () async {
                        final date = await selectDateOfBirth(context);
                        widget.viewModel.dobCtrl.text = date;
                        widget.viewModel.updateProfileBody.dateOfBirth = date;
                      },
                      onChanged: (val) =>
                          widget.viewModel.updateProfileBody.dateOfBirth = val,
                      validator: (val) => null,
                    ),
                    12.0.heightSizeBox,
                    fieldsTitleWidget(context, "Gender"),
                    4.0.heightSizeBox,
                    // InputTextFormField(
                    //   hintText: 'Male',
                    //   obscureText: false,
                    //   textCapitalization: TextCapitalization.sentences,
                    //   controller: viewModel.aboutMeCtrl,
                    //   // onChanged: (val) => viewModel.updateProfileBody.aboutMe = val,
                    //   validator: (val) => null,
                    //   suffixIcon: Icon(Icons.keyboard_arrow_down),
                    // ),
                    DynamicDropDown(
                      genders: widget.viewModel.genders,
                      selectedGender: widget.viewModel.user.gender,
                      onChange: (val) {
                        for (var element in widget.viewModel.genders) {
                          if (element.type == val) {
                            widget.viewModel.updateProfileBody.genderId =
                                element.id;
                          }
                        }
                      },
                    ),
                    40.0.heightSizeBox,
                    CustomButton(
                      text: "Update",
                      onPressed: () async {
                        if (widget.viewModel.personalInfoFormKey.currentState!
                            .validate()) {
                          widget.viewModel.personalInfoFormKey.currentState!
                              .save();
                          // GoRouter.of(context).pop();

                          // ///
                          setState(() {
                            busy = true;
                          });

                          // widget.viewModel.log.d(widget
                          //     .viewModel.updateProfileBody
                          //     .toJson());

                          await widget.viewModel.updatePersonalData();

                          // widget.viewModel.log.d(busy);
                          setState(() {
                            busy = false;
                          });
                          widget.viewModel.log.d(busy);
                        }
                      },
                    ),
                    10.0.heightSizeBox,
                  ]),
            ),
          )),
    );
  }

  Text fieldsTitleWidget(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(color: const Color(0xffA0A1B4)),
    );
  }

  selectDateOfBirth(context, {DateTime? initialDate}) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.day,
      keyboardType: TextInputType.datetime,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kCoralColor, // header background color
              onPrimary: kNileBlueColor, // header text color
              onSurface: kBlackColor, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
                // button text color
                style: TextButton.styleFrom(foregroundColor: kCoralColor))),
        child: child!,
      ),
    );
    // print(pickedDate);
    return pickedDate != null
        ? DateFormat('MMM d, yyyy').format(pickedDate)
        // ? DateFormat('yyyy-MM-dd').format(pickedDate)
        : null;
  }
}
