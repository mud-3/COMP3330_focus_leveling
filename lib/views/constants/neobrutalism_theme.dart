/// Neobrutalism Theme
///
/// Defines the neobrutalism design system for the Focus Leveling app.
/// Neobrutalism is characterized by bold colors, thick borders, and hard shadows.
///
/// **Design Principles**:
/// - Bold, contrasting colors
/// - Thick black borders (3px)
/// - Hard shadows with no blur (offset 4,4)
/// - Sharp corners (12px radius)
/// - High visual impact
///
/// **Usage**:
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     border: NeoTheme.neoBorder,
///     borderRadius: NeoTheme.neoRadius,
///     boxShadow: NeoTheme.neoShadow,
///   ),
/// )
/// ```
import 'package:flutter/material.dart';

class NeoTheme {
  // ==================== Core Colors ====================

  /// Primary background color - light blue-grey
  static const Color background = Color(0xFFF0F3F8);

  /// Primary brand color - blue
  static const Color primary = Color(0xFF4A6FA5);

  /// Secondary accent color - green (for success states)
  static const Color secondary = Colors.green;

  /// Accent color - red (for warnings and important actions)
  static const Color accent = Colors.red;

  // ==================== Text and Neutrals ====================

  /// Primary text color - pure black for maximum contrast
  static const Color text = Colors.black;

  /// White color for text on dark backgrounds
  static const Color white = Colors.white;

  /// Subtle off-white for cards and subtle contrasts
  static const Color offWhite = Color(0xFFFAFAFA);

  // ==================== Neobrutalism Styles ====================

  /// Standard neobrutalism border - 3px solid black
  static Border neoBorder = Border.all(color: Colors.black, width: 3);

  /// Standard border radius - 12px for slight softening
  static BorderRadius neoRadius = BorderRadius.circular(12);

  /// Standard neobrutalism shadow - hard shadow with no blur, offset 4px down and right
  static List<BoxShadow> neoShadow = [
    const BoxShadow(color: Colors.black, offset: Offset(4, 4), blurRadius: 0),
  ];

  /// Pressed state shadow - no offset for "pressed in" effect
  static List<BoxShadow> neoPressedShadow = [
    const BoxShadow(color: Colors.black, offset: Offset(0, 0), blurRadius: 0),
  ];

  /// Standard text theme - Inter font, bold weight, black color
  static TextStyle neoTextTheme = const TextStyle(
    fontFamily: 'Inter',
    color: text,
    fontWeight: FontWeight.bold,
  );
}
