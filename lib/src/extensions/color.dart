
import 'dart:ui';

extension ColorExtension on Color {

  //  Color(0xFF000000) => #000000
  String get hex {
    return '#${toARGB32().toRadixString(16).substring(2)}';
  }

  /// Convert the color to a darken color based on the [percent]
  Color darken([int percent = 40]) {
    assert(1 <= percent && percent <= 100);
    final value = 1 - percent / 100;
    final ri = _floatToInt8(r);
    final gi = _floatToInt8(g);
    final bi = _floatToInt8(b);
    return Color.fromARGB(
      _floatToInt8(a),
      (ri * value).round().clamp(0, 255),
      (gi * value).round().clamp(0, 255),
      (bi * value).round().clamp(0, 255),
    );
  }

  Color lighten([int percent = 40]) {
    assert(1 <= percent && percent <= 100);
    final value = percent / 100;
    final ri = _floatToInt8(r);
    final gi = _floatToInt8(g);
    final bi = _floatToInt8(b);
    return Color.fromARGB(
      _floatToInt8(a),
      (ri + (255 - ri) * value).round().clamp(0, 255),
      (gi + (255 - gi) * value).round().clamp(0, 255),
      (bi + (255 - bi) * value).round().clamp(0, 255),
    );
  }

  Color avg(Color other) {
    final red = (_floatToInt8(r) + _floatToInt8(other.r)) ~/ 2;
    final green = (_floatToInt8(g) + _floatToInt8(other.g)) ~/ 2;
    final blue = (_floatToInt8(b) + _floatToInt8(other.b)) ~/ 2;
    final alpha = (_floatToInt8(a) + _floatToInt8(other.a)) ~/ 2;
    return Color.fromARGB(alpha, red, green, blue);
  }

  // Int color components were deprecated in Flutter 3.27.0.
  // This method is used to convert the new double color components to the
  // old int color components.
  //
  // Taken from the Color class.
  int _floatToInt8(double x) {
    return (x * 255.0).round() & 0xff;
  }

}