import 'package:flutter/material.dart';
import 'package:noca/ui/custom_widgets/other/no_internet_widget.dart';

class SectionNoInternetWidget extends StatelessWidget {
  final String sectionName;
  final String? customDescription;

  const SectionNoInternetWidget({
    super.key,
    required this.sectionName,
    this.customDescription,
  });

  @override
  Widget build(BuildContext context) {
    return NoInternetWidget(
      title: "No Internet Connection",
      description: customDescription ??
          "Connect to the internet to see your $sectionName.\nWe'll load them when you're back online.",
      showRetryButton: false,
    );
  }
}
