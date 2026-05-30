// lib/screens/tracking/tracking_screen.dart
// Shows the user's live location on a map

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../constants/app_colors.dart';
import '../../services/location_service.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();

  Position? _currentPosition;
  String _address = 'Getting your location...';
  bool _isLoading = true;
  bool _isTracking = false;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  // Get user's current location once
  Future<void> _getLocation() async {
    setState(() => _isLoading = true);

    final position = await _locationService.getCurrentPosition();

    if (position != null) {
      final address = await _locationService.getAddressFromCoords(
        position.latitude,
        position.longitude,
      );
      setState(() {
        _currentPosition = position;
        _address = address;
        _isLoading = false;
      });

      // Move map camera to user's location
      _mapController.move(
        LatLng(position.latitude, position.longitude),
        15.0, // zoom level
      );
    } else {
      setState(() {
        _address = 'Could not get location. Please enable GPS.';
        _isLoading = false;
      });
    }
  }

  // Start live tracking - updates location every 10 meters
  void _startLiveTracking() {
    setState(() => _isTracking = true);

    _locationService.getLiveLocationStream().listen((position) {
      if (mounted) {
        setState(() => _currentPosition = position);

        // Move map to follow user
        _mapController.move(
          LatLng(position.latitude, position.longitude),
          15.0,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _getLocation,
          ),
        ],
      ),
      body: Column(
        children: [
          // Map - takes most of the screen
          Expanded(
            flex: 3,
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _currentPosition == null
                    ? const Center(
                        child: Text(
                          'Location unavailable.\nPlease enable GPS.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textGrey),
                        ),
                      )
                    : FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: LatLng(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                          ),
                          initialZoom: 15,
                        ),
                        children: [
                          // Map tiles from OpenStreetMap (free)
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.women_safety_app',
                          ),
                          // User's location marker
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(
                                  _currentPosition!.latitude,
                                  _currentPosition!.longitude,
                                ),
                                width: 50,
                                height: 50,
                                child: const Icon(
                                  Icons.location_pin,
                                  color: AppColors.danger,
                                  size: 50,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
          ),

          // Bottom info panel
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location address
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _address,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Start live tracking button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isTracking ? null : _startLiveTracking,
                      icon: Icon(
                        _isTracking ? Icons.gps_fixed : Icons.gps_not_fixed,
                      ),
                      label: Text(
                        _isTracking ? 'Live Tracking Active' : 'Start Live Tracking',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isTracking ? AppColors.success : AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
