import '../models/ride_model.dart';

abstract class RideRepository {
  Future<String> requestRide(RideModel ride);
  Future<void> cancelRide(String rideId);
  Stream<RideModel?> getRideStream(String rideId);
}
