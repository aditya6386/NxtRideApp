import 'package:cloud_firestore/cloud_firestore.dart';

enum RideStatus {
  pending,
  accepted,
  onWay,
  arrived,
  completed,
  cancelled
}

class RideModel {
  final String id;
  final String userId;
  final String? driverId;
  final RideStatus status;
  final String vehicleType;
  final String vehicleName;
  final String pickupAddress;
  final String destinationAddress;
  final double price;
  final DateTime timestamp;

  RideModel({
    required this.id,
    required this.userId,
    this.driverId,
    required this.status,
    required this.vehicleType,
    required this.vehicleName,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.price,
    required this.timestamp,
  });

  factory RideModel.fromJson(Map<String, dynamic> json, String documentId) {
    return RideModel(
      id: documentId,
      userId: json['userId'] as String? ?? '',
      driverId: json['driverId'] as String?,
      status: RideStatus.values.firstWhere(
        (e) => e.toString().contains(json['status'] as String? ?? 'pending'),
        orElse: () => RideStatus.pending,
      ),
      vehicleType: json['vehicleType'] as String? ?? '',
      vehicleName: json['vehicleName'] as String? ?? '',
      pickupAddress: json['pickupAddress'] as String? ?? '',
      destinationAddress: json['destinationAddress'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      timestamp: json['timestamp'] != null 
          ? (json['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'driverId': driverId,
      'status': status.toString().split('.').last,
      'vehicleType': vehicleType,
      'vehicleName': vehicleName,
      'pickupAddress': pickupAddress,
      'destinationAddress': destinationAddress,
      'price': price,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }

  RideModel copyWith({
    String? id,
    String? userId,
    String? driverId,
    RideStatus? status,
    String? vehicleType,
    String? vehicleName,
    String? pickupAddress,
    String? destinationAddress,
    double? price,
    DateTime? timestamp,
  }) {
    return RideModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      driverId: driverId ?? this.driverId,
      status: status ?? this.status,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleName: vehicleName ?? this.vehicleName,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      price: price ?? this.price,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
