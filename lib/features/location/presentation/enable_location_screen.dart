import 'package:flutter/material.dart';
import '../../auth/presentation/welcome_screen.dart';

class EnableLocationScreen extends StatelessWidget {
  const EnableLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Background: Map Illustration ──────────────────────────────────
          const Positioned.fill(
            child: _MapBackground(),
          ),

          // ── Central Request Card ──────────────────────────────────────────
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Location Pin with Ripple Effects
                    const _LocationRippleIllustration(),
                    const SizedBox(height: 40),

                    // Title
                    const Text(
                      'Enable your location',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D2D2D),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Subtitle
                    Text(
                      'Choose your location to start find the request around you',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Primary Button: Use my location
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                          );
                        },
                        child: const Text(
                          'Use my location',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Secondary Button: Skip for now
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                        );
                      },
                      child: Text(
                        'Skip for now',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[400],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Map Background Illustration
// ─────────────────────────────────────────────────────────────────────────────
class _MapBackground extends StatelessWidget {
  const _MapBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Stack(
        children: [
          // Just some abstract lines representing roads
          for (int i = 0; i < 15; i++)
            Positioned(
              left: (i * 100) % 500 - 50,
              top: (i * 150) % 1000 - 100,
              child: Transform.rotate(
                angle: i % 2 == 0 ? 0.5 : -0.7,
                child: Container(
                  width: 600,
                  height: 40,
                  color: Colors.white,
                ),
              ),
            ),
          // Some green "park" areas
          Positioned(
            bottom: 40,
            left: 20,
            child: Container(
              width: 150,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: 40,
            child: Container(
              width: 100,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Location Ripple Illustration
// ─────────────────────────────────────────────────────────────────────────────
class _LocationRippleIllustration extends StatelessWidget {
  const _LocationRippleIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Ripple layers
        for (int i = 1; i <= 3; i++)
          Container(
            width: 100 + (i * 30),
            height: 100 + (i * 30),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2196F3).withValues(alpha: 0.1 / i),
              border: Border.all(
                color: const Color(0xFF2196F3).withValues(alpha: 0.2 / i),
                width: 1.5,
              ),
            ),
          ),
        // Central Golden Circle
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF2196F3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2196F3).withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
        ),
        // Pin Icon
        const Icon(
          Icons.location_on,
          color: Color(0xFF2D2D2D),
          size: 36,
        ),
      ],
    );
  }
}
