import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';

class RequestValidationDialogue extends StatefulWidget {
  const RequestValidationDialogue({
    super.key,
    required this.friendName,
    required this.friendImageUrl,
    required this.note,
    required this.onAccept,
    required this.onReject,
    required this.numberDoesntMatch,
    required this.phoneController,
    this.phoneNumberValidator,
    this.onPhoneNumberChanged,
    this.onCodeChange,
  });

  final String friendName;
  final String friendImageUrl;
  final String note;
  final VoidCallback onReject;
  final bool numberDoesntMatch;
  final TextEditingController phoneController;
  final Future<void> Function(String phoneNumber) onAccept;
  final String? Function(String?)? phoneNumberValidator;
  final void Function(PhoneNumber)? onPhoneNumberChanged;
  final void Function(Country)? onCodeChange;

  @override
  State<RequestValidationDialogue> createState() =>
      _RequestValidationDialogueState();
}

class _RequestValidationDialogueState extends State<RequestValidationDialogue> {
  final _formKey = GlobalKey<FormState>();
  ViewState state = ViewState.idle;

  @override
  void didChangeDependencies() {
    // isPhoneNotMatched = widget.numberDoesntMatch;
    setState(() {});

    super.didChangeDependencies();
  }

  @override
  dispose() {
    super.dispose();
    // isnumberMismatch = false;
  }

  @override
  void initState() {
    super.initState();
    // isnumberMismatch = widget.numberDoesntMatch;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: StatefulBuilder(builder: (context, setstate) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 25.h),
          decoration: BoxDecoration(
              color: kWhiteColor, borderRadius: BorderRadius.circular(8.r)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildHeader(context),
              _buildUserInfo(),
              _buildValidationMessage(context),
              _buildDivider(),
              _buildNoteWidget(context),
              SizedBox(height: 8.h),
              buildDescriptionWidget(context),
              SizedBox(height: 20.h),
              _buildPhoneNumberField(),
              if (isnumberMismatch) ...[
                SizedBox(height: 2.h),
                Text(
                  "The number doesn't match user account",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: const Color(0xffB23932)),
                ),
                SizedBox(height: 16.h),
              ],
              SizedBox(height: 20.h),
              _buildActionButtons(),
            ],
          ),
        );
      }),
    );
  }

  Widget buildDescriptionWidget(BuildContext context) {
    return Wrap(
      children: [
        RichText(
          text: TextSpan(
            children: <TextSpan>[
              TextSpan(
                  text: kPleaseEnterText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kLividColor,
                      fontWeight: FontWeight.w400,
                      fontSize: 14.sp,
                      letterSpacing: -0.2,
                      height: 1.5)),
              TextSpan(
                  text: '${widget.friendName}’s ',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: kLividColor,
                        letterSpacing: -0.2,
                      )),
              TextSpan(
                  text: kMobileNumberToText + kConfirmTheRequest,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kLividColor,
                      fontWeight: FontWeight.w400,
                      fontSize: 14.sp,
                      letterSpacing: -0.2,
                      height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          kRequestValidationText,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontSize: 18.sp,
                color: kSquidInkColor,
                fontWeight: FontWeight.w600,
              ),
        ),
        IconButton(
          onPressed: () => GoRouter.of(context).pop(),
          icon: Icon(Icons.close, size: 24.w),
        ),
      ],
    );
  }

  Widget _buildUserInfo() {
    return Padding(
        padding: EdgeInsets.symmetric(vertical: 30.h),
        child: NetworkImageWidget(
          url: widget.friendImageUrl,
          height: 114.h,
          width: 114.w,
        ));
  }

  Widget _buildValidationMessage(BuildContext context) {
    return Column(
      children: [
        Text(kYouAreAdding, style: headTextStyle1.copyWith(color: kLividColor)),
        Text(
          widget.friendName,
          maxLines: 1,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: kSquidInkColor,
                height: 1.4,
                overflow: TextOverflow.ellipsis,
                fontSize: 20.sp,
              ),
        ),
        Text(kToYourList,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: kLividColor,
                fontWeight: FontWeight.w400,
                fontSize: 14.sp,
                letterSpacing: -0.2,
                height: 1.5)),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: const Divider(
        thickness: 1,
        height: 1,
        color: kSlateGrayColor,
      ),
    );
  }

  Widget _buildNoteWidget(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: <TextSpan>[
          TextSpan(
              text: "Note: ",
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: kLividColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600)),
          TextSpan(
              text: widget.note,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: kLividColor,
                    fontWeight: FontWeight.w400,
                    fontSize: 14.sp,
                    letterSpacing: -0.2,
                    height: 1.5,
                  )),
        ],
      ),
    );
  }

  Widget _buildPhoneNumberField() {
    return InputPhoneNumberField(
      controller: widget.phoneController,
      onChanged: widget.onPhoneNumberChanged,
      onCodeChange: widget.onCodeChange,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        CustomElevatedButton(
          backgroundColor: const Color(0xffE5E7EB),
          icon: kCrossImage,
          iconColor: const Color(0xff42526E),
          fontColor: const Color(0xff7A869A),
          height: 40.h,
          title: kReject,
          width: 120.w,
          includeIcon: true,
          fontSize: 14.sp,
          iconHeight: 14.h,
          iconWidth: 14.w,
          onTap: widget.onReject,
        ),
        CustomElevatedButton(
          backgroundColor: kPrimaryColor,
          icon: kTikImage,
          iconColor: kWhiteColor,
          fontColor: kWhiteColor,
          height: 40.h,
          title: kAcceptText,
          width: 120.w,
          fontSize: 14.sp,
          iconHeight: 14.h,
          iconWidth: 14.w,
          includeIcon: true,
          onTap: () async {
            if (_formKey.currentState!.validate()) {
              setState(() => state = ViewState.busy);
              showDialog(
                  context: context,
                  barrierColor: Colors.black.withValues(alpha: .1),
                  builder: (builder) => const AlertDialog(
                      backgroundColor: kTransparentColor,
                      surfaceTintColor: kTransparentColor,
                      shadowColor: kTransparentColor,
                      content: SpinKitFadingCircle(
                        color: kPrimaryColor,
                        size: 50.0,
                      )));
              await widget.onAccept(widget.phoneController.text);
              GoRouter.of(context).pop();
              setState(() => state = ViewState.idle);
            }
          },
        ),
      ],
    );
  }

  // @override
  // void dispose() {
  //   _phoneController.dispose();
  //   super.dispose();
  // }
}

bool isnumberMismatch = false;
