import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FeedFilterCheckBox extends StatefulWidget {
  const FeedFilterCheckBox({super.key});
  @override
  State<FeedFilterCheckBox> createState() => _FeedFilterCheckBoxState();
}

class _FeedFilterCheckBoxState extends State<FeedFilterCheckBox> {
  bool checkBoxValue = false;

  @override
  Widget build(BuildContext context) {
    return Checkbox(
      checkColor: Colors.white,
      activeColor:
          Theme.of(context).colorScheme.secondary, //  kMidnightGreenColor,
      tristate: false,
      value: checkBoxValue,
      onChanged: (val) {
        checkBoxValue = val ?? false;
        setState(() {});
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r)),
    );
  }
}
