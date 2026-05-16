// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:noca/core/constants/colors.dart';
// import 'package:noca/core/constants/style.dart';
// import 'package:noca/core/enums/sorting_options.dart';
// import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';

// class SortingOptionsWidget extends StatefulWidget {
//   const SortingOptionsWidget({super.key, required this.feedViewModel});
//   final FeedViewModel feedViewModel;

//   @override
//   SortingOptionsWidgetState createState() => SortingOptionsWidgetState();
// }

// class SortingOptionsWidgetState extends State<SortingOptionsWidget> {
//   @override
//   Widget build(BuildContext context) {
//     final model = widget.feedViewModel;

//     Widget buildSortingOption(
//         String title, SortingOption value, SortingOption? groupValue) {
//       return Padding(
//         padding: EdgeInsets.only(left: 20.w, top: 0.h),
//         child: SizedBox(
//           // height: 40.h,
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               SizedBox(
//                 width: 24.w,
//                 height: 24.h,
//                 child: Radio<SortingOption>(
//                   activeColor: kPrimaryColor,
//                   value: value,
//                   materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                   groupValue: groupValue,
//                   onChanged: (SortingOption? newValue) {
//                     setState(() {
//                       model.selectedSortOption = newValue;
//                     });
//                   },
//                 ),
//               ),

//               SizedBox(width: 2.w), // Ensure the gap is 2px
//               Text(
//                 title,
//                 style: titleTextStyle.copyWith(fontWeight: FontWeight.bold),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Padding(
//       padding: EdgeInsets.only(top: 20.h),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           buildSortingOption(
//             'By Recent First',
//             SortingOption.recentFirst,
//             model.selectedSortOption,
//           ),
//           buildSortingOption(
//             'By Nearest First',
//             SortingOption.nearestFirst,
//             model.selectedSortOption,
//           ),
//         ],
//       ),
//     );

//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/sorting_options.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';

class SortingOptionsWidget extends StatefulWidget {
  const SortingOptionsWidget({super.key, required this.feedViewModel});
  final FeedViewModel feedViewModel;

  @override
  SortingOptionsWidgetState createState() => SortingOptionsWidgetState();
}

class SortingOptionsWidgetState extends State<SortingOptionsWidget> {
  @override
  Widget build(BuildContext context) {
    final model = widget.feedViewModel;

    Widget buildSortingOption(
        String title, SortingOption value, SortingOption? groupValue) {
      return Padding(
        padding: EdgeInsets.only(left: 20.w, top: 0.h),
        child: GestureDetector(
          onTap: () {
            setState(() {
              model.selectedSortOption = value;
            });
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 24.w,
                height: 24.h,
                child: Radio<SortingOption>(
                  activeColor: kPrimaryColor,
                  value: value,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  groupValue: groupValue,
                  onChanged: (SortingOption? newValue) {
                    setState(() {
                      model.selectedSortOption = newValue;
                    });
                  },
                ),
              ),
              SizedBox(width: 8.w), // Add spacing
              Text(
                title,
                style: titleTextStyle.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          buildSortingOption(
            'By Recent First',
            SortingOption.recentFirst,
            model.selectedSortOption,
          ),
          buildSortingOption(
            'By Nearest First',
            SortingOption.nearestFirst,
            model.selectedSortOption,
          ),
        ],
      ),
    );
  }
}
