import 'package:flutter/material.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/other/sub_heading.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/screens/auth_section/login/complete_profile/complete_profile_vm.dart';

import '../../../../custom_widgets/other/input_text_field.dart';

class RegisterPhoneView extends StatelessWidget {
  const RegisterPhoneView({super.key, required this.userId});
  final int userId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => RegisterPhoneViewModel(userId, context),
      child: Consumer<RegisterPhoneViewModel>(
        builder: (context, viewModel, child) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: viewModel.state == ViewState.busy,
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              body: Form(
                key: viewModel.formKey,
                child: Column(
                  children: <Widget>[
                    30.0.heightSizeBox,
                    const AppLogoWidget(),
                    const HeadingWidget(text: "Complete Profile"),
                    5.0.heightSizeBox,
                    const SubHeadingWidget(
                        text: "Enter Your Phone Number and Username"),
                    // 14.0.heightSizeBox,
                    SizedBox(height: 20.h),

                    ///
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: InputTextFormField(
                        autofocus: true,
                        controller: viewModel.userNameCtrl,
                        hintText: "Username",
                        obscureText: false,
                        isCapitalize: false,
                        inputType: TextInputType.text,
                        validator: (val) {
                          return val.toString().trim().length < 3
                              ? "Username must be at least 3 characters"
                              : null;
                        },
                        onChanged: (val) {
                          // model.checkingTextFields();
                          // model.authService.signUpBody.userName = val;
                        },
                      ),
                    ),
                    14.0.heightSizeBox,

                    buildPhoneField(viewModel),
                    Expanded(child: Container()),
                    CustomButton(
                        text: "Continue",
                        onPressed: () {
                          if (viewModel.formKey.currentState!.validate()) {
                            viewModel.formKey.currentState!.save();
                            viewModel.registerPhone();
                          }
                        }),
                    30.0.heightSizeBox,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Padding buildPhoneField(RegisterPhoneViewModel model) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: InputPhoneNumberField(
        controller: model.phoneController,
        // disableLengthCheck: false,
        onCodeChange: (code) =>
            model.authService.signUpBody.countryCode = "+${code.dialCode}",
        onChanged: (phone) {
          ///new without char
          // String outputPhone =
          //     model.excludeNonNumericCharacters(phone.number.toString());

          // ///assign to controller
          // model.phoneController.text = outputPhone;

          // ///move cursor to the end
          // model.phoneController.selection = TextSelection.fromPosition(
          //     TextPosition(offset: model.phoneController.text.length));

          // ///assign number
          // phone.number = outputPhone;
          model.phoneCtrl.text = phone.completeNumber;

          ///obj
          // model.authService.signUpBody.mobile = phone.number;
          // model.authService.signUpBody.completePhone = phone.completeNumber;
        },
      ),
      // IntlPhoneField(
      //   flagsButtonMargin: EdgeInsets.only(left: 5.w),
      //   dropdownIcon: const Icon(Icons.arrow_drop_down, color: kCoralColor),
      //   dropdownTextStyle: TextStyle(fontSize: 16.sp),
      //   cursorColor: kCoralColor,
      //   autofocus: true,
      //   decoration: InputDecoration(
      //     prefixText: " ",
      //     fillColor: kWhiteColor,
      //     hintText: "Phone Number",
      //     hintStyle: TextStyle(color: kGreyTextColor, fontSize: 15.sp),
      //     enabledBorder: outlineBorder,
      //     border: outlineBorder,
      //     focusedBorder: outlineBorder.copyWith(
      //       borderSide: BorderSide(color: kCoralColor, width: 1.w),
      //     ),
      //   ),
      //   onSaved: (phone) {
      //     // model.phoneCtrl.text = phone!.completeNumber;
      //   },
      //   initialCountryCode: model.currentCountryIsoCode,
      //   onChanged: (phone) {
      //     model.phoneCtrl.text = phone.completeNumber;
      //   },
      // ),
    );
  }
}
