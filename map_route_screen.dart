import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/route_model.dart';
import '../services/location_service.dart';
import '../widgets/location_list_tile.dart';

class MapRouteScreen extends StatefulWidget {
  const MapRouteScreen({super.key});

  @override
  State<MapRouteScreen> createState() => _MapRouteScreenState();
}

class _MapRouteScreenState extends State<MapRouteScreen> {
  final LocationService _locationService = LocationService();
  final Completer<GoogleMapController> _mapController = Completer();

  RouteModel? _route;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  int? _selectedLocationId;
  bool _isLoading = true;
  bool _showRoute = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final route = await _locationService.loadRoute();
    setState(() {
      _route = route;
      _buildMarkers();
      _buildPolylines();
      _isLoading = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitAllLocations();
    });
  }

  void _buildMarkers() {
    if (_route == null) return;
    _markers = _route!.locations.map((loc) {
      final isSelected = loc.id == _selectedLocationId;
      return Marker(
        markerId: MarkerId(loc.id.toString()),
        position: loc.latLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(
          isSelected ? BitmapDescriptor.hueAzure : BitmapDescriptor.hueRed,
        ),
        infoWindow: InfoWindow(
          title: loc.name,
          snippet: loc.description,
        ),
        onTap: () {
          setState(() {
            _selectedLocationId = loc.id;
            _buildMarkers();
          });
        },
      );
    }).toSet();
  }

  void _buildPolylines() {
    if (_route == null || !_showRoute) {
      _polylines = {};
      return;
    }

    final points = _route!.locations.map((loc) => loc.latLng).toList();
    _polylines = {
      Polyline(
        polylineId: PolylineId('route_${_route!.id}'),
        points: points,
        color: Colors.blueAccent,
        width: 5,
      ),
    };
  }

  LatLngBounds _calculateBounds(List<LocationPoint> locations) {
    double minLat = locations.first.latitude;
    double maxLat = locations.first.latitude;
    double minLng = locations.first.longitude;
    double maxLng = locations.first.longitude;

    for (final loc in locations) {
      if (loc.latitude < minLat) minLat = loc.latitude;
      if (loc.latitude > maxLat) maxLat = loc.latitude;
      if (loc.longitude < minLng) minLng = loc.longitude;
      if (loc.longitude > maxLng) maxLng = loc.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  Future<void> _fitAllLocations() async {
    if (_route == null || _route!.locations.isEmpty) return;
    final controller = await _mapController.future;
    final bounds = _calculateBounds(_route!.locations);
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }

  Future<void> _moveToLocation(LocationPoint location) async {
    setState(() {
      _selectedLocationId = location.id;
      _buildMarkers();
    });
    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: location.latLng, zoom: 15.5),
      ),
    );
    controller.showMarkerInfoWindow(MarkerId(location.id.toString()));
  }

  void _resetCamera() {
    setState(() {
      _selectedLocationId = null;
      _buildMarkers();
    });
    _fitAllLocations();
  }

  void _displayCompleteRoute() {
    setState(() {
      _showRoute = true;
      _buildPolylines();
    });
    _fitAllLocations();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _route == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final initialTarget = _route!.locations.first.latLng;

    return Scaffold(
      appBar: AppBar(
        title: Text(_route!.name),
        actions: [
          IconButton(
            tooltip: 'Show Complete Route',
            icon: const Icon(Icons.alt_route),
            onPressed: _displayCompleteRoute,
          ),
          IconButton(
            tooltip: 'Reset Camera',
            icon: const Icon(Icons.refresh),
            onPressed: _resetCamera,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initialTarget,
                zoom: 12.5,
              ),
              markers: _markers,
              polylines: _polylines,
              zoomControlsEnabled: true,
              scrollGesturesEnabled: true,
              zoomGesturesEnabled: true,
              myLocationButtonEnabled: false,
              onMapCreated: (controller) {
                if (!_mapController.isCompleted) {
                  _mapController.complete(controller);
                }
                _fitAllLocations();
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Locations (${_route!.locations.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                TextButton.icon(
                  onPressed: _displayCompleteRoute,
                  icon: const Icon(Icons.route, size: 18),
                  label: const Text('Full Route'),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: ListView.builder(
              itemCount: _route!.locations.length,
              itemBuilder: (context, index) {
                final location = _route!.locations[index];
                return LocationListTile(
                  location: location,
                  index: index,
                  isSelected: location.id == _selectedLocationId,
                  onTap: () => _moveToLocation(location),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
