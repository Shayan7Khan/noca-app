import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/theme/themes.dart';

class CommonUi extends StatelessWidget {
  const CommonUi(
      {super.key,
      required this.child,
      this.isIncludeFloatingButton = false,
      this.floatingActionButton,
      this.resizeToAvoidBottomInset = false,
      this.isBottomSheet = false,
      this.bottomSheet,
      this.uiOverlayStyle});
  final Widget child;
  final bool isIncludeFloatingButton;
  final Widget? floatingActionButton;
  final SystemUiOverlayStyle? uiOverlayStyle;
  final bool resizeToAvoidBottomInset;
  final bool isBottomSheet;
  final Widget? bottomSheet;
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: uiOverlayStyle != null
            ? uiOverlayStyle!
            : AppThemes()
                .commonUi(context)
                .copyWith(systemNavigationBarColor: kBlackColor),
        child: SafeArea(
            child: Scaffold(
          bottomSheet: isBottomSheet ? bottomSheet : null,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          floatingActionButton:
              isIncludeFloatingButton ? floatingActionButton : null,
          body: child,
        )));
  }
}
