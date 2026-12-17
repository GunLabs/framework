import 'package:flutter/material.dart';

/// Returns an appropriate foreground colour for a CTA (call-to-action) button.
///
/// - Light theme → white foreground (readable on a saturated primary button).
/// - Dark theme  → black foreground (higher contrast on a bright primary).
Color ctaForegroundColor(BuildContext context) {
  final Brightness brightness = Theme.of(context).brightness;
  return brightness == Brightness.dark ? Colors.black : Colors.white;
}
