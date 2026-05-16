import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/auth_section/sign_up/widgets/progress_indicator.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Widgets
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/sub_heading.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/buttons/link_button.dart';

// Constants and Extensions
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';

// View Models
import 'package:noca/ui/screens/auth_section/sign_up/otp/otp_view_model.dart';

class VerifySignupOtp extends StatelessWidget {
  const VerifySignupOtp(
      {super.key,
      this.isPhoneUpdate = false,
      this.phone,
      this.id,
      this.phoneId});

  final bool isPhoneUpdate;
  final String? phone;
  final int? id;
  final int? phoneId;

  @override
  Widget build(BuildContext context) {
    // print(phoneId);
    return ChangeNotifierProvider<OtpViewModel>(
      create: (_) => OtpViewModel(phone, id, isPhoneUpdate, phoneId, context),
      child: Consumer<OtpViewModel>(
        builder: (context, model, child) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: model.state == ViewState.busy,
            child: Scaffold(
              body: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const AppLogoWidget(),
                      const HeadingWidget(text: kVerifyYourCellNo),
                      const SubHeadingWidget(text: kEnterCode),
                      if (!isPhoneUpdate)
                        const SignUpStepWidget(stepNumber: 2, fillPercent: 0.5),
                      _buildOtpField(model, context),
                      _buildResetCode(model, context),
                      _buildVerifyButton(model),
                      30.0.heightSizeBox,
                      _buildBackToLoginButton(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackToLoginButton(BuildContext context) {
    return Center(
      child: LinkButton(
        text: "Back to Login",
        onPressed: () => GoRouter.of(context).push(AppRoutes.loginPath),
        // Get.to(() => LoginView()),
        textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: kCoralColor,
            ),
      ),
    );
  }

  Widget _buildResetCode(OtpViewModel model, BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 17.h, left: 121.w),
      child: Row(
        children: [
          InkWell(
            onTap: model.time != 0 ? null : () => model.resendOtp(),
            child: Text(
              'Resend code: ',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    decoration: model.time != 0
                        ? TextDecoration.none
                        : TextDecoration.underline,
                    fontWeight: FontWeight.w700,
                    color: model.time == 0 ? kCoralColor : kBlackColor,
                  ),
            ),
          ),
          Text(
            model.time == 0 ? '00:${model.time}0' : '00:${model.time}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kCoralColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyButton(OtpViewModel model) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 19.h, 24.w, 0),
      child: CustomButton(
        text: kVerify,
        onPressed: () => model.verifyOtp(),
      ),
    );
  }

  Widget _buildOtpField(OtpViewModel model, BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: Column(
        children: [
          Pinput(
            focusNode: model.focusNode,
            defaultPinTheme: defaultPinTheme,
            focusedPinTheme: PinTheme(
              width: 52.w,
              height: 52.h,
              textStyle: Theme.of(context).textTheme.headlineSmall,
              decoration: BoxDecoration(
                color: kWhiteSmokeColor,
                border: Border.all(color: kCoralColor),
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            submittedPinTheme: defaultPinTheme.copyWith(
              decoration: defaultPinTheme.decoration?.copyWith(
                color: kWhiteSmokeColor,
              ),
            ),
            pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
            showCursor: false,
            controller: model.otpController,
            onChanged: (pin) => model.onPinChanged(pin),
          ),
          if (model.invalidOtp) ...[
            4.0.heightSizeBox,
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 80.w),
                child: Text(
                  "Invalid OTP code",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xffB23932),
                        height: 25.sp / 14.sp,
                      ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
