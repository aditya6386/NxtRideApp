import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../domain/i_location_repository.dart';

/// Concrete GPS implementation of [ILocationRepository].
/// Uses the device's GPS via the `geolocator` package.
/// When you have a backend (e.g. WebSocket for driver tracking), create a
/// parallel implementation of [ILocationRepository] and inject it instead.
class LocationService implements ILocationRepository {
  StreamController<LatLng>? _controller;
  StreamSubscription<Position>? _positionSubscription;

  @override
  Stream<LatLng> get positionStream {
    _controller ??= StreamController<LatLng>.broadcast();
    _initStream();
    return _controller!.stream;
  }

  void _initStream() async {
    await _ensurePermission();

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // emit every 5 metres of movement
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen(
      (Position position) {
        _controller?.add(LatLng(position.latitude, position.longitude));
      },
      onError: (e) {
        _controller?.addError(e);
      },
    );
  }

  @override
  Future<LatLng> getCurrentPosition() async {
    await _ensurePermission();
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return LatLng(pos.latitude, pos.longitude);
  }

  /// Requests location permissions if not already granted.
  /// Throws [Exception] if permanently denied.
  Future<void> _ensurePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission permanently denied. Please enable it in Settings.',
      );
    }
    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied.');
    }
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _controller?.close();
    _controller = null;
  }
}
