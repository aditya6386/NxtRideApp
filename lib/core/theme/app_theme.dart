import 'package:flutter/material.dart';

/// NxtRide global app theme — follows flutter-theming-apps skill guidelines.
/// Uses Material 3 with a blue seed color. No deprecated properties used.
class AppTheme {
  AppTheme._();

  // ── Brand Colors ────────────────────────────────────────────────────────────
  static const Color primaryBlue = Color(0xFF1976D2);   // primary action color
  static const Color accentBlue  = Color(0xFF42A5F5);   // lighter accent / ring
  static const Color bgLight     = Color(0xFFFFFFFF);   // page background
  static const Color titleColor  = Color(0xFF1A237E);   // dark navy for headings
  static const Color subtitleColor = Color(0xFF757575); // muted gray for body

  // ── Light Theme ─────────────────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: bgLight,
    appBarTheme: const AppBarThemeData(
      backgroundColor: bgLight,
      elevation: 0,
      iconTheme: IconThemeData(color: titleColor),
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: titleColor,
        letterSpacing: 0.2,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        color: subtitleColor,
        height: 1.5,
      ),
    ),
    // Use FilledButton for the prominent circular CTA
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(20),
      ),
    ),
  );
}
