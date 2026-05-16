// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/pin_location_model.dart';
import 'package:noca/core/models/responses/maps_api_response/places_response.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/ui/screens/feed_section/pin_location/pin_location_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class PinLocationView extends StatelessWidget {
  PinLocationView({super.key});
  late PinLocationViewModel model;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (context) => PinLocationViewModel(context),
        child: Consumer<PinLocationViewModel>(builder: (context, model, child) {
          this.model = model;
          return Scaffold(
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endFloat,
              floatingActionButton: FloatingActionButton(
                backgroundColor: kCoralColor,
                onPressed: () => model.getAndAnimateToCurrentLocation(),
                child: const Icon(Icons.gps_fixed),
              ),
              body: model.state == ViewState.busy
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(children: [
                      GoogleMap(
                        onTap: (location) => model.addMarker(location,
                            removeLocationCheck: true),
                        mapType: MapType.normal,
                        zoomControlsEnabled: false,
                        zoomGesturesEnabled: true,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        initialCameraPosition: model.initialCameraPosition,
                        onMapCreated: (GoogleMapController controller) {
                          model.onMapCreated(controller);
                        },
                        markers: model.markers,
                      ),
                      if (model.selectedLocationLatLng != null)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 20.h),
                            child: ElevatedButton(
                              style: ButtonStyle(
                                backgroundColor:
                                    MaterialStateProperty.resolveWith(getColor),
                              ),
                              child: Text('Confirm Location',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: kWhiteColor,
                                        fontSize: 12.sp,
                                      )),
                              onPressed: () {
                                ///object
                                PinLocation pinLocation = PinLocation(
                                    isLocationSearched:
                                        model.isLocationSearched,
                                    address: model.selectedLocationText ?? "",
                                    latLng: model.selectedLocationLatLng);

                                ///get back
                                GoRouter.of(context).pop(pinLocation);
                              },
                            ),
                          ),
                        ),
                      // else
                      // Align(
                      //   alignment: Alignment.bottomCenter,
                      //   child: Padding(
                      //     padding: EdgeInsets.only(bottom: 20.h),
                      //     child: Card(
                      //         color: kCoralColor,
                      //         child: Text(
                      //           'Tap to Select Location',
                      //           style: Theme.of(context).textTheme.bodyMedium,
                      //         )),
                      //   ),
                      // ),
                      Container(
                        margin:
                            EdgeInsets.only(top: 80.h, left: 25.w, right: 25.w),
                        height: 44.h,
                        decoration: BoxDecoration(
                            color: kWhiteColor,
                            borderRadius: BorderRadius.circular(5.h),
                            border: Border.all(
                                color: kGreyColor.withValues(alpha: 0.3))),
                        child: Center(
                          child: TextField(
                            focusNode: model.focusNode,
                            controller: model.placeCtrl,
                            onChanged: (val) {
                              model.findPlace(val);
                            },
                            decoration: InputDecoration(
                              hintText: "Search Location",
                              fillColor: kTransparentColor,
                              filled: true,
                              border: _inputBorder(context).border,
                              enabledBorder: _inputBorder(context).border,
                              focusedBorder: _inputBorder(context).border,
                              isDense: true,
                              contentPadding: EdgeInsets.only(
                                  left: 11.w, top: 8.h, bottom: 8.h),
                            ),
                          ),
                        ),
                      ),
                      model.placeApiResponse != null
                          ? Container(
                              decoration: BoxDecoration(
                                  color: kWhiteColor,
                                  borderRadius: BorderRadius.circular(5.h),
                                  border: Border.all(
                                      color:
                                          kGreyColor.withValues(alpha: 0.3))),
                              margin: EdgeInsets.only(
                                  top: 130.h, left: 25.w, right: 25.w),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 7.0),
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) {
                                  return PredictionTile(
                                    placePredictions: model.placeApiResponse!
                                        .predictions.validateNull[index],
                                  );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) =>
                                        const Divider(
                                  height: 0,
                                  color: kCyanBlueColor,
                                ),
                                itemCount: model.placeApiResponse == null &&
                                        model.placeApiResponse!.predictions
                                            .isNotEmpty
                                    ? 0
                                    : model.placeApiResponse!.predictions
                                        .validateNull.length,
                                shrinkWrap: true,
                                physics: const ClampingScrollPhysics(),
                              ),
                            )
                          : Container()
                    ]));
        })
        // ),
        );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(
            border: InputBorder.none,
          );

  Color getColor(Set<MaterialState> states) {
    const Set<MaterialState> interactiveStates = <MaterialState>{
      MaterialState.pressed,
      MaterialState.hovered,
      MaterialState.focused,
    };
    if (states.any(interactiveStates.contains)) {
      return kCoralColor;
    }
    return kCoralColor;
  }
}

class PredictionTile extends StatelessWidget {
  final Predictions placePredictions;
  PredictionTile({super.key, required this.placePredictions});
  final log = CustomLogger(className: "PredictionTile");
  @override
  Widget build(BuildContext context) {
    return Consumer<PinLocationViewModel>(
      builder: (context, model, child) => TextButton(
        style: TextButton.styleFrom(
          foregroundColor: kBlackColor,
        ),
        onPressed: () {
          model.selectedLocationText =
              placePredictions.structuredFormatting!.mainText;
          model.getPlaceAddressDetails(placePredictions.placeId ?? "");
        },
        child: Row(
          children: [
            const Icon(Icons.add_location_alt),
            SizedBox(width: 14.w),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8.h),
                    Text(
                      placePredictions.structuredFormatting!.mainText ?? "",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.sp),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      placePredictions.structuredFormatting!.secondaryText ??
                          "",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.sp, color: kBlackColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
