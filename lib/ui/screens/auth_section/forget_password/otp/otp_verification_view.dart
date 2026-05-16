import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/auth_section/forget_password/otp/otp_verification_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

// T0d0: OtpVerificationForgot does not give any context of it's functionality.
// Please use the naming so that it's clearly shows it's purpose

//changed class name
class OtpVerificationView extends StatelessWidget {
  const OtpVerificationView({super.key, this.id});
  final int? id;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => OtpVerificationViewModel(context),
      child: Consumer<OtpVerificationViewModel>(
        builder: (context, model, child) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: model.state == ViewState.busy,
            child: Scaffold(
              backgroundColor: kWhiteColor,
              body: SafeArea(
                child: SingleChildScrollView(
                  child: Column(children: [
                    ///
                    const AppLogoWidget(),

                    ///
                    const HeadingWidget(text: kEnterVerificationCodeText),

                    ///
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 46),
                        child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              text: '',
                              children: <TextSpan>[
                                TextSpan(
                                  text: "${kCodeSendTo}phone ",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: kAuroMetalSaurus),
                                ),
                                TextSpan(
                                    text: model.authService.signUpBody
                                            .completePhone ??
                                        "",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                            height: 1.66,
                                            color: kSpaceCadetColor))
                              ],
                            ))),

                    20.0.heightSizeBox,

                    ///field otp
                    Pinput(
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: defaultPinTheme
                          .copyWith(
                              textStyle: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 22.sp,
                                  color: kAtomicTangerineColor))
                          .copyDecorationWith(
                            border: Border.all(color: kAtomicTangerineColor),
                          ),
                      submittedPinTheme: defaultPinTheme.copyWith(
                        decoration: defaultPinTheme.decoration!.copyWith(
                          color: kDimWhiteColor,
                        ),
                      ),
                      pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                      showCursor: false,
                      onChanged: (pin) {
                        model.otpCode = pin;
                      },
                      onCompleted: (pin) {
                        model.otpCode = pin;
                      },
                    ),
                    if (model.invalidOtp) ...[
                      4.0.heightSizeBox,
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 80.w),
                          child: Text(
                            "Invalid OTP code",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: const Color(0xffB23932),
                                  height: 25.sp / 14.sp,
                                ),
                          ),
                        ),
                      ),
                    ],

                    16.0.heightSizeBox,

                    ///test resend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            if (model.counter == 0) {
                              model.resetCounter();
                              model.resendOtp();
                            }
                          },
                          child: Text(
                            'Resend code ',
                            style: bodyTextStyle1.copyWith(
                                decoration: model.counter != 0
                                    ? TextDecoration.none
                                    : TextDecoration.underline,
                                fontWeight: FontWeight.w700,
                                color: model.counter == 0
                                    ? kCoralColor
                                    : kBlackColor),
                          ),
                        ),
                        Text(
                          '00:${model.counter}',
                          style: bodyTextStyle1.copyWith(
                              color: kCoralColor, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),

                    19.0.heightSizeBox,

                    ///button
                    Center(
                      child: CustomButton(
                          text: kVerify,
                          onPressed: () {
                            model.verifyOtp(id.toString());
                          }),
                    ),

                    24.0.heightSizeBox,

                    ///or
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Row(
                        children: [
                          Container(
                              height: 2.h,
                              width: 145.w,
                              decoration:
                                  const BoxDecoration(color: kPlatinumColor)),
                          10.0.widthSizeBox,
                          const Text('Or'),
                          10.0.widthSizeBox,
                          Container(
                            height: 2.h,
                            width: 145.w,
                            decoration:
                                const BoxDecoration(color: kPlatinumColor),
                          ),
                        ],
                      ),
                    ),

                    10.0.heightSizeBox,

                    ///back text
                    TextButton(
                      onPressed: () {
                        GoRouter.of(context).go(AppRoutes.forgetPassPath);
                        // Get.offAll(const ForgotPasswordView());
                      },
                      child: Text(
                        "Change Phone",
                        style: bodyTextStyle1.copyWith(
                            color: kCoralColor, fontWeight: FontWeight.w700),
                      ),
                    )

                    ///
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
