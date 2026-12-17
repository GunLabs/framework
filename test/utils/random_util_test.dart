import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('RandomUtil.nextInt', () {
    test('returns value within default range [0, 100)', () {
      for (var i = 0; i < 50; i++) {
        final value = RandomUtil.nextInt();
        expect(value, greaterThanOrEqualTo(0));
        expect(value, lessThan(100));
      }
    });

    test('returns value within custom range [min, max)', () {
      for (var i = 0; i < 50; i++) {
        final value = RandomUtil.nextInt(min: 10, max: 20);
        expect(value, greaterThanOrEqualTo(10));
        expect(value, lessThan(20));
      }
    });

    test('throws ArgumentError when min equals max', () {
      expect(() => RandomUtil.nextInt(min: 5, max: 5), throwsArgumentError);
    });

    test('throws ArgumentError when min is greater than max', () {
      expect(() => RandomUtil.nextInt(min: 10, max: 5), throwsArgumentError);
    });
  });

  group('RandomUtil.nextColor', () {
    test('returns a Color instance', () {
      final color = RandomUtil.nextColor();
      expect(color, isA<Color>());
    });

    test('has fully opaque alpha channel', () {
      for (var i = 0; i < 20; i++) {
        final color = RandomUtil.nextColor();
        // Color.fromRGBO with opacity 1 produces alpha = 0xFF (255)
        expect(color.a, equals(1.0));
      }
    });
  });

  group('RandomUtil.randomString', () {
    test('returns string of the requested length', () {
      expect(RandomUtil.randomString(0).length, equals(0));
      expect(RandomUtil.randomString(1).length, equals(1));
      expect(RandomUtil.randomString(10).length, equals(10));
      expect(RandomUtil.randomString(50).length, equals(50));
    });

    test('contains only lowercase letters and digits', () {
      final pattern = RegExp(r'^[a-z0-9]*$');
      for (var i = 0; i < 20; i++) {
        final s = RandomUtil.randomString(30);
        expect(s, matches(pattern));
      }
    });

    test('two calls produce different strings', () {
      final a = RandomUtil.randomString(20);
      final b = RandomUtil.randomString(20);
      expect(a, isNot(equals(b)));
    });
  });
}
