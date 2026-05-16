import 'dart:async';
import 'package:flutter/material.dart';
import 'package:noca/core/config/map_config.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/maps_api_response/place_address.dart';
import 'package:noca/core/models/responses/maps_api_response/places_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PinLocationViewModel extends BaseViewModel {
  late GoogleMapController controller;
  late CameraPosition initialCameraPosition;
  final log = CustomLogger(className: "PinLocationViewModel");
  // ignore: prefer_typing_uninitialized_variables
  var currentLocationIcon;
  Set<Marker> markers = <Marker>{};
  late LatLng markerPosition;
  final _locationService = LocationService();
  LatLng? currentLoc;
  LatLng? selectedLocationLatLng;
  String? selectedLocationText;
  TextEditingController placeCtrl = TextEditingController();
  PlaceApiResponse? placeApiResponse;
  FocusNode focusNode = FocusNode();
  final Completer<GoogleMapController> _controller = Completer();

  bool isLocationSearched = false;
  late BuildContext context;
  PinLocationViewModel(this.context) {
    init();
  }

  init() async {
    setState(ViewState.busy);
    markerPosition = const LatLng(34.045253, 71.593056); // Peshawar pin
    initialCameraPosition = CameraPosition(target: markerPosition, zoom: 10);
    _setupCustomMarkers();
    notifyListeners();
    setState(ViewState.idle);
  }

  _setupCustomMarkers() async {
    currentLocationIcon =
        BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
  }

  onMapCreated(controller) {
    this.controller = controller;
    _controller.complete(controller);
    // ignore: deprecated_member_use
    this.controller.setMapStyle(kSilverMapStyle);
    notifyListeners();
    getAndAnimateToCurrentLocation();
  }

  addMarker(LatLng markerLocation, {bool removeLocationCheck = false}) async {
    log.w("@addMarker before ======> $isLocationSearched ");
    selectedLocationLatLng = markerLocation;
    markers.clear();
    markers.add(
      Marker(
        position: markerLocation,
        markerId: const MarkerId('pin_location'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(title: 'Your selected location'),
      ),
    );
    if (removeLocationCheck) isLocationSearched = false;

    log.w("@addMarker after ======> $isLocationSearched ");
    notifyListeners();
  }

  getAndAnimateToCurrentLocation() async {
    markers.clear();
    final loc = await _locationService.getCurrentLocation(context);
    if (loc != null) {
      currentLoc = LatLng(loc.latitude, loc.longitude);
      markers.add(Marker(
        markerId: const MarkerId('current_location'),
        position: currentLoc!,
        infoWindow: const InfoWindow(title: 'Current Location'),
        icon: currentLocationIcon,
      ));
      animateCamera(currentLoc!);
      addMarker(currentLoc!);
      notifyListeners();
    }
  }

  animateCamera(LatLng location) {
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: location, zoom: 10),
      ),
    );
  }

  /// Unfocus the search field and disallow future focus requests.
  ///
  /// This is used when the user has finished searching for a location.
  /// It is important to call this to prevent the keyboard from popping up
  /// again when the user navigates away from the screen.
  void unFocusField() {
    focusNode.unfocus();
    focusNode.canRequestFocus = false;
    notifyListeners();
  }

  /// Gets the place address details.
  ///
  /// This method takes a place address as an argument and fetches the
  /// place details from the server. It then animates the camera to the
  /// location of the place and adds a marker to the map.
  ///
  /// The method is called when the user taps on a location in the
  /// search results.
  ///
  /// [address] The address of the place to fetch.
  void getPlaceAddressDetails(String address) async {
    log.d("Addresssss ============> $address");
    try {
      PlaceAddressResponse response =
          await _locationService.getPlaceAddressDetails(address);

      log.d(response.toJson());

      ///
      placeApiResponse = null;
      placeCtrl.clear();

      unFocusField();

      LocationSearch? location = response.result!.geometry!.location;
      if (location == null) return;

      //animate the camera to the location
      animateCamera(LatLng(location.lat!, location.lng!));

      //add a marker to the map
      addMarker(LatLng(location.lat!, location.lng!));
    } catch (e) {
      log.e("exception getPlaceAddressDetails $e");
    }

    //notify the listeners that the state has changed
    notifyListeners();
  }

  void findPlace(String placeName) async {
    try {
      placeApiResponse = await _locationService.placeAutoComplete(placeName);
      if (placeApiResponse == null) return;

      if (placeApiResponse!.status == "OK") {
        var prediction = placeApiResponse!.predictions;
        log.d(prediction);
        isLocationSearched = true;
      }
    } catch (e) {
      log.e("exception findPlace $e");
    }
    notifyListeners();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
