import 'package:flutter/material.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppLogoWidget extends StatelessWidget {
  const AppLogoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image(
        image: const AssetImage(kNocaLogoImage),
        width: 172.w,
        height: 74.h,
      ),
    );
  }
}
