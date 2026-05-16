import 'package:flutter/material.dart';
import 'package:get/utils.dart';

class RequestSuccessDialog extends StatelessWidget {
  final String successMsg;

  const RequestSuccessDialog({super.key, required this.successMsg});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('requestSuccessTitle'.tr),
      content: Text(successMsg),
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text('ok'.tr),
        ),
      ],
    );
  }
}
