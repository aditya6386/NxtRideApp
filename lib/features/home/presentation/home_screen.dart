import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math' as math;

import '../data/location_service.dart';
import '../domain/i_location_repository.dart';
import 'map_notifier.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/location_search_bottom_sheet.dart';
import 'widgets/map_overlay_top_bar.dart';
import 'widgets/map_search_card.dart';

/// Production-ready Home Screen with a live OSM map.
///
/// ── Backend integration ────────────────────────────────────────────────────
/// 1. Route polyline   → call `_notifier.setRoutePoints(List<LatLng>)`
/// 2. Driver markers   → call `_notifier.setNearbyDrivers(List<DriverMarker>)`
/// 3. Custom location  → inject a custom [ILocationRepository] (e.g. WebSocket)
/// ──────────────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static const _primaryBlue = Color(0xFF1976D2);
  static const _defaultFallback = LatLng(19.0760, 72.8777); // Mumbai fallback

  // ── Core dependencies ──────────────────────────────────────────────────────
  late final ILocationRepository _repository;
  late final MapNotifier _notifier;
  final MapController _mapController = MapController();

  // ── Navigation bar state ──────────────────────────────────────────────────
  int _currentNavIndex = 0;

  // ── Camera tracking ───────────────────────────────────────────────────────
  bool _followUserLocation = true;
  LatLng _lastKnownPosition = _defaultFallback;

  @override
  void initState() {
    super.initState();
    _repository = LocationService();
    _notifier = MapNotifier(_repository);

    // Listen to location changes → animate camera if tracking is ON
    _notifier.addListener(_onNotifierUpdate);
  }

  void _onNotifierUpdate() {
    final loc = _notifier.currentLocation;
    if (loc != null && _followUserLocation) {
      _lastKnownPosition = loc;
      // Smooth animated camera move
      _animateCamera(loc);
    }
  }

  void _animateCamera(LatLng target, {double? zoom}) {
    try {
      _mapController.move(target, zoom ?? _mapController.camera.zoom);
    } catch (_) {
      // MapController may not be ready on very first call — safe to ignore
    }
  }

  @override
  void dispose() {
    _notifier.removeListener(_onNotifierUpdate);
    _notifier.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) {
          final currentLoc = _notifier.currentLocation ?? _defaultFallback;
          return Stack(
            children: [
              // ─── Map ────────────────────────────────────────────────────
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _defaultFallback,
                  initialZoom: 15,
                  minZoom: 6,
                  maxZoom: 19,
                  // When user manually pans, stop auto-following
                  onPositionChanged: (camera, hasGesture) {
                    if (hasGesture && _followUserLocation) {
                      setState(() => _followUserLocation = false);
                    }
                  },
                ),
                children: [
                  // OSM tiles
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.nxtride.app',
                    retinaMode: true,
                  ),

                  // ── Route polyline (filled by backend) ─────────────────
                  if (_notifier.routePoints.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: _notifier.routePoints,
                          color: _primaryBlue,
                          strokeWidth: 5,
                          borderColor: Colors.white,
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),

                  // ── Markers ────────────────────────────────────────────
                  MarkerLayer(
                    markers: [
                      // User location marker with heading arrow
                      _buildUserMarker(currentLoc),

                      // Driver markers (populated by backend)
                      ..._notifier.nearbyDrivers.map(_buildDriverMarker),
                    ],
                  ),
                ],
              ),

              // ─── Loading / Permission Error Overlay ──────────────────────
              if (_notifier.isLocating)
                _buildLoadingOverlay()
              else if (_notifier.errorMessage != null)
                _buildErrorOverlay(_notifier.errorMessage!),

              // ─── Top bar ─────────────────────────────────────────────────
              MapOverlayTopBar(
                onMenuTap: () => _openDrawer(context),
                onSearchTap: () => _openSearchBottomSheet(context),
                onNotificationTap: () {},     // TODO: open notifications
              ),

              // ─── Right-side controls (zoom + compass) ─────────────────────
              Positioned(
                right: 16,
                top: MediaQuery.of(context).padding.top + 80,
                child: _buildMapControls(),
              ),

              // ─── Bottom section ───────────────────────────────────────────
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Re-center / follow button
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16, bottom: 12),
                        child: _buildRecenterButton(),
                      ),
                    ),

                    // Search bar
                    MapSearchCard(
                      onTap: () => _openSearchBottomSheet(context),
                    ),

                    const SizedBox(height: 12),

                    // Bottom nav bar
                    NxtRideBottomNavBar(
                      currentIndex: _currentNavIndex,
                      onTap: (i) => setState(() => _currentNavIndex = i),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Marker builders ────────────────────────────────────────────────────────

  Marker _buildUserMarker(LatLng pos) {
    return Marker(
      point: pos,
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulsing accuracy ring
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _primaryBlue.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: _primaryBlue.withOpacity(0.35),
                width: 1.5,
              ),
            ),
          ),
          // Heading-aware arrow
          Transform.rotate(
            angle: _notifier.heading * math.pi / 180,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: _primaryBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.navigation_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Marker _buildDriverMarker(DriverMarker driver) {
    return Marker(
      point: driver.position,
      width: 40,
      height: 40,
      child: Transform.rotate(
        angle: driver.heading * math.pi / 180,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 6,
              )
            ],
          ),
          child: const Icon(
            Icons.directions_car_rounded,
            color: _primaryBlue,
            size: 22,
          ),
        ),
      ),
    );
  }

  // ── UI Controls ────────────────────────────────────────────────────────────

  Widget _buildMapControls() {
    return Column(
      children: [
        // Zoom in
        _MapControlButton(
          icon: Icons.add_rounded,
          onTap: () => _animateCamera(
            _lastKnownPosition,
            zoom: (_mapController.camera.zoom + 1).clamp(6, 19),
          ),
        ),
        const SizedBox(height: 8),
        // Zoom out
        _MapControlButton(
          icon: Icons.remove_rounded,
          onTap: () => _animateCamera(
            _lastKnownPosition,
            zoom: (_mapController.camera.zoom - 1).clamp(6, 19),
          ),
        ),
        const SizedBox(height: 8),
        // Compass — snap north
        _MapControlButton(
          icon: Icons.explore_outlined,
          onTap: () {
            try {
              _mapController.rotate(0);
            } catch (_) {}
          },
        ),
      ],
    );
  }

  Widget _buildRecenterButton() {
    return GestureDetector(
      onTap: () {
        setState(() => _followUserLocation = true);
        final loc = _notifier.currentLocation ?? _defaultFallback;
        _animateCamera(loc, zoom: 15);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: _followUserLocation ? _primaryBlue : Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          Icons.my_location_rounded,
          color: _followUserLocation ? Colors.white : Colors.black54,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            margin: const EdgeInsets.only(top: 70),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(color: Color(0x18000000), blurRadius: 10),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _primaryBlue,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Getting your location…',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOverlay(String message) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 70,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          border: Border.all(color: Colors.red.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 13, color: Colors.red),
              ),
            ),
            GestureDetector(
              onTap: () => Geolocator.openAppSettings(),
              child: const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 13,
                  color: _primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDrawer(BuildContext context) {
    // TODO: implement side drawer / menu
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Menu coming soon')),
    );
  }

  void _openSearchBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: 0.85,
          child: LocationSearchBottomSheet(
            userLocation: _lastKnownPosition,
          ),
        ),
      ),
    );
  }
}

// ── Shared small map control button ──────────────────────────────────────────

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapControlButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.black87, size: 22),
      ),
    );
  }
}
