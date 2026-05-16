import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/password_field_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/profile_section/change_password/change_password_view_model.dart';
import 'package:provider/provider.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});
  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ChangePasswordViewModel(),
      child: Consumer<ChangePasswordViewModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: kBackgroundColor,
            body: SingleChildScrollView(
              child: Column(children: [
                // const CustomSearchBar(),
                Container(
                  height: 60.h,
                  width: MediaQuery.of(context).size.width,
                  color: kWhiteColor,
                ),
                Container(
                  decoration: BoxDecoration(
                      color: kWhiteColor,
                      borderRadius: BorderRadius.circular(8.r)),
                  margin: EdgeInsets.all(14.h),
                  padding: EdgeInsets.only(
                      left: 18.w, top: 21.h, right: 18, bottom: 16.h),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              padding: EdgeInsets.only(right: 0.w),
                              onPressed: () {
                                GoRouter.of(context).pop();
                              },
                              icon: const Icon(
                                Icons.arrow_back_ios,
                                size: 16,
                              ),
                            ),
                            Text(
                              "Change Password",
                              style: bodyTextStyle.copyWith(
                                color: kNileBlueColor,
                                fontSize: 18.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 21.h),
                        InputTextFormField(
                          isCapitalize: false,
                          controller: model.currentPasswordCtrl,
                          hintText: "Current Password",
                          obscureText: model.cPasswordVisibility,
                          suffixIcon: InkWell(
                            child: Icon(
                              Icons.remove_red_eye,
                              size: 18.h,
                              color: model.cPasswordVisibility
                                  ? kBlackColor
                                  : kPlatinumColor,
                            ),
                            onTap: () {
                              model.togglePasswordVisibility(
                                  PasswordType.currentPassword);
                            },
                          ),
                          onChanged: (val) {
                            model.checkFields();
                          },
                          validator: (val) {
                            return val.validateNull.length < 7
                                ? "Please enter valid old password"
                                : null;
                          },
                          // suffixIcon: ,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          " Set New Password",
                          style: bodyTextStyle.copyWith(
                            color: kBlackColor,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        InputTextFormField(
                          isCapitalize: false,
                          controller: model.newPasswordCtrl,
                          hintText: "New Password",
                          obscureText: model.nPasswordVisibility,
                          onChanged: (val) {
                            model.checkFields();
                          },
                          validator: (val) {
                            return val.validateNull.length < 7
                                ? "Please enter valid new password"
                                : null;
                          },
                          suffixIcon: InkWell(
                            child: Icon(
                              Icons.remove_red_eye,
                              size: 18.h,
                              color: model.nPasswordVisibility
                                  ? kBlackColor
                                  : kPlatinumColor,
                            ),
                            onTap: () {
                              model.togglePasswordVisibility(
                                  PasswordType.newPassword);
                            },
                          ),
                        ),
                        SizedBox(height: 7.h),
                        InputTextFormField(
                          isCapitalize: false,
                          focusNode: model.myFocusNode,
                          controller: model.verifyPasswordCtrl,
                          hintText: "Confirm New Password",
                          obscureText: false,
                          onChanged: (val) {
                            model.checkFields();
                          },
                          validator: (val) {
                            return model.verifyPasswordCtrl.text !=
                                    model.newPasswordCtrl.text
                                ? "New password and confirm password is not matching"
                                : null;
                          },
                        ),
                        SizedBox(height: 22.h),
                        CustomButton(
                          bgColor: model.fieldsChecked
                              ? kCoralColor
                              : kPlatinumColor,
                          textColor:
                              model.fieldsChecked ? kWhiteColor : kMartiniColor,
                          onPressed: !model.fieldsChecked
                              ? null
                              : () async {
                                  if (model.fieldsChecked) {
                                    if (_formKey.currentState!.validate()) {
                                      _formKey.currentState!.save();
                                      await model.updatePassword(context);
                                    }
                                  }
                                },
                          text: 'Update Password',
                        )
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
