import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';

class FilterByPostType extends StatefulWidget {
  const FilterByPostType({super.key, required this.feedViewModel});
  final FeedViewModel feedViewModel;

  @override
  State<FilterByPostType> createState() => _FilterByPostTypeState();
}

class _FilterByPostTypeState extends State<FilterByPostType> {
  @override
  Widget build(BuildContext context) {
    final model = widget.feedViewModel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: FilterTitle(titleText: "View Post Types"),
        ),
        Wrap(
          // alignment: WrapAlignment.start,
          spacing: 10.w, // Space between chips
          // runSpacing: 4, // Space between rows of chips
          children:
              List<Widget>.generate(model.postTypeOptions.length, (int index) {
            return FilterChip(
              // padding: EdgeInsets.symmetric(horizontal: 30.w),
              showCheckmark: false,
              backgroundColor: kWhiteColor,
              selectedColor: kDarkCyanColor,
              side: BorderSide(
                color: model.selectedOptions
                        .contains(model.postTypeOptions[index].id ?? 0)
                    ? const Color(0xff16616F)
                    : const Color(0xffD1D5DB),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: model.selectedOptions
                            .contains(model.postTypeOptions[index].id ?? 0)
                        ? kWhiteColor
                        : kNileBlueColor,
                  ),
              label: Text(model.postTypeOptions[index].name ?? ''),
              selected: model.selectedOptions
                  .contains(model.postTypeOptions[index].id ?? 0),
              onSelected: (bool selected) {
                print(model.postTypeOptions[index].id);
                setState(() {
                  model.updatePostTypeFilters(
                      model.postTypeOptions[index].id ?? 0, selected);
                });
              },
            );
          }),
        ),
      ],
    );
  }
}

class FilterTitle extends StatelessWidget {
  const FilterTitle({
    super.key,
    required this.titleText,
  });
  final String titleText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 335.w,
      child: Text(
        titleText,
        style: heading3TextStyle.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: 16.sp,
        ),
      ),
    );
  }
}
