import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/vehicle_model.dart';
import '../../domain/repositories/vehicle_repository.dart';

class FirestoreVehicleRepository implements VehicleRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<VehicleModel>> getAllVehicles() async {
    final querySnap = await _firestore.collection('vehicles').get();
    return querySnap.docs
        .map((doc) => VehicleModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<VehicleModel>> getVehiclesByCategory(String category) async {
    final querySnap = await _firestore
        .collection('vehicles')
        .where('category', isEqualTo: category)
        .get();
    return querySnap.docs
        .map((doc) => VehicleModel.fromJson(doc.data(), doc.id))
        .toList();
  }
}
