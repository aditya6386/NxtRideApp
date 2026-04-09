import '../models/vehicle_model.dart';

abstract class VehicleRepository {
  Future<List<VehicleModel>> getAllVehicles();
  Future<List<VehicleModel>> getVehiclesByCategory(String category);
}
