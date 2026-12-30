import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/route_model.dart';

class LocationService {
  Future<RouteModel> loadRoute() async {
    final jsonString = await rootBundle.loadString('assets/data/locations.json');
    final Map<String, dynamic> jsonData = jsonDecode(jsonString);
    return RouteModel.fromJson(jsonData);
  }
}
