import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/screens/location_search_bottom_sheet.dart/location_search_bottom.dart';
import 'package:noca/ui/custom_widgets/other/search_bar.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/feed_filter_screen.dart';

class FeedSearchBar extends StatelessWidget {
  final FeedViewModel viewModel;

  const FeedSearchBar({Key? key, required this.viewModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding:
      //     EdgeInsets.only(left: 15.w, top: 45.h, bottom: 14.h, right: 15.w),
      decoration: const BoxDecoration(color: kWhiteColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // _buildSearchRow(context),
          CustomSearchBar(
            includeFilter: true,
            filterIconColor: viewModel.isFilterApplied() ? kCoralColor : null,
            onFilterTap: () {
              showModalBottomSheet(
                context: context,
                enableDrag: true,
                isScrollControlled: true,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25.r)),
                ),
                builder: (context) {
                  return FeedFilterScreen(feedViewModel: viewModel);
                },
              );
            },
          ),
          // if (viewModel.searchLocationText != null) ...[
          Padding(
            padding: EdgeInsets.only(left: 15.w, bottom: 14.h, right: 15.w),
            child: _buildLocationText(context),
          ),
          // ]
        ],
      ),
    );
  }

  Widget _buildLocationText(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: "You are viewing content for ",
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kNileBlueColor,
            ),
        children: [
          ///
          TextSpan(
            recognizer: TapGestureRecognizer()
              ..onTap = () => _showLocationSearchBottomSheet(context),
            text: '"${viewModel.searchLocationText ?? "Global view"}"',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kCoralColor,
                ),
          ),
          // Add the arrow icon as part of the text
          WidgetSpan(
            child: InkWell(
              onTap: () {
                _showLocationSearchBottomSheet(context);
              },
              child: Icon(
                Icons.keyboard_arrow_down_outlined,
                color: kPrimaryColor,
                size: 16, // Adjust size if needed
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLocationSearchBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      enableDrag: true,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      builder: (context) => LocationSearchBottomSheet(viewModel: viewModel),
    );
  }
}
