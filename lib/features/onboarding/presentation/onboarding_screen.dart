import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../location/presentation/enable_location_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data model for each onboarding page
// ─────────────────────────────────────────────────────────────────────────────
class _OnboardingData {
  final String title;
  final String subtitle;
  final String svgAsset;

  const _OnboardingData({
    required this.title,
    required this.subtitle,
    required this.svgAsset,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Onboarding Screen (PageView with 3 pages)
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static const _primaryBlue = Color(0xFF1976D2);
  static const _accentBlue  = Color(0xFF90CAF9);

  static const List<_OnboardingData> _pages = [
    _OnboardingData(
      title: 'Anywhere you are',
      subtitle:
          'Book a ride from wherever you are. We come to your location and get you moving instantly.',
      svgAsset: 'lib/assets/images/AnyWhereYouAre.png',
    ),
    _OnboardingData(
      title: 'At anytime',
      subtitle:
          'Available 24 hours a day, 7 days a week. Whenever you need a ride, we are just a tap away.',
      svgAsset: 'lib/assets/images/AtAnyTime.png',
    ),
    _OnboardingData(
      title: 'Book your car',
      subtitle:
          'Choose your ride, track your driver in real‑time, and arrive at your destination safely.',
      svgAsset: 'lib/assets/images/Frame 1.png',
    ),
  ];

  void _goToNext() {
    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToNext();
    }
  }

  void _navigateToNext() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const EnableLocationScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Page content ────────────────────────────────────────────────
            PageView.builder(
              controller: _controller,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                return _OnboardingPage(data: _pages[index]);
              },
            ),

            // ── Skip button ─────────────────────────────────────────────────
            Positioned(
              top: 8,
              right: 16,
              child: TextButton(
                onPressed: _navigateToNext,
                child: Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            // ── Bottom: dots + CTA button ───────────────────────────────────
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  // Animated dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? _primaryBlue : _accentBlue,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),

                  // Circular CTA button with outer ring
                  GestureDetector(
                    onTap: _goToNext,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _accentBlue, width: 3),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: _primaryBlue,
                          ),
                          child: Center(
                            child: isLast
                                ? const Text(
                                    'Go',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  )
                                : const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual page layout
// ─────────────────────────────────────────────────────────────────────────────
class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;

  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      child: Column(
        children: [
          // ── SVG Illustration (top ~52% of screen) ──────────────────────────
          SizedBox(
            height: height * 0.52,
            width: double.infinity,
            child: data.svgAsset.toLowerCase().endsWith('.svg')
                ? SvgPicture.asset(
                    data.svgAsset,
                    fit: BoxFit.contain,
                  )
                : Image.asset(
                    data.svgAsset,
                    fit: BoxFit.contain,
                  ),
          ),
          const SizedBox(height: 24),
  
          // ── Title ──────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              data.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.blue,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
  
          // ── Subtitle ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              data.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF9E9E9E),
                height: 1.6,
              ),
            ),
          ),
          // Add some bottom padding so text doesn't overlap the buttons
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}
