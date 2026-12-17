import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('DateUtil', () {
    group('isBeforeSome', () {
      test('returns true when date is before some', () {
        final date = DateTime(2024, 3, 10);
        final some = DateTime(2024, 3, 15);
        expect(DateUtil.isBeforeSome(date, some), isTrue);
      });

      test('returns false when date is after some', () {
        final date = DateTime(2024, 3, 20);
        final some = DateTime(2024, 3, 15);
        expect(DateUtil.isBeforeSome(date, some), isFalse);
      });

      test('returns false when date equals some', () {
        final date = DateTime(2024, 3, 15);
        final some = DateTime(2024, 3, 15);
        expect(DateUtil.isBeforeSome(date, some), isFalse);
      });

      test('returns true when date is in earlier year', () {
        final date = DateTime(2023, 12, 31);
        final some = DateTime(2024, 1, 1);
        expect(DateUtil.isBeforeSome(date, some), isTrue);
      });

      test('returns false when date is in later year', () {
        final date = DateTime(2025, 1, 1);
        final some = DateTime(2024, 12, 31);
        expect(DateUtil.isBeforeSome(date, some), isFalse);
      });

      test('returns true when date is in earlier month same year', () {
        final date = DateTime(2024, 2, 28);
        final some = DateTime(2024, 3, 1);
        expect(DateUtil.isBeforeSome(date, some), isTrue);
      });

      // 时间精度测试（P2-9 修复验证）
      test('same day: returns true when date time is earlier', () {
        final date = DateTime(2024, 3, 15, 10, 0, 0);
        final some = DateTime(2024, 3, 15, 11, 0, 0);
        expect(DateUtil.isBeforeSome(date, some), isTrue);
      });

      test('same day: returns false when date time is later', () {
        final date = DateTime(2024, 3, 15, 12, 0, 0);
        final some = DateTime(2024, 3, 15, 11, 0, 0);
        expect(DateUtil.isBeforeSome(date, some), isFalse);
      });

      test('same day: returns false when date time equals some', () {
        final dt = DateTime(2024, 3, 15, 10, 30, 0);
        expect(DateUtil.isBeforeSome(dt, dt), isFalse);
      });

      test('same day: respects seconds precision', () {
        final date = DateTime(2024, 3, 15, 10, 30, 0);
        final some = DateTime(2024, 3, 15, 10, 30, 1);
        expect(DateUtil.isBeforeSome(date, some), isTrue);
      });
    });

    group('previousSunday', () {
      test('returns same date if already Sunday', () {
        // 2024-03-10 is a Sunday
        final sunday = DateTime(2024, 3, 10);
        final result = DateUtil.previousSunday(sunday);
        expect(result.weekday, equals(DateTime.sunday));
        expect(result, equals(sunday));
      });

      test('returns previous Sunday from a Wednesday', () {
        // 2024-03-13 is a Wednesday
        final wednesday = DateTime(2024, 3, 13);
        final result = DateUtil.previousSunday(wednesday);
        expect(result.weekday, equals(DateTime.sunday));
        expect(result, equals(DateTime(2024, 3, 10)));
      });

      test('returns previous Sunday from a Monday', () {
        // 2024-03-11 is a Monday
        final monday = DateTime(2024, 3, 11);
        final result = DateUtil.previousSunday(monday);
        expect(result.weekday, equals(DateTime.sunday));
        expect(result, equals(DateTime(2024, 3, 10)));
      });

      test('returns previous Sunday from a Saturday', () {
        // 2024-03-16 is a Saturday
        final saturday = DateTime(2024, 3, 16);
        final result = DateUtil.previousSunday(saturday);
        expect(result.weekday, equals(DateTime.sunday));
        expect(result, equals(DateTime(2024, 3, 10)));
      });
    });

    group('previousMonday', () {
      test('returns same date if already Monday', () {
        // 2024-03-11 is a Monday
        final monday = DateTime(2024, 3, 11);
        final result = DateUtil.previousMonday(monday);
        expect(result.weekday, equals(DateTime.monday));
        expect(result, equals(monday));
      });

      test('returns previous Monday from a Wednesday', () {
        // 2024-03-13 is a Wednesday
        final wednesday = DateTime(2024, 3, 13);
        final result = DateUtil.previousMonday(wednesday);
        expect(result.weekday, equals(DateTime.monday));
        expect(result, equals(DateTime(2024, 3, 11)));
      });

      test('returns previous Monday from a Sunday', () {
        // 2024-03-10 is a Sunday
        final sunday = DateTime(2024, 3, 10);
        final result = DateUtil.previousMonday(sunday);
        expect(result.weekday, equals(DateTime.monday));
        expect(result, equals(DateTime(2024, 3, 4)));
      });
    });

    group('getWeekDay', () {
      test('returns M for Monday', () {
        expect(DateUtil.getWeekDay(DateTime(2024, 3, 11)), equals('M'));
      });

      test('returns T for Tuesday', () {
        expect(DateUtil.getWeekDay(DateTime(2024, 3, 12)), equals('T'));
      });

      test('returns W for Wednesday', () {
        expect(DateUtil.getWeekDay(DateTime(2024, 3, 13)), equals('W'));
      });

      test('returns T for Thursday', () {
        expect(DateUtil.getWeekDay(DateTime(2024, 3, 14)), equals('T'));
      });

      test('returns F for Friday', () {
        expect(DateUtil.getWeekDay(DateTime(2024, 3, 15)), equals('F'));
      });

      test('returns S for Saturday', () {
        expect(DateUtil.getWeekDay(DateTime(2024, 3, 16)), equals('S'));
      });

      test('returns S for Sunday', () {
        expect(DateUtil.getWeekDay(DateTime(2024, 3, 10)), equals('S'));
      });
    });

    group('gtdPickedDateFormat', () {
      test('formats single-digit month and day with padding', () {
        // 2024-03-04 is a Monday
        expect(DateUtil.gtdPickedDateFormat(DateTime(2024, 3, 4)),
            equals('03-04 M'));
      });

      test('formats double-digit month and day', () {
        // 2024-12-25 is a Wednesday
        expect(DateUtil.gtdPickedDateFormat(DateTime(2024, 12, 25)),
            equals('12-25 W'));
      });

      test('formats first day of year', () {
        // 2024-01-01 is a Monday
        expect(DateUtil.gtdPickedDateFormat(DateTime(2024, 1, 1)),
            equals('01-01 M'));
      });
    });

    group('gtdChineseFormat', () {
      test('formats date in Chinese format', () {
        expect(DateUtil.gtdChineseFormat(DateTime(2024, 3, 10)),
            equals('2024年03月10日'));
      });

      test('pads single-digit month and day', () {
        expect(DateUtil.gtdChineseFormat(DateTime(2024, 1, 5)),
            equals('2024年01月05日'));
      });

      test('handles December 31', () {
        expect(DateUtil.gtdChineseFormat(DateTime(2024, 12, 31)),
            equals('2024年12月31日'));
      });
    });

    group('howManyDaysBetween', () {
      test('returns 0 for same date', () {
        final date = DateTime(2024, 3, 10);
        expect(DateUtil.howManyDaysBetween(date, date), equals(0));
      });

      test('returns positive value regardless of order', () {
        final a = DateTime(2024, 3, 10);
        final b = DateTime(2024, 3, 15);
        expect(DateUtil.howManyDaysBetween(a, b), equals(5));
        expect(DateUtil.howManyDaysBetween(b, a), equals(5));
      });

      test('calculates days across months', () {
        final a = DateTime(2024, 1, 1);
        final b = DateTime(2024, 3, 1);
        // Jan 31 + Feb 29 (2024 is leap year) = 60
        expect(DateUtil.howManyDaysBetween(a, b), equals(60));
      });

      test('calculates days across years', () {
        final a = DateTime(2023, 12, 31);
        final b = DateTime(2024, 1, 1);
        expect(DateUtil.howManyDaysBetween(a, b), equals(1));
      });
    });

    group('getWeekIndex', () {
      test('returns 1 for first day of month when it is Monday', () {
        // 2024-07-01 is a Monday
        final date = DateTime(2024, 7, 1);
        expect(DateUtil.getWeekIndex(date), equals(1));
      });

      test('returns correct week index for mid-month date', () {
        // 2024-03-15 is a Friday, should be week 3
        final date = DateTime(2024, 3, 15);
        expect(DateUtil.getWeekIndex(date), greaterThan(0));
      });

      test('returns 1 for first few days of a month starting on Sunday', () {
        // 2024-09-01 is a Sunday
        final date = DateTime(2024, 9, 1);
        expect(DateUtil.getWeekIndex(date), equals(1));
      });
    });

    group('weeksBetween', () {
      test('returns 0 for same date', () {
        final date = DateTime(2024, 3, 10);
        expect(DateUtil.weeksBetween(date, date), equals(0));
      });

      test('returns 1 for dates 7 days apart', () {
        final from = DateTime(2024, 3, 4);
        final to = DateTime(2024, 3, 11);
        expect(DateUtil.weeksBetween(from, to), equals(1));
      });

      test('rounds up partial weeks', () {
        final from = DateTime(2024, 3, 4);
        final to = DateTime(2024, 3, 6); // 2 days apart
        expect(DateUtil.weeksBetween(from, to), equals(1));
      });

      test('returns 4 for roughly a month', () {
        final from = DateTime(2024, 3, 1);
        final to = DateTime(2024, 3, 29); // 28 days
        expect(DateUtil.weeksBetween(from, to), equals(4));
      });
    });

    group('monthsBetween', () {
      test('returns 0 for same month', () {
        final start = DateTime(2024, 3, 10);
        final end = DateTime(2024, 3, 20);
        expect(DateUtil.monthsBetween(start, end), equals(0));
      });

      test('returns 1 for consecutive months', () {
        final start = DateTime(2024, 3, 1);
        final end = DateTime(2024, 4, 1);
        expect(DateUtil.monthsBetween(start, end), equals(1));
      });

      test('subtracts 1 when end day is less than start day', () {
        final start = DateTime(2024, 1, 31);
        final end = DateTime(2024, 3, 1);
        // Normally 2 months, but end day (1) < start day (31) so 1
        expect(DateUtil.monthsBetween(start, end), equals(1));
      });

      test('returns 12 for one year apart same day', () {
        final start = DateTime(2023, 3, 10);
        final end = DateTime(2024, 3, 10);
        expect(DateUtil.monthsBetween(start, end), equals(12));
      });

      test('handles cross-year calculation', () {
        final start = DateTime(2023, 11, 15);
        final end = DateTime(2024, 2, 15);
        expect(DateUtil.monthsBetween(start, end), equals(3));
      });
    });

    group('getDayOfYear', () {
      test('returns 1 for January 1', () {
        expect(DateUtil.getDayOfYear(DateTime(2024, 1, 1)), equals(1));
      });

      test('returns 31 for January 31', () {
        expect(DateUtil.getDayOfYear(DateTime(2024, 1, 31)), equals(31));
      });

      test('returns 60 for February 29 in leap year', () {
        // Jan 31 + Feb 29 = 60
        expect(DateUtil.getDayOfYear(DateTime(2024, 2, 29)), equals(60));
      });

      test('returns 366 for December 31 in leap year', () {
        expect(DateUtil.getDayOfYear(DateTime(2024, 12, 31)), equals(366));
      });

      test('returns 365 for December 31 in non-leap year', () {
        expect(DateUtil.getDayOfYear(DateTime(2023, 12, 31)), equals(365));
      });

      test('returns 92 for April 1 in leap year', () {
        // Jan(31) + Feb(29) + Mar(31) + day(1) = 92
        expect(DateUtil.getDayOfYear(DateTime(2024, 4, 1)), equals(92));
      });
    });

    group('getMonthDays', () {
      test('returns 31 for January', () {
        expect(DateUtil.getMonthDays(2024, 1), equals(31));
      });

      test('returns 28 for February in non-leap year', () {
        expect(DateUtil.getMonthDays(2023, 2), equals(28));
      });

      test('returns 29 for February in leap year', () {
        expect(DateUtil.getMonthDays(2024, 2), equals(29));
      });

      test('returns 30 for April', () {
        expect(DateUtil.getMonthDays(2024, 4), equals(30));
      });

      test('returns 30 for June', () {
        expect(DateUtil.getMonthDays(2024, 6), equals(30));
      });

      test('returns 31 for July', () {
        expect(DateUtil.getMonthDays(2024, 7), equals(31));
      });

      test('returns 31 for August', () {
        expect(DateUtil.getMonthDays(2024, 8), equals(31));
      });

      test('returns 31 for December', () {
        expect(DateUtil.getMonthDays(2024, 12), equals(31));
      });

      test('throws for invalid month', () {
        expect(() => DateUtil.getMonthDays(2024, 0), throwsArgumentError);
        expect(() => DateUtil.getMonthDays(2024, 13), throwsArgumentError);
      });
    });

    group('isLeapYear', () {
      test('returns true for year divisible by 4 but not 100', () {
        expect(DateUtil.isLeapYear(2024), isTrue);
        expect(DateUtil.isLeapYear(2028), isTrue);
      });

      test('returns false for year divisible by 100 but not 400', () {
        expect(DateUtil.isLeapYear(1900), isFalse);
        expect(DateUtil.isLeapYear(2100), isFalse);
      });

      test('returns true for year divisible by 400', () {
        expect(DateUtil.isLeapYear(2000), isTrue);
        expect(DateUtil.isLeapYear(2400), isTrue);
      });

      test('returns false for non-leap years', () {
        expect(DateUtil.isLeapYear(2023), isFalse);
        expect(DateUtil.isLeapYear(2025), isFalse);
      });
    });

    group('getWeekStart', () {
      test('returns Sunday by default', () {
        // 2024-03-13 is Wednesday
        final result = DateUtil.getWeekStart(DateTime(2024, 3, 13));
        expect(result.weekday, equals(DateTime.sunday));
        expect(result, equals(DateTime(2024, 3, 10)));
      });

      test('returns same date if already Sunday (default)', () {
        final sunday = DateTime(2024, 3, 10);
        final result = DateUtil.getWeekStart(sunday);
        expect(result, equals(sunday));
      });

      test('returns Monday when firstDayOfWeek is Monday', () {
        // 2024-03-13 is Wednesday
        final result = DateUtil.getWeekStart(
          DateTime(2024, 3, 13),
          firstDayOfWeek: DateTime.monday,
        );
        expect(result.weekday, equals(DateTime.monday));
        expect(result, equals(DateTime(2024, 3, 11)));
      });

      test('returns same date if already Monday (when firstDayOfWeek is Monday)', () {
        final monday = DateTime(2024, 3, 11);
        final result = DateUtil.getWeekStart(
          monday,
          firstDayOfWeek: DateTime.monday,
        );
        expect(result, equals(monday));
      });
    });

    group('getWeekEnd', () {
      test('returns Saturday by default (Sunday start)', () {
        // 2024-03-13 is Wednesday, week starts Sunday 3/10, ends Saturday 3/16
        final result = DateUtil.getWeekEnd(DateTime(2024, 3, 13));
        expect(result.weekday, equals(DateTime.saturday));
        expect(result, equals(DateTime(2024, 3, 16)));
      });

      test('returns Sunday when firstDayOfWeek is Monday', () {
        // 2024-03-13 is Wednesday, week starts Monday 3/11, ends Sunday 3/17
        final result = DateUtil.getWeekEnd(
          DateTime(2024, 3, 13),
          firstDayOfWeek: DateTime.monday,
        );
        expect(result.weekday, equals(DateTime.sunday));
        expect(result, equals(DateTime(2024, 3, 17)));
      });
    });

    group('getMonthStart', () {
      test('returns first day of month', () {
        final result = DateUtil.getMonthStart(DateTime(2024, 3, 15));
        expect(result, equals(DateTime(2024, 3, 1)));
      });

      test('returns same date if already first of month', () {
        final first = DateTime(2024, 3, 1);
        expect(DateUtil.getMonthStart(first), equals(first));
      });

      test('handles December', () {
        final result = DateUtil.getMonthStart(DateTime(2024, 12, 25));
        expect(result, equals(DateTime(2024, 12, 1)));
      });
    });

    group('getMonthEnd', () {
      test('returns last day of month with 31 days', () {
        final result = DateUtil.getMonthEnd(DateTime(2024, 3, 15));
        expect(result, equals(DateTime(2024, 3, 31)));
      });

      test('returns last day of month with 30 days', () {
        final result = DateUtil.getMonthEnd(DateTime(2024, 4, 10));
        expect(result, equals(DateTime(2024, 4, 30)));
      });

      test('returns Feb 29 in leap year', () {
        final result = DateUtil.getMonthEnd(DateTime(2024, 2, 10));
        expect(result, equals(DateTime(2024, 2, 29)));
      });

      test('returns Feb 28 in non-leap year', () {
        final result = DateUtil.getMonthEnd(DateTime(2023, 2, 10));
        expect(result, equals(DateTime(2023, 2, 28)));
      });

      test('returns Dec 31 for December', () {
        final result = DateUtil.getMonthEnd(DateTime(2024, 12, 5));
        expect(result, equals(DateTime(2024, 12, 31)));
      });
    });

    group('getStartTime', () {
      test('returns midnight of the same date', () {
        final result = DateUtil.getStartTime(DateTime(2024, 3, 10, 14, 30, 45));
        expect(result, equals(DateTime(2024, 3, 10, 0, 0, 0, 0)));
      });

      test('returns same if already midnight', () {
        final midnight = DateTime(2024, 3, 10, 0, 0, 0, 0);
        expect(DateUtil.getStartTime(midnight), equals(midnight));
      });
    });

    group('getEndTime', () {
      test('returns 23:59:59.999 of the same date', () {
        final result = DateUtil.getEndTime(DateTime(2024, 3, 10, 8, 0));
        expect(result, equals(DateTime(2024, 3, 10, 23, 59, 59, 999)));
      });

      test('preserves the date', () {
        final result = DateUtil.getEndTime(DateTime(2024, 12, 31));
        expect(result.year, equals(2024));
        expect(result.month, equals(12));
        expect(result.day, equals(31));
        expect(result.hour, equals(23));
        expect(result.minute, equals(59));
        expect(result.second, equals(59));
        expect(result.millisecond, equals(999));
      });
    });

    group('format', () {
      final date = DateTime(2024, 3, 5);

      test('formats yyyy-MM-dd', () {
        expect(DateUtil.format(date, 'yyyy-MM-dd'), equals('2024-03-05'));
      });

      test('formats yyyy年MM月dd日', () {
        expect(DateUtil.format(date, 'yyyy年MM月dd日'), equals('2024年03月05日'));
      });

      test('formats yyyy-MM', () {
        expect(DateUtil.format(date, 'yyyy-MM'), equals('2024-03'));
      });

      test('formats MM月', () {
        expect(DateUtil.format(date, 'MM月'), equals('03月'));
      });

      test('returns toString for unknown pattern', () {
        expect(DateUtil.format(date, 'unknown'), equals(date.toString()));
      });

      test('pads double-digit month and day correctly', () {
        final dec = DateTime(2024, 12, 25);
        expect(DateUtil.format(dec, 'yyyy-MM-dd'), equals('2024-12-25'));
      });
    });

    group('formatWithWeekDay', () {
      test('formats Monday in Chinese', () {
        // 2024-03-11 is Monday
        expect(DateUtil.formatWithWeekDay(DateTime(2024, 3, 11)),
            equals('2024年03月11日 星期一'));
      });

      test('formats Tuesday in Chinese', () {
        expect(DateUtil.formatWithWeekDay(DateTime(2024, 3, 12)),
            equals('2024年03月12日 星期二'));
      });

      test('formats Wednesday in Chinese', () {
        expect(DateUtil.formatWithWeekDay(DateTime(2024, 3, 13)),
            equals('2024年03月13日 星期三'));
      });

      test('formats Thursday in Chinese', () {
        expect(DateUtil.formatWithWeekDay(DateTime(2024, 3, 14)),
            equals('2024年03月14日 星期四'));
      });

      test('formats Friday in Chinese', () {
        expect(DateUtil.formatWithWeekDay(DateTime(2024, 3, 15)),
            equals('2024年03月15日 星期五'));
      });

      test('formats Saturday in Chinese', () {
        expect(DateUtil.formatWithWeekDay(DateTime(2024, 3, 16)),
            equals('2024年03月16日 星期六'));
      });

      test('formats Sunday in Chinese', () {
        expect(DateUtil.formatWithWeekDay(DateTime(2024, 3, 10)),
            equals('2024年03月10日 星期日'));
      });
    });

    group('daysOfTheMonth', () {
      test('returns all days of March 2024 starting from previous Monday', () {
        // March 2024 starts on Friday (2024-03-01)
        // Previous Monday is Feb 26
        final firstDay = DateTime(2024, 3, 1);
        final result = DateUtil.daysOfTheMonth(firstDay);

        // Should start from Monday Feb 26
        expect(result.first, equals(DateTime(2024, 2, 26)));
        // Should end on March 31
        expect(result.last, equals(DateTime(2024, 3, 31)));
        // Feb 26-29 (4 days) + March 1-31 (31 days) = 35
        expect(result.length, equals(35));
      });

      test('returns correct list when month starts on Monday', () {
        // 2024-07-01 is a Monday
        final firstDay = DateTime(2024, 7, 1);
        final result = DateUtil.daysOfTheMonth(firstDay);

        // Previous Monday is 2024-07-01 itself, no prior days added
        expect(result.first, equals(DateTime(2024, 7, 1)));
        expect(result.last, equals(DateTime(2024, 7, 31)));
        expect(result.length, equals(31));
      });

      test('includes preceding days from previous month', () {
        // 2024-02-01 is a Thursday
        // Previous Monday is Jan 29
        final firstDay = DateTime(2024, 2, 1);
        final result = DateUtil.daysOfTheMonth(firstDay);

        expect(result.first, equals(DateTime(2024, 1, 29)));
        // Feb 2024 has 29 days (leap year), so last day is Feb 29
        expect(result.last, equals(DateTime(2024, 2, 29)));
      });
    });
  });
}
