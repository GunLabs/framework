import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('DateTimeExt format getters', () {
    // 2023-01-15 09:30:45 — month and day need padding
    final dt = DateTime(2023, 1, 15, 9, 30, 45);

    test('yyyyMM pads single-digit month', () {
      expect(dt.yyyyMM, '2023-01');
    });

    test('yyyyMM with double-digit month', () {
      final nov = DateTime(2023, 11, 5);
      expect(nov.yyyyMM, '2023-11');
    });

    test('yyyyMMdd pads month and day', () {
      expect(dt.yyyyMMdd, '2023-01-15');
    });

    test('yyyyMMdd pads single-digit day', () {
      final d = DateTime(2023, 3, 5);
      expect(d.yyyyMMdd, '2023-03-05');
    });

    test('mmDD pads month and day', () {
      expect(dt.mmDD, '01-15');
    });

    test('mmDD with double-digit month', () {
      final d = DateTime(2023, 12, 9);
      expect(d.mmDD, '12-09');
    });

    test('hhMM pads single-digit hour', () {
      expect(dt.hhMM, '09:30');
    });

    test('hhMM with double-digit hour', () {
      final d = DateTime(2023, 1, 1, 14, 5);
      expect(d.hhMM, '14:05');
    });

    test('hms pads hour, minute, second', () {
      expect(dt.hms, '09:30:45');
    });

    test('hms with all single-digit components', () {
      final d = DateTime(2023, 1, 1, 1, 2, 3);
      expect(d.hms, '01:02:03');
    });

    test('yyyyMMdd\$hhMMss full datetime', () {
      expect(dt.yyyyMMdd$hhMMss, '2023-01-15 09:30:45');
    });

    test('yyyyMMdd\$hhMMss pads all fields', () {
      final d = DateTime(2023, 2, 3, 4, 5, 6);
      expect(d.yyyyMMdd$hhMMss, '2023-02-03 04:05:06');
    });

    test('yyyyMM\$weekIndex computes week index', () {
      // 2023-01-15 is a Sunday (weekday 7).
      // weekIndex = (15 + 6 - 7) ~/ 7 = 14 ~/ 7 = 2
      expect(dt.yyyyMM$weekIndex, '2023-01-2');
    });

    test('yyyyMM\$weekIndex for first days of month', () {
      // 2023-01-01 is a Sunday (weekday 7).
      // weekIndex = (1 + 6 - 7) ~/ 7 = 0 ~/ 7 = 0
      final d = DateTime(2023, 1, 1);
      expect(d.yyyyMM$weekIndex, '2023-01-0');
    });

    test('yyyyMM\$weekIndex for a Monday', () {
      // 2023-01-02 is a Monday (weekday 1).
      // weekIndex = (2 + 6 - 1) ~/ 7 = 7 ~/ 7 = 1
      final d = DateTime(2023, 1, 2);
      expect(d.yyyyMM$weekIndex, '2023-01-1');
    });
  });

  group('DateTimeExt.isSameDay', () {
    final dt = DateTime(2023, 1, 15, 9, 30, 45);

    test('returns true for same day with different time', () {
      expect(dt.isSameDay(DateTime(2023, 1, 15, 23, 59, 59)), isTrue);
    });

    test('returns true for exact same DateTime', () {
      expect(dt.isSameDay(DateTime(2023, 1, 15, 9, 30, 45)), isTrue);
    });

    test('returns false for different day', () {
      expect(dt.isSameDay(DateTime(2023, 1, 16)), isFalse);
    });

    test('returns false for different month', () {
      expect(dt.isSameDay(DateTime(2023, 2, 15)), isFalse);
    });

    test('returns false for different year', () {
      expect(dt.isSameDay(DateTime(2024, 1, 15)), isFalse);
    });

    test('returns false for null', () {
      expect(dt.isSameDay(null), isFalse);
    });
  });

  group('DateTimeExt.isInRange', () {
    final rangeStart = DateTime(2023, 1, 10);
    final rangeEnd = DateTime(2023, 1, 20);
    final range = DateTimeRange(start: rangeStart, end: rangeEnd);

    test('returns true when inside range', () {
      final dt = DateTime(2023, 1, 15);
      expect(dt.isInRange(range), isTrue);
    });

    test('returns true on start boundary', () {
      expect(rangeStart.isInRange(range), isTrue);
    });

    test('returns true on end boundary', () {
      expect(rangeEnd.isInRange(range), isTrue);
    });

    test('returns false before range', () {
      final dt = DateTime(2023, 1, 9, 23, 59, 59);
      expect(dt.isInRange(range), isFalse);
    });

    test('returns false after range', () {
      final dt = DateTime(2023, 1, 20, 0, 0, 1);
      expect(dt.isInRange(range), isFalse);
    });
  });
}
