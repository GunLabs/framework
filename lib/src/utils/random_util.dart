import 'dart:math';
import 'dart:ui';


class RandomUtil {

  /// 生成一个随机整数
  static int nextInt({ int min = 0, int max = 100 }) {
    // var x = Random().nextInt(max) + min;
    // return x.floor();
    if (min >= max) {
      throw ArgumentError('min should be less than max');
    }
    return Random().nextInt(max - min) + min;
  }

  static Color nextColor() {
    return Color.fromRGBO(
        nextInt(max: 255),
        nextInt(max: 255),
        nextInt(max: 255),
        1
    );
  }

  static String randomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      buffer.write(chars[random.nextInt(chars.length)]);
    }
    return buffer.toString();
  }

}