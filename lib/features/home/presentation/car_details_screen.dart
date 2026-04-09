import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../domain/models/vehicle_model.dart';
import '../../../domain/models/ride_model.dart';
import '../../../data/repositories/firestore_ride_repository.dart';
import 'booking_status_screen.dart';

class CarDetailsScreen extends StatelessWidget {
  final VehicleModel vehicle;

  const CarDetailsScreen({
    super.key,
    required this.vehicle,
  });

  static const _primaryBlue = Color(0xFF1976D2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 100,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Row(
            children: [
              SizedBox(width: 16),
              Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
              SizedBox(width: 4),
              Text(
                'Back',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                   Text(
                    vehicle.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${vehicle.rating} (${vehicle.reviewsCount} reviews)',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Image Slider Placeholder
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        color: Colors.grey.shade400,
                        onPressed: () {},
                      ),
                      Expanded(
                        child: vehicle.imageUrl.startsWith('http')
                            ? Image.network(
                                vehicle.imageUrl,
                                height: 140,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.directions_car_rounded,
                                  size: 160,
                                  color: Colors.blueGrey,
                                ),
                              )
                            : Image.asset(
                                vehicle.imageUrl,
                                height: 140,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.directions_car_rounded,
                                  size: 160,
                                  color: Colors.blueGrey,
                                ),
                              ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios_rounded),
                        color: Colors.grey.shade400,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  const Text(
                    'Specifications',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF424242),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Grid of 4 boxes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSpecBox(Icons.battery_charging_full_rounded, 'Max. power', vehicle.maxPower),
                      _buildSpecBox(Icons.local_gas_station_rounded, 'Fuel', vehicle.fuelEfficiency),
                      _buildSpecBox(Icons.speed_rounded, 'Max. speed', vehicle.maxSpeed),
                      _buildSpecBox(Icons.timer_outlined, '0-60mph', vehicle.acceleration),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  const Text(
                    'Car features',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF424242),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureRow('Model', vehicle.name),
                  _buildFeatureRow('Capacity', vehicle.capacity),
                  _buildFeatureRow('Color', vehicle.color),
                  _buildFeatureRow('Fuel type', vehicle.fuelType),
                  _buildFeatureRow('Gear type', vehicle.gearType),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          
          // Bottom fixed buttons
          Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom == 0 
                  ? 24 
                  : MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _primaryBlue, width: 1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Book later',
                      style: TextStyle(
                        color: _primaryBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final uid = FirebaseAuth.instance.currentUser?.uid;
                      if (uid == null) return;

                      final ride = RideModel(
                        id: '', // Auto-generated by Firestore
                        userId: uid,
                        status: RideStatus.pending,
                        vehicleType: vehicle.category,
                        vehicleName: vehicle.name,
                        pickupAddress: 'Current Location', // Placeholder
                        destinationAddress: 'Main Street, City Center', // Placeholder
                        price: 25.50, // Placeholder
                        timestamp: DateTime.now(),
                      );

                      final rideId = await FirestoreRideRepository().requestRide(ride);

                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingStatusScreen(
                              rideId: rideId,
                              vehicleName: vehicle.name,
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryBlue,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Ride Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecBox(IconData icon, String title, String subtitle) {
    return Container(
      width: 78,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _primaryBlue.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: const Color(0xFF616161)),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF616161),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String key, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _primaryBlue.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            key,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF616161),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF424242),
            ),
          ),
        ],
      ),
    );
  }
}
