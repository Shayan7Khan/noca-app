import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';

class UpdateView extends StatefulWidget {
  const UpdateView({
    super.key,
    required this.onUpdate,
    required this.onCancel,
  });

  final void Function() onUpdate;
  final Future<bool> Function() onCancel; // Make `onCancel` async

  @override
  // ignore: library_private_types_in_public_api
  _UpdateViewState createState() => _UpdateViewState();
}

class _UpdateViewState extends State<UpdateView> {
  bool _isCancelLoading = false; // Track button loading state

  Future<void> _handleCancel() async {
    setState(() {
      _isCancelLoading = true; // Show loading indicator
    });

    bool shouldClose = await widget.onCancel(); // Wait for the action

    if (shouldClose && mounted) {
      GoRouter.of(context).pop(true); // Close dialog
    }

    setState(() {
      _isCancelLoading = false; // Hide loading after completion
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: SizedBox(height: 150.h)),
            Padding(
                padding: EdgeInsets.symmetric(horizontal: 66.w),
                child: Image.asset(kLaunchImage)),
            32.0.heightSizeBox,
            Text(
              "Time to Update!",
              textAlign: TextAlign.center,
              style: bodyTextStyle.copyWith(
                color: Color(0xff1F2937),
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            12.0.heightSizeBox,
            Text(
              "Discover new features and enhancements designed to make your experience even better. Update now for a smoother and more enjoyable journey!",
              textAlign: TextAlign.center,
              style: bodyTextStyle.copyWith(
                color: Color(0xFF4B5563),
                fontSize: 13.sp,
                height: 18.2 / 13,
                letterSpacing: 0.02 * 13,
                fontWeight: FontWeight.w400,
              ),
            ),
            16.0.heightSizeBox,
            CustomButton(
              text: "Update App",
              onPressed: widget.onUpdate,
              maximumSize: Size(327.w, 52.h),
            ),
            10.0.verticalSpace,
            CustomButton(
              text: _isCancelLoading ? "Please wait..." : "Not Now",
              bgColor: const Color(0xffE5E7EB),
              isGradientAdded: false,
              textColor: const Color(0xff898B90),
              maximumSize: Size(327.w, 52.h),
              onPressed: _isCancelLoading
                  ? null
                  : _handleCancel, // Disable when loading
            ),
            140.0.heightSizeBox,
          ],
        ),
      ),
    );
  }
}
