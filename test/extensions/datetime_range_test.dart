import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('DatetimeRangeExt', () {
    group('list', () {
      test('single-day range returns one element', () {
        final date = DateTime(2026, 3, 10);
        final range = DateTimeRange(start: date, end: date);
        final days = range.list;
        expect(days, hasLength(1));
        expect(days.first, date);
      });

      test('three-day range returns three elements', () {
        final range = DateTimeRange(
          start: DateTime(2026, 1, 1),
          end: DateTime(2026, 1, 3),
        );
        final days = range.list;
        expect(days, hasLength(3));
        expect(days[0], DateTime(2026, 1, 1));
        expect(days[1], DateTime(2026, 1, 2));
        expect(days[2], DateTime(2026, 1, 3));
      });

      test('range spanning month boundary', () {
        final range = DateTimeRange(
          start: DateTime(2026, 1, 30),
          end: DateTime(2026, 2, 2),
        );
        final days = range.list;
        expect(days, hasLength(4));
        expect(days[0], DateTime(2026, 1, 30));
        expect(days[1], DateTime(2026, 1, 31));
        expect(days[2], DateTime(2026, 2, 1));
        expect(days[3], DateTime(2026, 2, 2));
      });

      test('range spanning year boundary', () {
        final range = DateTimeRange(
          start: DateTime(2025, 12, 31),
          end: DateTime(2026, 1, 2),
        );
        final days = range.list;
        expect(days, hasLength(3));
        expect(days[0], DateTime(2025, 12, 31));
        expect(days[1], DateTime(2026, 1, 1));
        expect(days[2], DateTime(2026, 1, 2));
      });

      test('leap year Feb 28 to Mar 1', () {
        // 2024 is a leap year
        final range = DateTimeRange(
          start: DateTime(2024, 2, 28),
          end: DateTime(2024, 3, 1),
        );
        final days = range.list;
        expect(days, hasLength(3));
        expect(days[1], DateTime(2024, 2, 29));
      });

      test('full week returns seven elements', () {
        final range = DateTimeRange(
          start: DateTime(2026, 3, 2),
          end: DateTime(2026, 3, 8),
        );
        final days = range.list;
        expect(days, hasLength(7));
      });
    });
  });
}
