import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'forget_password_view_model.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ForgotPasswordViewModel(context),
      child: Consumer<ForgotPasswordViewModel>(
        builder: (context, model, _) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: model.state == ViewState.busy,
            child: Scaffold(
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Form(
                    key: model.formKey,
                    child: Column(
                      children: [
                        const AppLogoWidget(),
                        const HeadingWidget(text: kForgotPassword),
                        10.0.heightSizeBox,
                        Text(
                          kForgotDescription.validateNull,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    height: 22.4.toFigmaHeight(14),
                                  ),
                        ),
                        56.0.heightSizeBox,
                        InputPhoneNumberField(
                          controller: model.phoneController,
                          initialCountryCode:
                              model.authService.signUpBody.countryCode,
                          onCodeChange: model.updateCountryCode,
                          onChanged: model.updatePhoneNumber,
                        ),
                        if (model.userNotExist)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 4.h),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "User doesn't exist",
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
                        20.0.heightSizeBox,
                        CustomButton(
                          text: 'Continue',
                          onPressed: model.handleSubmit,
                        ),
                        32.0.heightSizeBox,
                        _buildDivider(context),
                        24.0.heightSizeBox,
                        TextButton(
                          onPressed: () =>
                              GoRouter.of(context).go(AppRoutes.loginPath),
                          child: Text(
                            kBackToLoginText,
                            style: bodyTextStyle1.copyWith(
                              color: kCoralColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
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

  Widget _buildDivider(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: kPlatinumColor, thickness: 2.h)),
        10.0.widthSizeBox,
        const Text('OR'),
        10.0.widthSizeBox,
        Expanded(child: Divider(color: kPlatinumColor, thickness: 2.h)),
      ],
    );
  }
}

class ForgotInputFields extends StatelessWidget {
  const ForgotInputFields({
    super.key,
    required this.model,
    required this.onTap,
    this.hint,
    this.leadingImageUrl,
    this.trailingImageUrl,
    this.title,
    this.subTitle,
    this.validator,
    this.onChanged,
    this.selectedColor,
  });

  final ForgotPasswordViewModel model;
  final String? hint;
  final VoidCallback onTap;
  final String? leadingImageUrl;
  final String? trailingImageUrl;
  final String? title;
  final String? subTitle;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 72.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: selectedColor ?? kCoralColor),
        ),
        child: ListTile(
          leading: Image.asset(
            leadingImageUrl ?? kAppIconImage,
            width: 40.w,
            height: 40.h,
          ),
          title: Text(
            title.validateNull,
            style: bodyTextStyle1.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xff1A202C),
            ),
          ),
          subtitle: subTitle != null
              ? Text(subTitle.validateNull)
              : TextFormField(
                  onTap: onTap,
                  onChanged: onChanged,
                  validator: validator,
                  keyboardType: hint == kEmailText
                      ? TextInputType.emailAddress
                      : TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: hint.validateNull,
                    border: InputBorder.none,
                  ),
                ),
          trailing: trailingImageUrl != null
              ? Image.asset(
                  trailingImageUrl!,
                  width: 50.w,
                  height: 50.h,
                )
              : null,
        ),
      ),
    );
  }
}
