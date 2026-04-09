import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/ride_model.dart';
import '../../domain/repositories/ride_repository.dart';

class FirestoreRideRepository implements RideRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<String> requestRide(RideModel ride) async {
    final docRef = await _firestore.collection('rides').add(ride.toJson());
    return docRef.id;
  }

  @override
  Future<void> cancelRide(String rideId) async {
    await _firestore.collection('rides').doc(rideId).update({
      'status': RideStatus.cancelled.toString().split('.').last,
    });
  }

  @override
  Stream<RideModel?> getRideStream(String rideId) {
    return _firestore
        .collection('rides')
        .doc(rideId)
        .snapshots()
        .map((doc) => doc.exists && doc.data() != null 
            ? RideModel.fromJson(doc.data()!, doc.id) 
            : null);
  }
}
