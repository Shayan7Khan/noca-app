import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/enums/password_field_type.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/sub_heading.dart';
import 'package:noca/ui/screens/auth_section/sign_up/sign_up/sign_up_view_model.dart';
import 'package:noca/ui/screens/auth_section/sign_up/widgets/progress_indicator.dart';
import 'package:provider/provider.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SignUpViewModel(context),
      child: Consumer<SignUpViewModel>(
        builder: (context, viewModel, child) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: viewModel.state == ViewState.busy,
            child: Scaffold(
              resizeToAvoidBottomInset: true,
              body: SafeArea(
                child: Form(
                  key: viewModel.formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const AppLogoWidget(),
                        const HeadingWidget(text: 'Create an Account'),
                        const SubHeadingWidget(
                            text: 'Sign up for a Noca account'),
                        SignUpStepWidget(
                            stepNumber: 1,
                            fillPercent: viewModel.allFieldsChecked ? 0.25 : 0),
                        const SignupInputFields(),
                        8.0.heightSizeBox,
                        _buildCheckBox(viewModel, context),
                        10.0.heightSizeBox,
                        _buildSignUpButton(viewModel, context),
                        15.0.heightSizeBox,
                        _buildAlreadyHaveAccountWidget(context),
                      ],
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

  Widget _buildCheckBox(SignUpViewModel viewModel, BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: GestureDetector(
        onTap: () {
          viewModel.onCheckBoxChanged(!viewModel.checkBoxValue);
        },
        child: Row(
          children: [
            Checkbox(
              activeColor: kCoralColor,
              overlayColor: WidgetStatePropertyAll(kCyanBlue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.r),
              ),
              value: viewModel.checkBoxValue,
              onChanged: viewModel.onCheckBoxChanged,
            ),
            Expanded(
              child: Text(
                'Agree to receive messages from NOCA',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                      height: 1.3,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignUpButton(SignUpViewModel viewModel, BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: CustomButton(
        text: 'Sign Up',
        onPressed: () {
          if (viewModel.formKey.currentState!.validate()) {
            viewModel.formKey.currentState!.save();
            if (viewModel.checkBoxValue) {
              viewModel.requestSignUp();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: kCoralColor,
                  content: Text(
                    'Please agree to receive messages from NOCA.',
                  ),
                  duration: Duration(seconds: 3),
                ),
              );
            }
          }
        },
      ),
    );
  }

  Widget _buildAlreadyHaveAccountWidget(BuildContext context) {
    return AlreadyHaveAccountWidget(
      firstText: 'Already have an account? ',
      secondText: 'Sign In',
      firstTextColor: kSquidInkColor,
      secondaryTextColor: kCaribbeanCurrentColor,
      isUnderline: true,
      onTap: () => GoRouter.of(context).push(AppRoutes.loginPath),
    );
  }
}

class AlreadyHaveAccountWidget extends StatelessWidget {
  const AlreadyHaveAccountWidget(
      {super.key,
      required this.firstTextColor,
      this.onTap,
      required this.secondText,
      required this.isUnderline,
      required this.firstText,
      required this.secondaryTextColor});
  final String secondText, firstText;
  final Color firstTextColor, secondaryTextColor;
  final dynamic onTap;
  final bool isUnderline;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: firstText,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              letterSpacing: -0.2,
              color: firstTextColor,
              height: 18.0.toFigmaHeight(14),
            ),
        children: <TextSpan>[
          TextSpan(
            recognizer: TapGestureRecognizer()..onTap = onTap,
            text: secondText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kCaribbeanCurrentColor,
                height: 18 / 14,
                decoration: isUnderline
                    ? TextDecoration.underline
                    : TextDecoration.none),
          )
        ],
      ),
    );
  }
}

class SignupInputFields extends StatelessWidget {
  const SignupInputFields({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SignUpViewModel>(
      builder: (context, model, child) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w).copyWith(top: 33.h),
        child: Column(
          children: [
            _buildInputField(
              model: model,
              controller: model.firstNameCtrl,
              hintText: 'First Name',
              validatorMessage: kFirstNameValidationMessage,
              onChanged: (val) =>
                  model.authService.signUpBody.firstName = val.trim(),
            ),
            _buildInputField(
              model: model,
              controller: model.lastNameCtrl,
              hintText: 'Last Name',
              validatorMessage: kLastNameValidationMessage,
              onChanged: (val) => model.authService.signUpBody.lastName = val,
            ),
            _buildInputField(
              model: model,
              controller: model.userNameCtrl,
              hintText: 'Username',
              validatorMessage: 'Username must be at least 3 characters',
              onChanged: (val) => model.authService.signUpBody.userName = val,
            ),
            _buildInputField(
              model: model,
              controller: model.emailCtrl,
              hintText: 'Email',
              isCapitalize: false,
              validator: (val) => !val.toString().trim().isEmail
                  ? kEmailValidationMessage
                  : null,
              onChanged: (val) {
                if (model.formKey.currentState != null) {
                  model.formKey.currentState!.validate();
                }
                model.notifyListeners();
                model.authService.signUpBody.email = val;
              },
              validatorMessage: 'Please enter a valid email',
            ),
            InputPhoneNumberField(
              controller: model.mobileCtrl,
              onCodeChange: (code) {
                model.authService.signUpBody.countryCode = "+${code.dialCode}";
              },
              onChanged: (phone) {
                model.authService.signUpBody.mobile = phone.number;
                model.authService.signUpBody.completePhone =
                    phone.completeNumber;
              },
            ),
            SizedBox(height: 14.h),
            _buildPasswordInput(
              model: model,
              controller: model.passwordCtrl,
              hintText: 'Password',
              isPasswordVisible: model.isPasswordTextVisible,
              toggleVisibility: () =>
                  model.togglePasswordVisibility(PasswordType.password),
              onChanged: (val) {
                model.authService.signUpBody.password = val;
              },
              validatorMessage: kPasswordValidationMessage,
            ),
            _buildPasswordInput(
              model: model,
              controller: model.confirmPassCtrl,
              hintText: 'Confirm Password',
              isPasswordVisible: model.isConfirmPassTextVisible,
              toggleVisibility: () =>
                  model.togglePasswordVisibility(PasswordType.confirmPassword),
              validator: (val) => val.toString().trim() !=
                      model.authService.signUpBody.password.toString().trim()
                  ? kConfirmPasswordValidationMessage
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required String validatorMessage,
    Function(String)? onChanged,
    Function(String)? validator,
    bool isCapitalize = true,
    SignUpViewModel? model,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: InputTextFormField(
        controller: controller,
        hintText: hintText,
        isCapitalize: isCapitalize,
        validator: (val) =>
            (val.toString().trim().length < 3) ? validatorMessage : null,
        inputFormatters: [NoMultipleSpacesFormatter()],
        onChanged: (val) {
          val = val.replaceAll(RegExp(r'\s{2,}'), ' ');
          onChanged!(val);

          if (model?.formKey.currentState != null) {
            model?.formKey.currentState!.validate();
          }
          model?.notifyListeners();
        },
        obscureText: false,
      ),
    );
  }

  Widget _buildPasswordInput({
    required SignUpViewModel model,
    required TextEditingController controller,
    required String hintText,
    required bool isPasswordVisible,
    required VoidCallback toggleVisibility,
    String? validatorMessage,
    Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: InputTextFormField(
        controller: controller,
        hintText: hintText,
        obscureText: isPasswordVisible,
        onChanged: (val) {
          val = val.replaceAll(RegExp(r'\s{2,}'), ' ');
          onChanged!(val);
          // Clear the error dynamically
          if (model.formKey.currentState != null) {
            model.formKey.currentState!.validate();
          }
          model.notifyListeners();
        },
        validator: validator ??
            (String? val) =>
                (val.toString().trim().length < 8) ? validatorMessage : null,
        suffixIcon: InkWell(
          onTap: toggleVisibility,
          child: Icon(
            Icons.remove_red_eye,
            size: 18.h,
            color: isPasswordVisible ? kBlackColor : kPlatinumColor,
          ),
        ),
      ),
    );
  }
}

class NoMultipleSpacesFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Replace multiple spaces with a single space
    String newText = newValue.text.replaceAll(RegExp(r'\s{2,}'), ' ');

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
