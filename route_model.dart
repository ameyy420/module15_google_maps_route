import 'package:google_maps_flutter/google_maps_flutter.dart';

class RouteModel {
  final int id;
  final String name;
  final List<LocationPoint> locations;

  RouteModel({
    required this.id,
    required this.name,
    required this.locations,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    final routeJson = json['route'] as Map<String, dynamic>;
    final locationsJson = routeJson['locations'] as List<dynamic>;

    return RouteModel(
      id: routeJson['id'] as int,
      name: routeJson['name'] as String,
      locations: locationsJson
          .map((item) => LocationPoint.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LocationPoint {
  final int id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;

  LocationPoint({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
