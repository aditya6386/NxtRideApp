import 'package:flutter/material.dart';

/// Top overlay bar for the Home map screen.
/// Hamburger on the left, search + notification on the right.
class MapOverlayTopBar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationTap;

  const MapOverlayTopBar({
    super.key,
    required this.onMenuTap,
    required this.onSearchTap,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _MapIconButton(
              icon: Icons.menu_rounded,
              onTap: onMenuTap,
            ),
            Row(
              children: [
                _MapIconButton(
                  icon: Icons.search_rounded,
                  onTap: onSearchTap,
                ),
                const SizedBox(width: 10),
                _MapIconButton(
                  icon: Icons.notifications_none_rounded,
                  onTap: onNotificationTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable white pill button for map overlays.
class _MapIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.black87, size: 22),
      ),
    );
  }
}
