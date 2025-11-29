/// Neobrutalism Card Widget
///
/// A container widget styled with the neobrutalism design system.
/// Used for grouping content with a bold, bordered appearance.
///
/// **Features**:
/// - Thick black border
/// - Hard shadow effect
/// - Optional tap interaction
/// - Customizable size and colors
/// - Default white background
///
/// **Usage**:
/// ```dart
/// NeoCard(
///   padding: EdgeInsets.all(16),
///   child: Text('Card content'),
///   onTap: () => print('Card tapped'),
/// )
/// ```
///
/// **Common Use Cases**:
/// - Task/quest cards
/// - Content containers
/// - Interactive panels
/// - Information displays

import 'package:flutter/material.dart';
import '../constants/neobrutalism_theme.dart';

class NeoCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const NeoCard({
    super.key,
    required this.child,
    this.color,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? NeoTheme.white,
        borderRadius: NeoTheme.neoRadius,
        border: NeoTheme.neoBorder,
        boxShadow: NeoTheme.neoShadow,
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }
}
