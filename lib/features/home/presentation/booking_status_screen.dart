import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/repositories/firestore_ride_repository.dart';
import '../../../domain/models/ride_model.dart';

class BookingStatusScreen extends StatefulWidget {
  final String rideId;
  final String vehicleName;

  const BookingStatusScreen({
    super.key,
    required this.rideId,
    required this.vehicleName,
  });

  @override
  State<BookingStatusScreen> createState() => _BookingStatusScreenState();
}

class _BookingStatusScreenState extends State<BookingStatusScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final _rideRepo = FirestoreRideRepository();
  static const _primaryBlue = Color(0xFF1976D2);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ride Status',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<RideModel?>(
        stream: _rideRepo.getRideStream(widget.rideId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _primaryBlue));
          }

          final ride = snapshot.data;
          if (ride == null) {
            return const Center(child: Text('Ride not found or cancelled.'));
          }

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (ride.status == RideStatus.pending) ...[
                  _buildSearchingUI(),
                ] else if (ride.status == RideStatus.accepted) ...[
                  _buildAcceptedUI(ride),
                ] else ...[
                  _buildStatusUI(ride),
                ],
                const SizedBox(height: 48),
                if (ride.status == RideStatus.pending)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        await _rideRepo.cancelRide(widget.rideId);
                        if (mounted) Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel Ride', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchingUI() {
    return Column(
      children: [
        ScaleTransition(
          scale: Tween(begin: 1.0, end: 1.2).animate(
            CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
          ),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _primaryBlue.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: _primaryBlue, width: 2),
            ),
            child: const Icon(Icons.directions_car_rounded, size: 60, color: _primaryBlue),
          ),
        ),
        const SizedBox(height: 40),
        const Text(
          'Searching for drivers...',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          'Connecting you with the nearest ${widget.vehicleName}',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildAcceptedUI(RideModel ride) {
    return Column(
      children: [
        const Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
        const SizedBox(height: 24),
        const Text(
          'Driver is on the way!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              const CircleAvatar(radius: 30, child: Icon(Icons.person)),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('John Doe (Mock)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    Text('White Mustang • ABC-123', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.phone, color: _primaryBlue),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusUI(RideModel ride) {
    String message = 'Processing...';
    IconData icon = Icons.info_outline;
    Color color = _primaryBlue;

    switch (ride.status) {
      case RideStatus.onWay:
        message = 'Driver is picking you up';
        icon = Icons.map;
        break;
      case RideStatus.arrived:
        message = 'Driver has arrived!';
        icon = Icons.notifications_active;
        color = Colors.orange;
        break;
      case RideStatus.completed:
        message = 'Ride Completed';
        icon = Icons.emoji_emotions_outlined;
        color = Colors.green;
        break;
      default:
        break;
    }

    return Column(
      children: [
        Icon(icon, color: color, size: 80),
        const SizedBox(height: 24),
        Text(
          message,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
