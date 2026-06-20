import 'package:intl/intl.dart';

/// Utility helper functions for the NearHelp app.

/// Format a DateTime to a readable string
String formatDateTime(DateTime dt) {
  return DateFormat('MMM d, yyyy • h:mm a').format(dt);
}

/// Format a date only
String formatDate(DateTime dt) {
  return DateFormat('MMM d, yyyy').format(dt);
}

/// Format a time only
String formatTime(DateTime dt) {
  return DateFormat('h:mm a').format(dt);
}

/// Get initials from a name (e.g., "John Doe" → "JD")
String getInitials(String name) {
  if (name.isEmpty) return '?';
  final parts = name.trim().split(' ');
  if (parts.length == 1) return parts[0][0].toUpperCase();
  return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
}

/// Truncate a string to max length with ellipsis
String truncate(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength)}...';
}

/// Format price with dollar sign
String formatPrice(double price) {
  return '\$${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}';
}
