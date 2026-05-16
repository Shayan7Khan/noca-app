import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';

class AuthUi extends StatelessWidget {
  const AuthUi({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(scaffoldBackgroundColor: kWhiteColor),
      child: child,
    );
  }
}
