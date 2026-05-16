import 'package:flutter/material.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/feed_filter_view_model.dart';

class FilterBySuggestions extends StatelessWidget {
  const FilterBySuggestions({
    super.key,
    required this.viewModel,
  });
  final FeedFilterViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "No Suggestions yet",
        style: bodyTextStyle.copyWith(
          color: kNileBlueColor,
        ),
      ),
    );
  }
}
