import 'package:flutter/material.dart';

class NeoTheme {
// Core Colors
  static const Color background = Color(0xFFF3E8FF); // Soft light purple for a calm, open canvas
  static const Color primary = Color(0xFF7C3AED); // Bold violet for main actions (e.g., buttons, nav bars)
  static const Color secondary = Color(0xFF22C55E); // Vibrant green for secondary elements (e.g., progress bars, tags)
  static const Color accent = Colors.red; // Energetic amber yellow for highlights (e.g., icons, notifications)

  // Text and Neutrals
  static const Color text = Color(0xFF1F2937); // Dark gray for readability on light backgrounds
  static const Color white = Colors.white;
  static const Color offWhite = Color(0xFFFAFAFA); // Subtle off-white for cards or subtle contrasts

  // Styles
  static Border neoBorder = Border.all(color: Colors.black, width: 3);
  static BorderRadius neoRadius = BorderRadius.circular(12);

  static List<BoxShadow> neoShadow = [
    const BoxShadow(color: Colors.black, offset: Offset(4, 4), blurRadius: 0),
  ];

  static List<BoxShadow> neoPressedShadow = [
    const BoxShadow(color: Colors.black, offset: Offset(0, 0), blurRadius: 0),
  ];

  static TextStyle neoTextTheme = const TextStyle(
    fontFamily: 'Inter', // Assuming default font or system font for now
    color: text,
    fontWeight: FontWeight.bold,
  );
}
