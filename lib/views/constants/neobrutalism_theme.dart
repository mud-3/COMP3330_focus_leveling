import 'package:flutter/material.dart';

class NeoTheme {
  // Colors
  static const Color background = Color(0xFFE0E7FF); // Light Indigo
  static const Color primary = Color(0xFF8B5CF6); // Violet
  static const Color secondary = Color(0xFF10B981); // Emerald
  static const Color accent = Color(0xFFF43F5E); // Rose
  static const Color text = Colors.black;
  static const Color white = Colors.white;
  static const Color offWhite = Color(0xFFFDFDFD);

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
