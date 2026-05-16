import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:noca/core/env/env.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/responses/maps_api_response/place_address.dart';
import 'package:noca/core/models/responses/maps_api_response/places_response.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';

class LocationService {
  Position? currentLocation;
  double? latitude;
  double? longitude;
  final log = CustomLogger(className: "LocationService");

  Future<Position?> getCurrentLocation(BuildContext context,
      {bool showDialog = false}) async {
    //step 1: check permission
    LocationPermission permission = await _checkPermission();
    //if(denied)
    if (permission == LocationPermission.denied) {
      //request permission
      permission = await _requestPermission();
    }

    //if(denied forever)
    if (permission == LocationPermission.deniedForever) {
      log.w("permission denied forever");

      ///show dialogue
      if (showDialog) {
        _permissionDeniedDialog(context);
      }
      // Permissions are denied forever, handle appropriately.
      return Future.error(
          Exception('Location permissions are permanently denied.'));
    }

    if (permission == LocationPermission.denied) {
      _permissionDeniedDialog(context);
      return Future.error(Exception('Location permissions are denied.'));
    }
    currentLocation = await Geolocator.getCurrentPosition(
        // forceAndroidLocationManager: true,
        // desiredAccuracy: LocationAccuracy.best,
        );
    log.d(
        'Latitude: ${currentLocation!.latitude}, Longitude: ${currentLocation!.longitude}');

    return currentLocation;
  }

  _permissionDeniedDialog(context) {
    showDialog(
        context: context,
        builder: (context) => AuthDialog(
            title: "Location Permission",
            message:
                "Location permissions are permanently denied. Please go to settings > apps > noca > permissions and enable location permissions to use this feature.",
            onTap: () {}),
        barrierDismissible: false);
  }

  _checkPermission() async {
    return await Geolocator.checkPermission();
  }

  _requestPermission() async {
    return await Geolocator.requestPermission();
  }

  Future<String> getAddressFromLatLng(LatLng? location) async {
    try {
      List<Placemark> placeMarks = await placemarkFromCoordinates(
        location!.latitude,
        location.longitude,
      );
      Placemark place = placeMarks[0];
      log.w(place.toJson());
      log.d('the location is ${place.thoroughfare}'
          ' ${place.subLocality}'
          ' ${place.locality}'
          ' ${place.country}');

      String placeThoroughFare =
          _getStringWithComma(place.thoroughfare.validateNull);

      String subLocality = _getStringWithComma(place.subLocality.validateNull);

      String locality = _getStringWithComma(place.locality.validateNull);

      ///
      return placeThoroughFare +
          subLocality +
          locality +
          place.country.validateNull;
    } catch (e) {
      log.d('the exception is $e');
      return '';
    }
  }

  _getStringWithComma(String title) {
    return title.isNotEmpty ? "$title, " : title.trim();
  }

  Future<PlaceAddressResponse> getPlaceAddressDetails(String placeId) async {
    log.w("@getPlaceAddressDetails");
    PlaceAddressResponse? placeAddressResponse;
    final dio = Dio();
    try {
      String placeAddressUrl =
          "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=${Env.mapApiKey}";
      final response = await dio.get(placeAddressUrl);
      placeAddressResponse = PlaceAddressResponse.fromJson(response.data);
    } catch (e) {
      log.e("Exception in LocationService/getPlaceAddressDetails");
    }
    return placeAddressResponse!;
  }

  Future<PlaceApiResponse> placeAutoComplete(String placeName) async {
    final dio = Dio();
    String autocompleteUrl =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$placeName&key=${Env.mapApiKey}";
    final response = await dio.get(autocompleteUrl);
    log.d(response);
    return PlaceApiResponse.fromJson(response.data);
  }

  Future<String> getIsoCountryCode(context) async {
    log.d("@getIsoCountryCode =====>");
    try {
      Position? position = await getCurrentLocation(context);
      log.d("position ======> $position");
      if (position != null) {
        List<Placemark> addresses = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        return addresses.first.isoCountryCode.validateNull;
      } else {
        return "";
      }
    } catch (e, s) {
      log.e("exception error $e");
      log.e(s);
    }
    return "";
  }
}
