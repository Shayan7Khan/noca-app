import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/screens/map_section/map_view_model.dart';

class MapFilterView extends StatefulWidget {
  const MapFilterView({super.key, required this.viewModel});
  final MapViewModel viewModel;

  @override
  State<MapFilterView> createState() => _MapFiltersScreenState();
}

class _MapFiltersScreenState extends State<MapFilterView> {
  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder:
          (BuildContext context, void Function(void Function()) setState) =>
              SingleChildScrollView(
        // physics: const NeverScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  18.0.heightSizeBox,
                  scrollBar(),
                  12.0.heightSizeBox,
                  titleWidget(context),
                  12.0.heightSizeBox,
                  filterChipsWidget(),
                  Text(
                    "View posts & events within (${widget.viewModel.authService.distanceUnit?.shortUnit ?? "km"})",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(height: 12.h),
                  InputTextFormField(
                    hintText: "10 radius",
                    controller: widget.viewModel.radiusTextController,
                    obscureText: false,
                    validator: (val) => null,
                    inputFormatters: [
                      //only numbers
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    ],
                    // onChanged: (val) => widget.viewModel.updateRadius(val),
                  ),
                  15.0.heightSizeBox,
                ],
              ),
            ),
            actionButtons(context),
          ],
        ),
      ),
    );
  }

  SizedBox filterChipsWidget() {
    return SizedBox(
        width: 335.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Relation Type",
              style: bodyTextStyle.copyWith(
                  color: kNileBlueColor, fontSize: 16.sp),
            ),
            filterChips(),
          ],
        ));
  }

  Widget titleWidget(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Filter by',
          style: bodyTextStyle.copyWith(color: kNileBlueColor, fontSize: 18.sp),
        ),
        InkWell(
          onTap: () => GoRouter.of(context).pop(),
          child: Image.asset(kCancelIcon,
              width: 20.w, height: 20.h, color: kNileBlueColor),
        ),
      ],
    );
  }

  scrollBar() {
    return Center(
      child: Container(
        height: 5.h,
        width: 74.w,
        decoration: const BoxDecoration(
          color: kGainsColor,
        ),
      ),
    );
  }

  Widget actionButtons(context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      decoration: BoxDecoration(color: kWhiteColor, boxShadow: [
        BoxShadow(
          color: const Color(0xff000000).withValues(alpha: 0.1),
          blurRadius: 2.r,
          spreadRadius: 0,
          offset: const Offset(0, 0),
        )
      ]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          CustomElevatedButton(
            backgroundColor: const Color(0xffE5E7EB),
            icon: kCrossImage,
            iconColor: const Color(0xff42526E),
            fontColor: const Color(0xff374151),
            height: 43.h,
            width: MediaQuery.of(context).devicePixelRatio > 2 ? 158.w : 130.w,
            title: "Reset",
            includeIcon: false,
            fontSize: 14.sp,
            iconHeight: 14.h,
            iconWidth: 14.w,
            radius: 8.r,
            onTap: () {
              widget.viewModel.clearFilters();
              GoRouter.of(context).pop();
            },
          ),
          CustomElevatedButton(
              backgroundColor: kPrimaryColor,
              icon: kTikImage,
              iconColor: kWhiteColor,
              fontColor: kWhiteColor,
              height: 43.h,
              width:
                  MediaQuery.of(context).devicePixelRatio > 2 ? 158.w : 130.w,
              title: 'Apply',
              radius: 8.r,
              fontSize: 14.sp,
              iconHeight: 14.h,
              iconWidth: 14.w,
              includeIcon: false,
              onTap: () {
                Future.delayed(const Duration(milliseconds: 200), () {
                  GoRouter.of(context).pop();
                });
                widget.viewModel.getNearbyFriends(
                  LatLng(widget.viewModel.currentPosition?.latitude ?? 0,
                      widget.viewModel.currentPosition?.longitude ?? 0),
                  isForceUpdate: true,
                );
              }),
        ],
      ),
    );
  }

  filterChips() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Wrap(
        spacing: 10.w,
        runSpacing: 4.0,
        children: List<Widget>.generate(widget.viewModel.filterItems.length,
            (int index) {
          return FilterChip(
            padding: const EdgeInsets.all(10.0),
            label: Text(widget.viewModel.filterItems[index]['label']),
            labelStyle: headingTextStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: widget.viewModel.isSelected[index]
                    ? kWhiteColor
                    : kNileBlueColor),
            side: BorderSide(
              color: widget.viewModel.isSelected[index]
                  ? const Color(0xff16616F)
                  : const Color(0xffD1D5DB),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            selected: widget.viewModel.isSelected[index],
            selectedColor: const Color(0xff16616F),
            showCheckmark: false,
            backgroundColor: kWhiteColor,
            onSelected: (bool value) {
              setState(() {
                widget.viewModel.isSelected[index] = value;
                widget.viewModel.updateFilters(
                    widget.viewModel.filterItems[index]['relation'], value);
              });
            },
          );
        }),
      ),
    );
  }

  Container emptyBox() => Container();
}
