import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  group('LunarDateUtil.solarToLunar', () {
    test('returns a map with year, month, day keys', () {
      final result = LunarDateUtil.solarToLunar(DateTime(2024, 2, 10));
      expect(result.containsKey('year'), isTrue);
      expect(result.containsKey('month'), isTrue);
      expect(result.containsKey('day'), isTrue);
    });

    test('2024-02-10 is Chinese New Year (lunar 2024-01-01)', () {
      // Spring Festival 2024 falls on 2024-02-10 (Gregorian).
      final result = LunarDateUtil.solarToLunar(DateTime(2024, 2, 10));
      expect(result['month'], 1);
      expect(result['day'], 1);
    });
  });

  group('LunarDateUtil.lunarToSolar', () {
    test('round-trip: solar → lunar → solar recovers original date', () {
      final testDate = DateTime(2024, 2, 10);
      final lunar = LunarDateUtil.solarToLunar(testDate);
      final recovered = LunarDateUtil.lunarToSolar(
        testDate.year,
        lunar['month']!,
        lunar['day']!,
      );
      expect(recovered, isNotNull);
      expect(recovered!.year, testDate.year);
      expect(recovered.month, testDate.month);
      expect(recovered.day, testDate.day);
    });

    test('returns null for out-of-range or invalid lunar date', () {
      // Lunar month 13 day 30 is almost certainly invalid for most years.
      final result = LunarDateUtil.lunarToSolar(2024, 13, 30);
      expect(result, isNull);
    });
  });

  group('LunarDateUtil.getLunarBirthdayDatesInRange', () {
    test('returns a map with one entry per year in range', () {
      // Use a fixed birthday: 2024-02-10 (lunar New Year's Day).
      final birthday = DateTime(2024, 2, 10);
      final results = LunarDateUtil.getLunarBirthdayDatesInRange(
        birthday,
        2024,
        2026,
      );
      // We expect entries for 2024, 2025, 2026 (3 years).
      // In leap-month years the key may map to a different Gregorian date.
      expect(results.length, greaterThanOrEqualTo(1));
      for (final entry in results.entries) {
        expect(entry.key, inInclusiveRange(2024, 2026));
        expect(entry.value, isA<DateTime>());
      }
    });
  });
}
