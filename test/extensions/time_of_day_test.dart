import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('TimeOfDayExtension', () {
    group('hhMM', () {
      test('single-digit hour and minute are zero-padded', () {
        const tod = TimeOfDay(hour: 9, minute: 5);
        expect(tod.hhMM, '09:05');
      });

      test('midnight returns "00:00"', () {
        const tod = TimeOfDay(hour: 0, minute: 0);
        expect(tod.hhMM, '00:00');
      });

      test('end of day returns "23:59"', () {
        const tod = TimeOfDay(hour: 23, minute: 59);
        expect(tod.hhMM, '23:59');
      });

      test('noon returns "12:00"', () {
        const tod = TimeOfDay(hour: 12, minute: 0);
        expect(tod.hhMM, '12:00');
      });

      test('double-digit hour and minute are not extra-padded', () {
        const tod = TimeOfDay(hour: 15, minute: 45);
        expect(tod.hhMM, '15:45');
      });

      test('hour 0 with double-digit minute', () {
        const tod = TimeOfDay(hour: 0, minute: 30);
        expect(tod.hhMM, '00:30');
      });
    });
  });
}
