import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/password_field_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/auth_section/forget_password/new_pass/new_password_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class NewPasswordView extends StatelessWidget {
  const NewPasswordView({super.key, required this.userId});
  final int userId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => NewPasswordViewModel(context),
      child: Consumer<NewPasswordViewModel>(
        builder: (context, viewModel, child) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: viewModel.state == ViewState.busy,
            child: Scaffold(
              resizeToAvoidBottomInset: true,
              backgroundColor: kWhiteColor,
              body: SafeArea(
                child: SingleChildScrollView(
                  child: Form(
                    key: viewModel.formKey,
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height,
                      child: Column(children: <Widget>[
                        ///
                        const AppLogoWidget(),

                        ///
                        const HeadingWidget(text: kNewPassword),

                        ///sub heading
                        Padding(
                            padding: EdgeInsets.only(top: 5.h),
                            child: Text(
                              kCreateNewPassword,
                              textAlign: TextAlign.center,
                              style: headingDescription,
                            )),

                        ///
                        InputFields(model: viewModel),

                        ///
                        Expanded(child: Container()),

                        ///
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 24, right: 24, bottom: 48),
                          child: CustomButton(
                              text: kResetPassword,
                              onPressed: () {
                                if (viewModel.formKey.currentState!
                                    .validate()) {
                                  viewModel.formKey.currentState!.save();
                                  viewModel.requestChangePassword(userId);
                                }
                              }),
                        )
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

// T0d0: Please avoid functional widgets and use class widgets.
// Class widgets are more performant as compared to functional widgets.
// For more details Please have a look on Rem details here: https://stackoverflow.com/a/53234826/6437420
}

class InputFields extends StatelessWidget {
  const InputFields({super.key, required this.model});
  final NewPasswordViewModel model;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 14.0.h, left: 24, right: 24),
      child: Column(
        children: <Widget>[
          InputTextFormField(
            isCapitalize: false,
            inputType: TextInputType.text,
            hintText: kNewPassword,
            obscureText: !model.passwordVisibility,
            validator: (val) {
              if (val.toString().trim().length < 8) {
                return kPasswordValidationMessage;
              } else {
                return null;
              }
            },
            onChanged: (val) {
              model.resetPasswordBody.password = val;
            },
            controller: model.passwordController,
            suffixIcon: InkWell(
              onTap: () =>
                  model.togglePasswordVisibility(PasswordType.password),
              child: Icon(
                model.passwordVisibility
                    ? Icons.visibility_off
                    : Icons.visibility,
                size: 24.h,
                color: kPlatinumColor,
              ),
            ),
          ),
          14.0.heightSizeBox,
          InputTextFormField(
              isCapitalize: false,
              controller: model.confirmPasswordController,
              inputType: TextInputType.text,
              hintText: kConfirmNewPassword,
              obscureText: !model.confirmPasswordVisibility,
              validator: (val) {
                return val != model.resetPasswordBody.password
                    ? kPasswordNotMatchedText
                    : null;
              },
              onChanged: (val) {},
              suffixIcon: InkWell(
                  onTap: () => model
                      .togglePasswordVisibility(PasswordType.confirmPassword),
                  child: Icon(
                      model.confirmPasswordVisibility
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 24.h,
                      color: kPlatinumColor))),
        ],
      ),
    );
  }
}
