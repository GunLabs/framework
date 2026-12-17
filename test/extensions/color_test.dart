import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('ColorExtension', () {
    group('hex', () {
      test('black returns #000000', () {
        expect(const Color(0xFF000000).hex, '#000000');
      });

      test('red returns #ff0000', () {
        expect(const Color(0xFFFF0000).hex, '#ff0000');
      });

      test('white returns #ffffff', () {
        expect(const Color(0xFFFFFFFF).hex, '#ffffff');
      });
    });

    group('darken', () {
      test('white darkened produces a darker color', () {
        const white = Color(0xFFFFFFFF);
        final darkened = white.darken();
        // Default 40% darken: 255 * 0.6 = 153
        expect(darkened.r, lessThan(white.r));
        expect(darkened.g, lessThan(white.g));
        expect(darkened.b, lessThan(white.b));
      });

      test('black stays black', () {
        const black = Color(0xFF000000);
        final darkened = black.darken();
        expect(darkened, black);
      });

      test('custom percent', () {
        const white = Color(0xFFFFFFFF);
        final darkened10 = white.darken(10);
        final darkened80 = white.darken(80);
        // A higher percent should produce a darker (lower channel) result.
        expect(darkened80.r, lessThan(darkened10.r));
      });
    });

    group('lighten', () {
      test('black lightened produces a lighter color', () {
        const black = Color(0xFF000000);
        final lightened = black.lighten();
        expect(lightened.r, greaterThan(black.r));
        expect(lightened.g, greaterThan(black.g));
        expect(lightened.b, greaterThan(black.b));
      });

      test('white stays white', () {
        const white = Color(0xFFFFFFFF);
        final lightened = white.lighten();
        expect(lightened, white);
      });

      test('custom percent', () {
        const black = Color(0xFF000000);
        final lightened10 = black.lighten(10);
        final lightened80 = black.lighten(80);
        // A higher percent should produce a lighter (higher channel) result.
        expect(lightened80.r, greaterThan(lightened10.r));
      });
    });

    group('avg', () {
      test('average of black and white is gray', () {
        const black = Color(0xFF000000);
        const white = Color(0xFFFFFFFF);
        final gray = black.avg(white);
        // (0 + 255) ~/ 2 == 127
        final grayR = (gray.r * 255.0).round();
        final grayG = (gray.g * 255.0).round();
        final grayB = (gray.b * 255.0).round();
        expect(grayR, closeTo(127, 1));
        expect(grayG, closeTo(127, 1));
        expect(grayB, closeTo(127, 1));
      });
    });
  });
}
