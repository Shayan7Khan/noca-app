import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/sub_heading.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/screens/auth_section/login/login_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    print('🔍 LoginView - initState called');
    super.initState();
  }

  @override
  void dispose() {
    print('🔍 LoginView - dispose called');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(context),
      child: Consumer<LoginViewModel>(
        builder: (_, viewModel, __) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: viewModel.state == ViewState.busy,
            child: Scaffold(
              resizeToAvoidBottomInset: true,
              body: SafeArea(
                bottom: false,
                child: Form(
                  key: _formKey,
                  child: ListView(children: [
                    Padding(
                      padding: EdgeInsets.only(
                        left: 20.w,
                        right: 20.w,
                        bottom: 20.h,
                      ),
                      child: Column(
                        children: [
                          const AppLogoWidget(),
                          const HeadingWidget(text: kWelcomeBackText),
                          const SubHeadingWidget(text: kSingInWithMobileNumber),
                          24.0.heightSizeBox,
                          if (viewModel.errorMessage.isNotEmpty)
                            ErrorMessage(errorMessage: viewModel.errorMessage),
                          16.0.heightSizeBox,
                          InputFields(model: viewModel),
                          ForgotPasswordText(),
                          20.0.heightSizeBox,
                          CustomButton(
                            text: kSignIn,
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                _formKey.currentState?.save();
                                viewModel.requestLogin();
                              }
                            },
                          ),
                          15.0.heightSizeBox,
                          SignUpText(),
                          80.0.heightSizeBox,
                          // Spacer(),
                          const DividerWithText(text: kOrSignInWith),
                          20.0.heightSizeBox,
                          SocialButtons(viewModel: viewModel),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ErrorMessage extends StatelessWidget {
  final String errorMessage;
  const ErrorMessage({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Text(
      errorMessage,
      textAlign: TextAlign.center,
      style: Theme.of(context)
          .textTheme
          .bodyMedium!
          .copyWith(color: kVentageColor),
    );
  }
}

class InputFields extends StatelessWidget {
  const InputFields({super.key, required this.model});

  final LoginViewModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InputPhoneNumberField(
          controller: model.phoneController,
          onCodeChange: (code) =>
              model.authService.signUpBody.countryCode = "+${code.dialCode}",
          onChanged: (phone) {
            String outputPhone =
                model.excludeNonNumericCharacters(phone.number.toString());
            model.phoneController.text = outputPhone;
            model.phoneController.selection = TextSelection.fromPosition(
              TextPosition(offset: model.phoneController.text.length),
            );
            model.authService.signUpBody.mobile = phone.number;
            model.authService.signUpBody.completePhone = phone.completeNumber;
          },
        ),
        16.0.heightSizeBox,
        InputTextFormField(
          focusNode: model.passwordFocusNode,
          controller: model.passwordController,
          validator: (val) =>
              val!.trim().length < 8 ? kPasswordValidationMessage : null,
          onChanged: (val) => model.authService.signUpBody.password = val,
          hintText: kPasswordText,
          obscureText: model.passwordVisibility,
          suffixIcon: InkWell(
            onTap: model.togglePasswordVisibility,
            child: Icon(
              Icons.remove_red_eye,
              size: 18.h,
              color: model.passwordVisibility ? kBlackColor : kPlatinumColor,
            ),
          ),
        ),
      ],
    );
  }
}

class ForgotPasswordText extends StatelessWidget {
  const ForgotPasswordText({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: () => GoRouter.of(context).push(AppRoutes.forgetPassPath),
        child: Text(
          "Forgot Password?",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kCaribbeanCurrentColor,
                fontWeight: FontWeight.w500,
                letterSpacing: -.2,
                decoration: TextDecoration.underline,
                decorationColor: kCaribbeanCurrentColor,
              ),
        ),
      ),
    );
  }
}

class SignUpText extends StatelessWidget {
  const SignUpText({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: kDoNotHaveAccount,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: kSquidInkColor),
        children: [
          TextSpan(
            text: kSignUp,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kCaribbeanCurrentColor,
                  decoration: TextDecoration.underline,
                  decorationColor: kCaribbeanCurrentColor,
                ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => GoRouter.of(context).push(AppRoutes.signupPath),
          ),
        ],
      ),
    );
  }
}

class DividerWithText extends StatelessWidget {
  final String text;
  const DividerWithText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(color: kSquidInkColor),
    );
  }
}

class SocialButtons extends StatelessWidget {
  final LoginViewModel viewModel;
  const SocialButtons({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (Platform.isIOS)
          SocialAuthButton(
            image: kAppleImage,
            title: kContinueWithAppleId,
            color: kBlackColor,
            onPressed: viewModel.loginWithApple,
          ),
        if (Platform.isIOS) 16.0.heightSizeBox,
        SocialAuthButton(
          image: kGoogleImage,
          title: kContinueWithGoogleId,
          color: kDarkCoralColor,
          onPressed: viewModel.loginWithGoogle,
        ),
      ],
    );
  }
}

class SocialAuthButton extends StatelessWidget {
  final String title;
  final String image;
  final Color color;
  final VoidCallback onPressed;

  const SocialAuthButton({
    super.key,
    required this.title,
    required this.image,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        maximumSize: Size(335.w, 54.h),
        minimumSize: Size(335.w, 54.h),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(image, width: 21.w, height: 21.h),
          10.0.widthSizeBox,
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
