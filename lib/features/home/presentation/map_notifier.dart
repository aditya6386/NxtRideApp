import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../domain/i_location_repository.dart';

/// Represents a nearby driver on the map.
/// Populated from backend — see [MapNotifier.setNearbyDrivers].
class DriverMarker {
  final String id;
  final LatLng position;
  final double heading; // degrees, 0 = north

  const DriverMarker({
    required this.id,
    required this.position,
    this.heading = 0,
  });
}

/// State manager for the Home map screen.
/// Uses [ChangeNotifier] for simplicity. Easy to migrate to Riverpod/Bloc.
///
/// Backend integration points are clearly marked with [TODO] comments.
class MapNotifier extends ChangeNotifier {
  final ILocationRepository _repository;
  StreamSubscription<LatLng>? _locationSub;

  MapNotifier(this._repository) {
    _init();
  }

  // ── State fields ───────────────────────────────────────────────────────────

  LatLng? _currentLocation;
  LatLng? get currentLocation => _currentLocation;

  double _heading = 0;
  double get heading => _heading;

  bool _isLocating = true;
  bool get isLocating => _isLocating;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Route polyline points.
  /// TODO: Populate from your routing backend (e.g. OSRM / Google Directions API).
  List<LatLng> _routePoints = [];
  List<LatLng> get routePoints => _routePoints;

  /// Nearby driver markers.
  /// TODO: Populate from your backend (WebSocket / REST polling).
  List<DriverMarker> _nearbyDrivers = [];
  List<DriverMarker> get nearbyDrivers => _nearbyDrivers;

  // ── Initialisation ─────────────────────────────────────────────────────────

  Future<void> _init() async {
    try {
      // One-shot: get initial position fast
      final initial = await _repository.getCurrentPosition();
      _currentLocation = initial;
      _isLocating = false;
      notifyListeners();

      // Ongoing: subscribe to position stream
      _locationSub = _repository.positionStream.listen(
        (LatLng position) {
          _currentLocation = position;
          notifyListeners();
        },
        onError: (e) {
          _errorMessage = e.toString();
          _isLocating = false;
          notifyListeners();
        },
      );
    } catch (e) {
      _errorMessage = e.toString();
      _isLocating = false;
      notifyListeners();
    }
  }

  // ── Backend integration API ────────────────────────────────────────────────

  /// Call this with route coordinates from your backend routing API.
  /// Example: `notifier.setRoutePoints(osmrResponse.geometry.coordinates)`
  void setRoutePoints(List<LatLng> points) {
    _routePoints = points;
    notifyListeners();
  }

  /// Call this with driver positions from your backend WebSocket / REST.
  /// Example: `notifier.setNearbyDrivers(socketMessage.drivers)`
  void setNearbyDrivers(List<DriverMarker> drivers) {
    _nearbyDrivers = drivers;
    notifyListeners();
  }

  /// Update compass heading (from device sensor if needed).
  void setHeading(double degrees) {
    _heading = degrees;
    notifyListeners();
  }

  /// Clears the active route (e.g. when a trip ends).
  void clearRoute() {
    _routePoints = [];
    notifyListeners();
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _locationSub?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
