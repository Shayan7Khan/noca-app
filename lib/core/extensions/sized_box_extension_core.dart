import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

extension SizedBoxExtension on double? {
  SizedBox get heightSizeBox => (SizedBox(height: this?.h));
  SizedBox get widthSizeBox => (SizedBox(width: this?.w));
}

// extension translation on String {

//   String get tr => AppLocalization.of(context)?.translate(this);
// }
