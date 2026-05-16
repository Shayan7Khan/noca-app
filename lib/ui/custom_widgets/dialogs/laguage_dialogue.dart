import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

class LanguageChangeAlertDialog extends StatelessWidget {
  final String message;

  const LanguageChangeAlertDialog({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('chage_lang'.tr),
      content: Text(message),
      actions: [
        ElevatedButton(
          onPressed: () {
            GoRouter.of(context).pop(true);
          },
          child: Text('yes'.tr),
        ),
        ElevatedButton(
          onPressed: () {
            GoRouter.of(context).pop(false);
          },
          child: Text('no'.tr),
        ),
      ],
    );
  }
}
