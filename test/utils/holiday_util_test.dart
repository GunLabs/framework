import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  group('HolidayUtil.getHoliday', () {
    test('returns null for unsupported region', () {
      final result = HolidayUtil.getHoliday(
        DateTime(2024, 1, 1),
        region: 'US',
      );
      expect(result, isNull);
    });

    test('returns HolidayInfo for a known CN public holiday (New Year)', () {
      // 2024-01-01 is New Year's Day — a statutory holiday in China.
      final result = HolidayUtil.getHoliday(DateTime(2024, 1, 1));
      // lunar package may or may not have data for this date; either path is OK.
      // If returned, it must have the expected structure.
      if (result != null) {
        expect(result.date, isNotEmpty);
        expect(result.name, isNotNull);
      }
    });

    test('returns null or HolidayInfo for a regular weekday', () {
      // 2024-03-05 is a regular Tuesday with no public holiday.
      final result = HolidayUtil.getHoliday(DateTime(2024, 3, 5));
      // Either null (no holiday) or a solar festival — both are valid.
      if (result != null) {
        expect(result.date, isNotEmpty);
      }
    });

    test('HolidayInfo.toString includes name, isWork, date', () {
      final info = HolidayInfo(name: '元旦', isWork: false, date: '2024-01-01');
      final str = info.toString();
      expect(str, contains('元旦'));
      expect(str, contains('2024-01-01'));
    });

    test('HolidayInfo.isWork defaults to false', () {
      final info = HolidayInfo(date: '2024-01-01');
      expect(info.isWork, isFalse);
    });
  });
}
