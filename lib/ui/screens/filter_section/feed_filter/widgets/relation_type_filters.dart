import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/feed_filter_view_model.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/widgets/post_type_fl.dart';

class FilterByRelation extends StatefulWidget {
  const FilterByRelation({
    super.key,
    required this.feedViewModel,
  });
  final FeedViewModel feedViewModel;
  @override
  State<FilterByRelation> createState() => _FilterByRelationTypeState();
}

class _FilterByRelationTypeState extends State<FilterByRelation> {
  @override
  Widget build(BuildContext context) {
    final model = widget.feedViewModel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: FilterTitle(
              titleText: "View Posts From",
            )),
        Wrap(
          spacing: 10.0,
          runSpacing: 4,
          children: List<Widget>.generate(model.relationTypeOptions.length,
              (int index) {
            return FilterChip(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              showCheckmark: false,
              backgroundColor: kWhiteColor,
              selectedColor: kDarkCyanColor,

              // labelStyle:
              side: BorderSide(
                color: model.selectedFriendtype
                        // ignore: iterable_contains_unrelated_type
                        .contains(model.relationTypeOptions[index]['relation'])
                    ? const Color(0xff16616F)
                    : const Color(0xffD1D5DB),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),

              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: model.selectedFriendtype.contains(
                            model.relationTypeOptions[index]['relation'])
                        ? kWhiteColor
                        : kNileBlueColor,
                  ),

              label: Text(model.relationTypeOptions[index]['label']),
              selected: model.selectedFriendtype
                  .contains(model.relationTypeOptions[index]['relation']),
              onSelected: (bool selected) {
                setState(() {
                  model.updateFriendsFilters(
                      model.relationTypeOptions[index]['relation'], selected);
                });
              },
            );
          }),
        ),
      ],
    );
  }

  Widget postTypeFilterChip(
      String text, int index, bool value, FeedFilterViewModel model) {
    return FilterChip(
      label: Text(text),
      selected: value,
      onSelected: ((value) {
        model.onSelect(index);
      }),
    );
  }
}
