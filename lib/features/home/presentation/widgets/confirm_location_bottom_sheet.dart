import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../select_transport_screen.dart';

/// Bottom sheet shown after the user has selected both a "From" and "To" location.
class ConfirmLocationBottomSheet extends StatelessWidget {
  final String fromTitle;
  final String fromSubtitle;
  final String toTitle;
  final String toSubtitle;
  final String distance;
  /// Optional real coordinates – used for future route drawing.
  final LatLng? fromLatLng;
  final LatLng? toLatLng;

  const ConfirmLocationBottomSheet({
    super.key,
    required this.fromTitle,
    required this.fromSubtitle,
    required this.toTitle,
    required this.toSubtitle,
    required this.distance,
    this.fromLatLng,
    this.toLatLng,
  });

  static const _primaryBlue = Color(0xFF1976D2);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              // Drag handle
              Container(
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header with Close button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 24), // Spacer for centering
                    const Text(
                      'Select address',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF424242),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      splashRadius: 24,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
              const SizedBox(height: 24),

              // Timeline
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Stack(
                  children: [
                    // Dotted line connecting the two pins
                    Positioned(
                      left: 11,
                      top: 24,
                      bottom: 24,
                      child: CustomPaint(
                        painter: _DottedLinePainter(),
                      ),
                    ),
                    Column(
                      children: [
                        // From Item
                        _buildTimelineItem(
                          iconPath: Icons.location_on, // Mockup uses a red pin
                          iconColor: Colors.red.shade600,
                          title: fromTitle,
                          subtitle: fromSubtitle,
                          trailingText: null,
                        ),
                        const SizedBox(height: 32),
                        // To Item
                        _buildTimelineItem(
                          iconPath: Icons.location_on, // Mockup uses yellow, user requested blue
                          iconColor: _primaryBlue,
                          title: toTitle,
                          subtitle: toSubtitle,
                          trailingText: distance,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Confirm Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ElevatedButton(
                  onPressed: () {
                    // Close the multiple bottom sheets first
                    Navigator.pop(context); // close confirm sheet
                    Navigator.pop(context); // close search sheet
                    
                    // Navigate to the transport selection page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SelectTransportScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue, // Per user request to replace yellow
                    minimumSize: const Size.fromHeight(56),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Confirm Location',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData iconPath,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String? trailingText,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          iconPath,
          color: iconColor,
          size: 24,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF424242),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (trailingText != null) ...[
          const SizedBox(width: 12),
          Text(
            trailingText,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF616161),
            ),
          ),
        ],
      ],
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    var dashWidth = 4.0;
    var dashSpace = 4.0;
    double startY = 0;
    
    // We roughly know the space between icons is ~32 logical pixels
    double endY = 32;

    while (startY < endY) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
