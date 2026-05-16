import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/feed_filter_view_model.dart';

class FilterByLocation extends StatefulWidget {
  const FilterByLocation({
    super.key,
    required this.viewModel,
  });

  static bool select = false;
  final FeedFilterViewModel viewModel;

  @override
  State<FilterByLocation> createState() => _FilterByLocationState();
}

class _FilterByLocationState extends State<FilterByLocation> {
  static int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 10,
          children:
              List.generate(widget.viewModel.locationOptions.length, (index) {
            return FilterChip(
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: selectedIndex == index ? kWhiteColor : kNileBlueColor),
              selectedColor:
                  selectedIndex == index ? kCoralColor : kCyanBlueColor,
              checkmarkColor:
                  selectedIndex == index ? kWhiteColor : kNileBlueColor,
              label: Text(widget.viewModel.locationOptions[index]),
              selected: selectedIndex == index,
              onSelected: (selected) {
                setState(() {
                  selectedIndex = selected ? index : -1;
                });
              },
            );
          }),
        ),
        // Wrap(
        //   spacing: 10.w,
        //   children: [
        //     filterCHip('5', 0, selectedIndex == 0 ? true : false),
        //     filterCHip('10', 1, selectedIndex == 1 ? true : false),
        //     filterCHip('15', 2, selectedIndex == 2 ? true : false),
        //     filterCHip('20', 3, selectedIndex == 3 ? true : false),
        //     filterCHip('25', 4, selectedIndex == 4 ? true : false),
        //     filterCHip('30', 5, selectedIndex == 5 ? true : false),
        //     filterCHip('35', 6, selectedIndex == 6 ? true : false),
        //     filterCHip('40', 7, selectedIndex == 7 ? true : false),
        //   ],
        // ),
      ],
    );
  }

  FilterChip filterCHip(String text, int index, bool value) {
    return FilterChip(
      label: Text(text),
      selected: value,
      onSelected: ((value) {
        onSelect(index);
      }),
    );
  }

  onSelect(int index) {
    if (selectedIndex == index) {
      setState(() {
        selectedIndex = -1;
      });
      return;
    }

    setState(() {
      selectedIndex = index;
    });
  }
}
