import 'dart:ui' show Color;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('CustomStringExtension', () {
    group('color', () {
      test('red #FF0000 parses to Color with R=255, G=0, B=0', () {
        final color = '#FF0000'.color;
        expect(color, const Color.fromARGB(255, 255, 0, 0));
      });

      test('black #000000 parses to Color with all channels zero', () {
        final color = '#000000'.color;
        expect(color, const Color.fromARGB(255, 0, 0, 0));
      });

      test('white #FFFFFF parses to Color with all channels 255', () {
        final color = '#FFFFFF'.color;
        expect(color, const Color.fromARGB(255, 255, 255, 255));
      });

      test('lowercase hex #00ff00 parses correctly', () {
        final color = '#00ff00'.color;
        expect(color, const Color.fromARGB(255, 0, 255, 0));
      });

      test('mixed case #0a1B2c parses correctly', () {
        final color = '#0a1B2c'.color;
        expect(color, const Color.fromARGB(255, 10, 27, 44));
      });

      test('string with leading whitespace is trimmed', () {
        final color = '  #FF0000'.color;
        expect(color, const Color.fromARGB(255, 255, 0, 0));
      });

      test('8 位 hex #80FF0000 解析含 alpha', () {
        final color = '#80FF0000'.color;
        expect(color, const Color.fromARGB(128, 255, 0, 0));
      });

      test('空字符串返回 transparent', () {
        expect(''.color, Colors.transparent);
      });

      test('无 # 前缀返回 transparent', () {
        expect('FF0000'.color, Colors.transparent);
      });

      test('非法 hex 字符返回 transparent', () {
        expect('#ZZZZZZ'.color, Colors.transparent);
      });

      test('长度不足返回 transparent', () {
        expect('#FFF'.color, Colors.transparent);
      });
    });

    group('timeOfDay', () {
      test('"09:30" parses to TimeOfDay(hour: 9, minute: 30)', () {
        final tod = '09:30'.timeOfDay;
        expect(tod.hour, 9);
        expect(tod.minute, 30);
      });

      test('"00:00" parses to midnight', () {
        final tod = '00:00'.timeOfDay;
        expect(tod.hour, 0);
        expect(tod.minute, 0);
      });

      test('"23:59" parses to end of day', () {
        final tod = '23:59'.timeOfDay;
        expect(tod.hour, 23);
        expect(tod.minute, 59);
      });

      test('"12:00" parses to noon', () {
        final tod = '12:00'.timeOfDay;
        expect(tod.hour, 12);
        expect(tod.minute, 0);
      });

      test('"9:05" without leading zero parses correctly', () {
        final tod = '9:05'.timeOfDay;
        expect(tod.hour, 9);
        expect(tod.minute, 5);
      });

      test('空字符串返回 00:00', () {
        final tod = ''.timeOfDay;
        expect(tod.hour, 0);
        expect(tod.minute, 0);
      });

      test('无冒号返回 00:00', () {
        final tod = '1234'.timeOfDay;
        expect(tod.hour, 0);
        expect(tod.minute, 0);
      });

      test('非数字返回 00:00', () {
        final tod = 'ab:cd'.timeOfDay;
        expect(tod.hour, 0);
        expect(tod.minute, 0);
      });

      test('小时越界被 clamp 到 23', () {
        final tod = '25:00'.timeOfDay;
        expect(tod.hour, 23);
        expect(tod.minute, 0);
      });

      test('分钟越界被 clamp 到 59', () {
        final tod = '12:99'.timeOfDay;
        expect(tod.hour, 12);
        expect(tod.minute, 59);
      });
    });
  });
}
