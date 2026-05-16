import 'dart:ui';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/search_bar.dart';
import 'package:noca/ui/screens/map_section/widgets/location_search.dart';
import 'package:noca/ui/screens/map_section/widgets/users_events_list.dart';
import 'package:noca/ui/screens/map_section/widgets/common_widget.dart';
import 'package:noca/ui/screens/map_section/widgets/map_filter.dart';
import 'package:provider/provider.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import 'map_view_model.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  ///
  @override
  Widget build(BuildContext context) {
    return Consumer<MapViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          bottomSheet: MapBottomSheet(viewModel: viewModel),
          body: Column(
            children: [
              customSearchBar(context, viewModel),
              Expanded(
                child: Stack(
                  // clipBehavior: Clip.none,
                  children: [
                    ///GOOGLE MAPS
                    GoogleMap(
                      onMapCreated: (controller) {
                        viewModel.onGoogleMapCreated(controller, context);
                      },
                      onTap: (latLng) {
                        print("onTap: $latLng");
                      },
                      // Start with global view (especially for first-time users)
                      initialCameraPosition: const CameraPosition(
                          target: LatLng(20.0, 0.0), zoom: 2.0),
                      markers: Set.from(viewModel.allMapMarkers),
                      clusterManagers: Set.from(viewModel.clusterManagers),
                      heatmaps: Set.from(viewModel.heatmaps),
                      myLocationEnabled: false,
                      zoomControlsEnabled: false,
                      zoomGesturesEnabled: true,
                      myLocationButtonEnabled: true,
                      mapType: MapType.normal,
                    ),

                    /// zoom in and out button
                    // Positioned(
                    //   top: 100.h,
                    //   left: 100.w,
                    //   child: Row(
                    //     children: [
                    //       IconButton(
                    //           onPressed: () {
                    //             viewModel.googleMapController?.animateCamera(
                    //               CameraUpdate.zoomOut(),
                    //             );
                    //           },
                    //           icon: Icon(
                    //             Icons.zoom_out,
                    //             size: 30.sp,
                    //           )),
                    //       IconButton(
                    //           onPressed: () {
                    //             viewModel.googleMapController?.animateCamera(
                    //               CameraUpdate.zoomIn(),
                    //             );
                    //           },
                    //           icon: Icon(
                    //             Icons.zoom_in,
                    //             size: 30.sp,
                    //           )),
                    //     ],
                    //   ),
                    // ),

                    ///
                    /// Debug: Show ripple animation state and controls (if in debug mode)
                    if (viewModel.rippleAnimate)
                      Positioned(
                        top: MediaQuery.of(context).size.height / 3,
                        left: MediaQuery.of(context).size.width / 2.3,
                        child: const RippleAnimation(
                          color: kCoralColor,
                          delay: Duration(milliseconds: 300),
                          repeat: true,
                          minRadius: 55,
                          ripplesCount: 8,
                          duration: Duration(milliseconds: 6 * 300),
                          child: SizedBox(height: 40, width: 40),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget customSearchBar(BuildContext context, MapViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomSearchBar(
            includeFilter: true,
            filterIconColor: viewModel.isSelected.any((element) => element)
                ? kCoralColor
                : null,
            onFilterTap: () {
              showModalBottomSheet(
                context: context,
                enableDrag: true,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25.r)),
                ),
                builder: (context) {
                  return MapFilterView(viewModel: viewModel);
                },
              );
            }),
        Padding(
          padding: EdgeInsets.only(left: 15.w, bottom: 14.h, right: 15.w),
          child: _buildLocationText(context, viewModel),
        ),
      ],
    );
  }

  Widget _buildLocationText(BuildContext context, viewModel) {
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
              ..onTap =
                  () => _showLocationSearchBottomSheet(context, viewModel),
            text: '"${viewModel.searchLocationText ?? "Global view"}"',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kCoralColor,
                ),
          ),
          // Add the arrow icon as part of the text
          WidgetSpan(
            child: InkWell(
              onTap: () {
                _showLocationSearchBottomSheet(context, viewModel);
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

  void _showLocationSearchBottomSheet(BuildContext context, viewModel) {
    showModalBottomSheet(
      context: context,
      enableDrag: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      builder: (context) => MapLocationSearchBottomSheet(viewModel: viewModel),
    );
  }
}

// ignore: must_be_immutable
class CustomUserMarker extends StatelessWidget {
  CustomUserMarker({super.key, required this.user, this.globalKey});
  final NearbyFriend user;
  GlobalKey? globalKey;
  // late BuildContext context;
  @override
  Widget build(BuildContext context) {
    // this.context = context;
    return Consumer<MapViewModel>(
      builder: (context, model, child) => RepaintBoundary(
        key: globalKey,
        child: SizedBox(
          height: 50.h,
          width: 50.w,
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (user.id != locator<AuthService>().userProfile?.id) ...[
                  ClipPath(
                    clipper: CircularClipper(),
                    child: Container(
                      decoration: BoxDecoration(
                          //color:  kCoralColor,
                          color: user.isOnline ?? false
                              ? kCoralColor
                              : kGainsColor,
                          borderRadius: BorderRadius.circular(8.r)),
                      child: NetworkImageWidget(
                        height: 35.h,
                        width: 35.w,
                        url: user.imageUrl ?? "",
                        // "https://noca-production-lts.s3.us-west-2.amazonaws.com/files/1715251127test.jpg",
                        // url: "",
                      ),
                    ),
                  ),
                  Positioned(
                    top: -2,
                    // left: 18,
                    child: Image.asset(
                        // kBestFriendImage,
                        user.isBestFriend == "true"
                            ? kBestFriendImage
                            : user.isFriend == "true"
                                ? kFriendImage
                                : kFofImage,
                        width: 12.w,
                        height: 12.h),
                  ),
                  Positioned(
                    bottom: -7,
                    left: 1,
                    child: Center(
                      child: Container(
                        width: user.isOnline ?? false ? 27.w : 33.w,
                        padding: EdgeInsets.all(1.h),
                        decoration: BoxDecoration(
                            // kCoralColor,
                            color: user.isOnline ?? false
                                ? kCoralColor
                                : kGainsColor,
                            borderRadius: BorderRadius.circular(4.r)),
                        child: Center(
                          child: Text(
                            // "Live",
                            user.isOnline ?? false
                                ? "Live"
                                : "${user.timeAgo ?? "Live"}",
                            // "12 m ago",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    color:
                                        // kWhiteColor,
                                        //  Colors.white,
                                        user.isOnline ?? false
                                            ? kWhiteColor
                                            : kGunSmokeColor,
                                    fontSize: 8.sp,
                                    overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  RippleContainer(
                    height: 45.h,
                    width: 45.h,
                    child: Center(
                      child: RippleContainer(
                        height: 40.h,
                        width: 40.h,
                        child: ClipPath(
                          clipper: CircularClipper(),
                          child: Container(
                            decoration: BoxDecoration(
                                color:
                                    // kCoralColor,
                                    user.isOnline ?? false
                                        ? kCoralColor
                                        : kGainsColor,
                                borderRadius: BorderRadius.circular(8.r)),
                            child: NetworkImageWidget(
                              url: locator<AuthService>()
                                      .userProfile
                                      ?.imageUrl ??
                                  "",
                              height: 30.h,
                              width: 30.w,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<Uint8List?> capturePng() async {
    // final log = CustomLogger(className: "CapturePng");
    // log.w(
    //     "MediaQuery.of(context).devicePixelRatio ${MediaQuery.of(getContext!).devicePixelRatio}");
    try {
      RenderRepaintBoundary? boundary = globalKey?.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;
      // log.w("boundary : $boundary");
      if (boundary != null) {
        ui.Image image = await boundary.toImage(
            pixelRatio:
                MediaQuery.of(getContext!).devicePixelRatio > 2 ? 3.0 : 2.0);
        // log.w("image : $image");
        ByteData? byteData =
            await image.toByteData(format: ImageByteFormat.png);
        // log.w("byteData : $byteData");
        return byteData?.buffer.asUint8List();
      } else {
        return null;
      }
    } catch (e) {
      // print(e);
      return null;
    }
  }
}

// ignore: must_be_immutable
class CustomEventMarker extends StatelessWidget {
  CustomEventMarker({super.key, required this.post, this.globalKey});
  final PostModel post;
  GlobalKey? globalKey;
  // late BuildContext context;
  @override
  Widget build(BuildContext context) {
    // this.context = context;
    return Consumer<MapViewModel>(
      builder: (context, model, child) => RepaintBoundary(
        key: globalKey,
        child: SizedBox(
          height: 48,
          width: 48,
          child: Center(
            child: ClipPath(
              clipper: CircularClipper(),
              child: Container(
                decoration:
                    BoxDecoration(borderRadius: BorderRadius.circular(6.r)),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: SvgPicture.asset(
                    kMapEventIcon,
                    width: 32,
                    height: 32,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<Uint8List?> capturePng() async {
    // final log = CustomLogger(className: "CapturePng");
    // log.w(
    //     "MediaQuery.of(context).devicePixelRatio ${MediaQuery.of(getContext!).devicePixelRatio}");
    try {
      // print('inside');
      RenderRepaintBoundary? boundary = globalKey?.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;
      // log.w("boundary : $boundary");
      if (boundary != null) {
        ui.Image image = await boundary.toImage(
            pixelRatio:
                MediaQuery.of(getContext!).devicePixelRatio > 2 ? 3.0 : 2.0);
        // log.w("image : $image");
        ByteData? byteData =
            await image.toByteData(format: ImageByteFormat.png);
        // log.w("byteData : $byteData");
        return byteData?.buffer.asUint8List();
      } else {
        // print('Boundary is null');
        return null;
      }
    } catch (e) {
      // print(e);
      return null;
    }
  }
}
