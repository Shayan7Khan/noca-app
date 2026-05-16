import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';

class NetworkErrorDialog extends StatelessWidget {
  const NetworkErrorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('network_error_title'.tr),
      content: Text('network_error_content'.tr),
    );
  }
}
