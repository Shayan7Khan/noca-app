import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:get/get.dart';

class AuthDialog extends StatelessWidget {
  final String message;
  final String title;
  final dynamic onTap;

  const AuthDialog(
      {super.key,
      required this.title,
      required this.message,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              foregroundColor: kCoralColor, backgroundColor: kWhiteColor),
          onPressed: () {
            if (onTap != null) {
              onTap();
            }
            Navigator.pop(context);
          },
          child: Text('ok'.tr),
        ),
      ],
    );
  }
}
