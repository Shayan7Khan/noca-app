import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';

// Generic dialog that works with both FriendsUserDataModel and TargetUser
// and both FriendsProfileViewModel and EventPreviewViewModel

class FriendRequestDialog extends StatefulWidget {
  const FriendRequestDialog({
    super.key,
    required this.userData,
    required this.viewModel,
    this.mutualFriendsCount,
  });
  final dynamic userData; // Can be FriendsUserDataModel or TargetUser
  final dynamic viewModel;
  // Can be FriendsProfileViewModel or EventPreviewViewModel
  final int? mutualFriendsCount;
  // Optional for cases where we don't have mutual friends info

  @override
  State<FriendRequestDialog> createState() => _FriendRequestDialogState();
}

class _FriendRequestDialogState extends State<FriendRequestDialog> {
  final _formKey = GlobalKey<FormState>();

  final OutlineInputBorder outlineBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10.r),
    borderSide: const BorderSide(color: kPlatinumColor, width: 1),
  );

  ViewState state = ViewState.idle;

  @override
  Widget build(BuildContext context) {
    return CustomProgressIndicator(
        isLoading: state == ViewState.busy,
        child: Padding(
          padding: EdgeInsets.only(left: 20.h, top: 94.h, right: 20.w),
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: kTransparentColor,
            body: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Container(
                  padding: EdgeInsets.all(30.h),
                  decoration: BoxDecoration(
                      color: kWhiteColor,
                      borderRadius: BorderRadius.circular(8.r)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderWidget(context),
                      Padding(
                        padding: EdgeInsets.only(top: 17.h),
                        child: Text(
                          kSendRequestTo,
                          style: headTextStyle1.copyWith(color: kLividColor),
                        ),
                      ),
                      10.0.heightSizeBox,
                      _buildUserInfoWidget(),
                      _buildDivider(),
                      _buildDescriptionTextWidget(),
                      15.0.heightSizeBox,
                      _buildPhoneFieldWidget(),
                      if (_hasProperty(widget.viewModel, 'numberDoesntMatch') &&
                          _getProperty(widget.viewModel, 'numberDoesntMatch') ==
                              true) ...[
                        SizedBox(height: 2.h),
                        Text(
                          _getProperty(widget.viewModel, 'addFriendResponse')
                                  ?.error ??
                              "",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: const Color(0xffB23932)),
                        ),
                        SizedBox(height: 20.h),
                      ],
                      _buildDivider(),
                      _buildNoteFieldWidget(context),
                      _buildDivider(),
                      4.0.heightSizeBox,
                      _buildRequestButton()
                    ],
                  ),
                ),
              ),
            ),
          ),
        ));
  }

  Widget _buildHeaderWidget(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          kFriendRequestText,
          style: bodyTextStyle.copyWith(fontSize: 18.sp, color: kSquidInkColor),
        ),
        InkWell(
            onTap: () => GoRouter.of(context).pop(),
            child: Image(
              image: const AssetImage(kCrossImage),
              width: 24.w,
              height: 24.h,
            )),
      ],
    );
  }

  Widget _buildUserInfoWidget() {
    return Container(
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.all(8.h),
      decoration: BoxDecoration(
          color: kCyanBlueColor, borderRadius: BorderRadius.circular(5.r)),
      child: Row(children: [
        widget.userData.imageUrl != null
            ? NetworkImageWidget(
                url: widget.userData.imageUrl!,
                height: 48.h,
                width: 48.w,
              )
            : DefaultImageContainer(
                height: 48.h,
                width: 48.w,
                iconSize: 32.h,
              ),
        SizedBox(width: 16.w),
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.userData?.firstName ?? ""} ${widget.userData?.lastName ?? ""}',
              maxLines: 1,
              style: bodyTextStyle1.copyWith(
                color: kSquidInkColor,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              widget.mutualFriendsCount != null
                  ? "${widget.mutualFriendsCount} Mutual Friends"
                  : "Event Attendee",
              style: bodyTextStyle1.copyWith(
                  color: kSquidInkColor, fontSize: 12.sp),
            ),
          ],
        )
      ]),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 25.h),
      child: Divider(
        thickness: 1,
        height: 1,
        color: kSlateGrayColor.withValues(alpha: 0.3),
      ),
    );
  }

  Widget _buildRequestButton() {
    return Center(
      child: CustomElevatedButton(
        backgroundColor: kPrimaryColor,
        icon: kNullText,
        iconColor: kWhiteColor,
        fontColor: kWhiteColor,
        includeIcon: false,
        height: 40.h,
        title: kSentReq,
        width: 241.w,
        fontSize: 14.sp,
        iconHeight: 0,
        iconWidth: 0.w,
        onTap: () async {
          if (_formKey.currentState!.validate()) {
            _formKey.currentState!.save();
            setState(() {
              state = ViewState.busy;
            });
            await widget.viewModel.addFriend(widget.userData.id.toString());
            setState(() {
              state = ViewState.idle;
            });
          }
        },
      ),
    );
  }

  Widget _buildNoteFieldWidget(BuildContext context) {
    return Row(
      children: [
        Image(image: const AssetImage(kEditImage), width: 12.w, height: 12.h),
        17.0.widthSizeBox,
        Expanded(
          child: TextFormField(
            onChanged: (val) =>
                _getProperty(widget.viewModel, 'addFriendBody').note = val,
            scrollPadding: EdgeInsets.zero,
            decoration: InputDecoration(
              hintText: 'Add a note for ${widget.userData.firstName}',
              hintStyle:
                  Theme.of(context).inputDecorationTheme.hintStyle?.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: kTransparentColor,
                      ),
              border: _inputBorder(context).border,
              enabledBorder: _inputBorder(context).border,
              focusedBorder: _inputBorder(context).border,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneFieldWidget() {
    return InputPhoneNumberField(
      controller: _getProperty(widget.viewModel, 'phoneCtrl'),
      onCodeChange: (code) {
        _getProperty(widget.viewModel, 'addFriendBody').code =
            "+${code.dialCode}";
      },
      onChanged: (phone) {
        String outputString =
            _excludeNonNumericCharacters(phone.number.toString());

        ///assign to controller
        _getProperty(widget.viewModel, 'phoneCtrl').text = outputString;

        // Try to log if available
        try {
          if (widget.viewModel.log != null) {
            widget.viewModel.log.d(outputString);
          }
        } catch (e) {
          // Log not available, skip
        }

        ///phone number is updated
        phone.number = outputString;

        ///
        _getProperty(widget.viewModel, 'addFriendBody').code =
            phone.countryCode;
        _getProperty(widget.viewModel, 'addFriendBody').phone = phone.number;

        ///move cursor to the end
        _getProperty(widget.viewModel, 'phoneCtrl').selection =
            TextSelection.fromPosition(TextPosition(
                offset:
                    _getProperty(widget.viewModel, 'phoneCtrl').text.length));
      },
    );
  }

  Widget _buildDescriptionTextWidget() {
    return RichText(
      text: TextSpan(
        text: kPleaseEnterText,
        style: headTextStyle1.copyWith(color: kLividColor),
        children: <TextSpan>[
          TextSpan(
              text: '${widget.userData?.firstName?.trim()}’s ',
              style: headTextStyle1.copyWith(
                  color: kLividColor, fontWeight: FontWeight.w700)),
          TextSpan(
              text: "mobile number",
              style: headTextStyle1.copyWith(color: kLividColor)),
          TextSpan(
              text: kSendRequestText,
              style: headTextStyle1.copyWith(color: kLividColor)),
        ],
      ),
    );
  }

  String _excludeNonNumericCharacters(String inputString) {
    String outputString = "";
    for (int i = 0; i < inputString.length; i++) {
      if (_isNumeric(inputString[i])) {
        outputString += inputString[i];
      }
    }
    return outputString;
  }

  // Helper methods to safely access properties on dynamic viewModel
  bool _hasProperty(dynamic obj, String propertyName) {
    try {
      switch (propertyName) {
        case 'numberDoesntMatch':
          return obj.numberDoesntMatch != null;
        case 'addFriendResponse':
          return obj.addFriendResponse != null;
        case 'addFriendBody':
          return obj.addFriendBody != null;
        case 'phoneCtrl':
          return obj.phoneCtrl != null;
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }

  dynamic _getProperty(dynamic obj, String propertyName) {
    try {
      switch (propertyName) {
        case 'numberDoesntMatch':
          return obj.numberDoesntMatch;
        case 'addFriendResponse':
          return obj.addFriendResponse;
        case 'addFriendBody':
          return obj.addFriendBody;
        case 'phoneCtrl':
          return obj.phoneCtrl;
        default:
          return null;
      }
    } catch (e) {
      return null;
    }
  }

  bool _isNumeric(String? s) {
    if (s == null) {
      return false;
    }
    return double.tryParse(s) != null;
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(border: InputBorder.none);

  @override
  dispose() {
    try {
      if (_hasProperty(widget.viewModel, 'numberDoesntMatch')) {
        widget.viewModel.numberDoesntMatch = false;
      }
      if (_hasProperty(widget.viewModel, 'addFriendBody')) {
        _getProperty(widget.viewModel, 'addFriendBody').code = null;
        _getProperty(widget.viewModel, 'addFriendBody').phone = null;
      }
      if (_hasProperty(widget.viewModel, 'phoneCtrl')) {
        _getProperty(widget.viewModel, 'phoneCtrl').text = '';
      }
    } catch (e) {
      // Some properties might not exist, skip
    }
    super.dispose();
  }
}
