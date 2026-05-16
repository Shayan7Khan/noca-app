import 'package:google_maps_flutter/google_maps_flutter.dart';

class PinLocation {
  String? address;
  LatLng? latLng;
  bool? isLocationSearched;

  PinLocation({this.address, this.latLng, this.isLocationSearched});
}
