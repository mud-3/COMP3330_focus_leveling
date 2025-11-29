/// Neobrutalism Input Widget
///
/// A text input field styled with the neobrutalism design system.
/// Features bold styling with shadow effects.
///
/// **Features**:
/// - Label above input field
/// - Optional hint text
/// - Customizable keyboard type
/// - Support for multiline input
/// - Obscure text option for passwords
/// - Change and submit callbacks
///
/// **Usage**:
/// ```dart
/// NeoInput(
///   label: 'Task Name',
///   hint: 'Enter task name',
///   controller: _controller,
///   onChanged: (value) => print(value),
/// )
/// ```
///
/// **Common Use Cases**:
/// - Task/quest titles
/// - Time inputs
/// - Category names
/// - Search fields

import 'package:flutter/material.dart';
import '../constants/neobrutalism_theme.dart';

class NeoInput extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const NeoInput({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: NeoTheme.text,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: NeoTheme.white,
            borderRadius: NeoTheme.neoRadius,
            boxShadow: NeoTheme.neoShadow,
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: maxLines,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: const TextStyle(fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: NeoTheme.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: NeoTheme.neoRadius,
                borderSide: BorderSide(color: Colors.black, width: 3),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: NeoTheme.neoRadius,
                borderSide: BorderSide(color: Colors.black, width: 3),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: NeoTheme.neoRadius,
                borderSide: BorderSide(color: NeoTheme.primary, width: 3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
