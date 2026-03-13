import 'package:flutter/material.dart';

class FontSampleText extends StatelessWidget {
  final double fontSize;
  final String text;
  final bool isBold;

  const FontSampleText({
    super.key,
    required this.fontSize,
    this.text = "The quick brown fox jumps over the lazy dog.",
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    // Determine the exact scaling behavior. We want the user to see the absolute
    // logical font size unaffected by the device's current display settings.
    
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          // ignore: deprecated_member_use
          textScaler: TextScaler.noScaling, // Forces exact logical pixels despite system settings
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: Theme.of(context).textTheme.bodyLarge?.color,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}
