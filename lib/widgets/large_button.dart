import 'package:flutter/material.dart';

class LargeButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isSecondary;

  const LargeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isSecondary 
      ? Colors.transparent 
      : (isDark ? Colors.amber : theme.colorScheme.primary);
      
    final fgColor = isSecondary 
      ? (isDark ? Colors.white : Colors.black87)
      : (isDark ? Colors.black87 : Colors.white);

    return SizedBox(
      width: double.infinity,
      height: 64,
      child: isSecondary
          ? OutlinedButton.icon(
              onPressed: isLoading ? null : onPressed,
              icon: _buildIcon(fgColor),
              label: _buildLabel(fgColor),
              style: OutlinedButton.styleFrom(
                foregroundColor: fgColor,
                side: BorderSide(color: fgColor, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            )
          : ElevatedButton.icon(
              onPressed: isLoading ? null : onPressed,
              icon: _buildIcon(fgColor),
              label: _buildLabel(fgColor),
              style: ElevatedButton.styleFrom(
                backgroundColor: bgColor,
                foregroundColor: fgColor,
                elevation: 4,
                disabledBackgroundColor: theme.colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
    );
  }

  Widget _buildIcon(Color color) {
    if (isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }
    if (icon == null) return const SizedBox.shrink();
    return Icon(icon, size: 28);
  }

  Widget _buildLabel(Color color) {
    if (isLoading) return const SizedBox.shrink();
    return Text(
      label,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: onPressed == null ? Colors.grey : color,
      ),
    );
  }
}
