import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class User {
  final String name;
  final double latitude;
  final double longitude;

  User(this.name, this.latitude, this.longitude);
}

List<Point> findUsersWithinRadius(List<Point> points, double centerLatitude,
    double centerLongitude, double radius) {
  List<Point> nearbyUsers = [];

  for (var point in points) {
    double distance =
        calculateDistance(centerLatitude, centerLongitude, point.x, point.y);

    if (distance <= radius) {
      nearbyUsers.add(point);
    }
  }

  return nearbyUsers;
}

double calculateDistance(double lat1, double lon1, num lat2, num lon2) {
  const int earthRadius = 6371; // in kilometers

  double dLat = degreesToRadians(lat2 - lat1);
  double dLon = degreesToRadians(lon2 - lon1);

  double a = pow(sin(dLat / 2), 2) +
      cos(degreesToRadians(lat1)) *
          cos(degreesToRadians(lat2)) *
          pow(sin(dLon / 2), 2);
  double c = 2 * atan2(sqrt(a), sqrt(1 - a));

  double distance = earthRadius * c;
  return distance;
}

double degreesToRadians(num degrees) {
  return degrees * pi / 180;
}

class FindNearestUser {
  // Example usage
  List<Point> users = const [
    Point(34.015137, 71.524918),
    Point(34.006962, 71.533058),
    Point(34.006960, 71.533060),
    Point(33.9898201, 71.5192074),
    Point(34.0151366, 71.5249154),
    Point(34.0304788, 71.66477089999999),
  ];

  double radius = 0;
  LatLng centerLatLng;

  FindNearestUser(
    this.radius, {
    required this.centerLatLng,
    required this.users,
  });

  find() {
    final nearbyUsers = findUsersWithinRadius(
        users, centerLatLng.latitude, centerLatLng.longitude, radius);
    return nearbyUsers;
  }
}
