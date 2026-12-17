import 'package:flutter/material.dart';

extension CustomStringExtension on String {

  //  "#RRGGBB" => Color(0xFFRRGGBB)
  //  "#AARRGGBB" => Color(0xAARRGGBB)
  Color get color {
    try {
      final hex = trim();
      if (hex.length < 2 || hex[0] != '#') return Colors.transparent;
      final hexStr = hex.substring(1);
      final value = int.parse(hexStr, radix: 16);
      if (hexStr.length == 6) {
        return Color.fromARGB(
            255, (value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF);
      } else if (hexStr.length == 8) {
        return Color.fromARGB((value >> 24) & 0xFF, (value >> 16) & 0xFF,
            (value >> 8) & 0xFF, value & 0xFF);
      }
      return Colors.transparent;
    } catch (_) {
      return Colors.transparent;
    }
  }

  // "HH:mm" => TimeOfDay
  TimeOfDay get timeOfDay {
    try {
      final parts = split(':');
      if (parts.length < 2) return const TimeOfDay(hour: 0, minute: 0);
      final hour = int.parse(parts[0]).clamp(0, 23);
      final minute = int.parse(parts[1]).clamp(0, 59);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return const TimeOfDay(hour: 0, minute: 0);
    }
  }

}