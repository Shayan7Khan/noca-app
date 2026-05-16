import 'package:flutter/material.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';

showAuthDialog(String title, String error, context, {dynamic onTap}) {
  showDialog(
      context: context,
      builder: (context) =>
          AuthDialog(title: title, message: error, onTap: onTap));
}
