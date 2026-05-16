import 'package:blurry_modal_progress_hud/blurry_modal_progress_hud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:noca/core/constants/colors.dart';

class CustomProgressIndicator extends StatelessWidget {
  const CustomProgressIndicator(
      {super.key, required this.isLoading, required this.child, this.bgColor});
  final bool isLoading;
  final Widget child;
  final Color? bgColor;
  @override
  Widget build(BuildContext context) {
    return BlurryModalProgressHUD(
      inAsyncCall: isLoading,
      blurEffectIntensity: 0,
      progressIndicator:
          const SpinKitFadingCircle(color: kPrimaryColor, size: 60),
      dismissible: false,
      opacity: 1,
      color: bgColor ?? kNileBlueColor.withValues(alpha: 0.1),
      child: child,
    );
  }
}
