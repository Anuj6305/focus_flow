import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final bool isImportant;
  final bool isPinned;
  final int colorValue;
  final VoidCallback? onTap;
  final VoidCallback? onStatusToggle;
  final VoidCallback? onPinToggle;
  final VoidCallback? onImportantToggle;

  const TaskCard({
    super.key,
    required this.title,
    this.isCompleted = false,
    this.isImportant = false,
    this.isPinned = false,
    this.colorValue = 0xFFFFFFFF,
    this.onTap,
    this.onStatusToggle,
    this.onPinToggle,
    this.onImportantToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    // If default white, use surface color in dark mode
    Color cardColor = Color(colorValue);
    if (isDark) {
      if (colorValue == 0xFFFFFFFF) {
        cardColor = theme.colorScheme.surfaceContainer;
      } else {
        // Darken the pastel color for dark mode
        // Mix with black to preserve hue but lower brightness
        cardColor =
            Color.lerp(Color(colorValue), Colors.black, 0.6) ??
            Color(colorValue);
      }
    }

    // Even in dark mode, if we have a colored card (which is darkened pastel),
    // light text might be better, or ensure contrast.
    // Let's stick to adaptive text color based on background luminance if possible,
    // but for now, the requirement says "Clean and readable".
    // With 0.6 mix with black, the background is quite dark. White text is safer.

    final effectiveTextColor = isCompleted
        ? theme.disabledColor
        : (isDark ? Colors.white70 : Colors.black87);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: IconButton(
          onPressed: onStatusToggle,
          icon: Icon(
            isCompleted ? Icons.check_circle : Icons.circle_outlined,
            color: isCompleted
                ? (isDark ? Colors.green[300] : Colors.green)
                : (isDark ? Colors.grey[400] : Colors.grey[700]),
            size: 28,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold, // Bold
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            decorationThickness: 2.0, // Thicker strikethrough
            color: isCompleted
                ? effectiveTextColor.withValues(alpha: 0.6)
                : effectiveTextColor, // Less faded
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                color: isPinned
                    ? (isDark ? Colors.blue[300] : Colors.blue)
                    : Colors.grey,
              ),
              onPressed: onPinToggle,
            ),
            IconButton(
              icon: Icon(
                isImportant ? Icons.star : Icons.star_outline,
                color: isImportant
                    ? (isDark ? Colors.orange[300] : Colors.orange)
                    : Colors.grey,
              ),
              onPressed: onImportantToggle,
            ),
          ],
        ),
      ),
    );
  }
}
