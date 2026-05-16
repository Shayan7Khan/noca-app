import 'package:flutter/material.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/screens/filter_section/search_filter/search_filter.dart';
import 'package:noca/ui/screens/search_section/search_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FilterIconWidget extends StatelessWidget {
  const FilterIconWidget({super.key, this.model});
  final SearchViewModel? model;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
          disabledBackgroundColor: kGreyColor,
          foregroundColor: kGreyColor,
          padding: EdgeInsets.all(1.h)),
      onPressed: () => buildBottomSheetWidget(context),
      child: Container(
        height: 44.h,
        width: 44.w,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15), color: kCyanBlueColor),
        child: Image(
            image: const AssetImage(kFilterImage), width: 18.w, height: 18.h),
      ),
    );
  }

  Future<dynamic> buildBottomSheetWidget(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      enableDrag: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25.r),
        ),
      ),
      builder: (context) {
        return SearchFilter(
          model: model!,
        );
      },
    );
  }
}
