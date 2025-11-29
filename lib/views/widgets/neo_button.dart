/// Neobrutalism Button Widget
///
/// A custom button widget following the neobrutalism design system.
/// Features a bold appearance with thick borders and hard shadows.
///
/// **Features**:
/// - Press animation (button moves down-right and shadow disappears)
/// - Optional icon support
/// - Customizable colors
/// - Automatic text overflow handling
///
/// **Usage**:
/// ```dart
/// NeoButton(
///   label: 'Click Me',
///   onPressed: () => print('Clicked'),
///   color: NeoTheme.primary,
///   icon: Icons.add,
/// )
/// ```
///
/// **Visual Behavior**:
/// - Normal state: Shadow offset (4,4)
/// - Pressed state: Button translates (4,4), shadow offset (0,0)
/// - Creates a "pressed into screen" effect
import 'package:flutter/material.dart';
import '../constants/neobrutalism_theme.dart';

class NeoButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? textColor;
  final IconData? icon;

  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.textColor,
    this.icon,
  });

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: _isPressed
            ? Matrix4.translationValues(4, 4, 0)
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: widget.color ?? NeoTheme.primary,
          borderRadius: NeoTheme.neoRadius,
          border: NeoTheme.neoBorder,
          boxShadow: _isPressed
              ? NeoTheme.neoPressedShadow
              : NeoTheme.neoShadow,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                size: 20,
                color: widget.textColor ?? Colors.white,
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: widget.textColor ?? Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
