import 'package:latlong2/latlong.dart';

/// Abstract contract for location data.
/// Swap the concrete implementation to plug in a backend (WebSocket, REST, etc.)
/// without touching any UI code.
abstract class ILocationRepository {
  /// A continuous stream of the user's current position.
  /// Replace with a backend stream (e.g. WebSocket) when ready.
  Stream<LatLng> get positionStream;

  /// One-shot fetch of current position (used on first load).
  Future<LatLng> getCurrentPosition();

  /// Dispose any resources held by this repository.
  void dispose();
}
