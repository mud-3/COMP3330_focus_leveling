import 'package:flutter/material.dart';

class NeoTheme {
  // Core Colors
  static const Color background = Color(0xFFF0F3F8);
  static const Color primary = Color(0xFF4A6FA5);
  static const Color secondary = Colors.green;
  static const Color accent = Colors.red;

  // Text and Neutrals
  static const Color text = Colors.black;
  static const Color white = Colors.white;
  static const Color offWhite = Color(
    0xFFFAFAFA,
  ); // Subtle off-white for cards or subtle contrasts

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
    fontFamily: 'Inter',
    color: text,
    fontWeight: FontWeight.bold,
  );
}
