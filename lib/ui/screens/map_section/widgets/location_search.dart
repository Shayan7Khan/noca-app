import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/screens/map_section/map_view_model.dart';

class MapLocationSearchBottomSheet extends StatefulWidget {
  final MapViewModel viewModel;

  const MapLocationSearchBottomSheet({Key? key, required this.viewModel})
      : super(key: key);

  @override
  MapLocationSearchBottomSheetState createState() =>
      MapLocationSearchBottomSheetState();
}

class MapLocationSearchBottomSheetState
    extends State<MapLocationSearchBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      width: MediaQuery.of(context).size.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              height: 5.h,
              width: 74.w,
              decoration: BoxDecoration(
                color: kGainsColor,
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          _buildHeader(context),
          SizedBox(height: 20.h),
          _buildSearchField(),
          widget.viewModel.placeApiResponse != null &&
                  (widget.viewModel.placeApiResponse?.predictions ?? [])
                      .isNotEmpty
              ? searchPlacesContainer(widget.viewModel)
              : Container(),
          if ((widget.viewModel.placeApiResponse?.predictions ?? [])
              .isEmpty) ...[
            SizedBox(height: 20.h),
            _buildSelectedLocation(context, widget.viewModel),
          ]
        ],
      ),
    );
  }

  Widget searchPlacesContainer(MapViewModel viewModel) {
    return Container(
        // height: 400.h,
        width: 335.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.h),
          border: Border.all(color: Color(0xffE5E7EB)),
        ),
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
        child: ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: viewModel.placeApiResponse?.predictions?.length ?? 0,
          physics: const ClampingScrollPhysics(),
          itemBuilder: (context, index) {
            var prediction =
                viewModel.placeApiResponse?.predictions.validateNull[index];
            return ListTile(
              onTap: () {
                FocusScope.of(context).unfocus();
                viewModel.setSelectedAddress(prediction);
                Navigator.of(context).pop();
              },
              isThreeLine: false,
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity(vertical: -4),
              dense: true,
              leading: const Icon(Icons.location_on_outlined),
              title: Text(
                prediction?.structuredFormatting?.mainText ?? " ",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  height: 28 / 16,
                  color: kNileBlueColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          },
        ));
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Address",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16.sp,
                color: kNileBlueColor,
              ),
        ),
        IconButton(
          icon: Icon(Icons.close, color: kNileBlueColor),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return InputTextFormField(
      hintText: "Search",
      obscureText: false,
      // autofocus: true,
      controller: widget.viewModel.searchController,
      onChanged: (val) async {
        await widget.viewModel.findPlace(val);
        if (mounted) setState(() {});
      },
    );
  }

  Widget _buildSelectedLocation(BuildContext context, MapViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Selected location",
          textAlign: TextAlign.start,
          style: GoogleFonts.inter(fontSize: 16.sp, color: kGreyColor),
        ),
        SizedBox(height: 10.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(Icons.location_on_outlined),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                // "Arizona, USA",
                viewModel.searchLocationText ?? "",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kNileBlueColor,
                    ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.my_location, color: kPrimaryColor),
              onPressed: () {
                ///hide keyboard
                FocusScope.of(context).unfocus();
                widget.viewModel.setCurrentLocationSearch();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ],
    );
  }
}
