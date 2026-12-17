import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../extensions/datetime.dart';
import 'package:lunar/calendar/Lunar.dart';
import 'package:lunar/calendar/Solar.dart';

/// 日期格式化工具类
/// 提供各种日期格式化功能，替代 intl 包的 DateFormat
class DateUtil {
  static const Duration _oneDay = Duration(days: 1);

  //  是否是今天
  static bool isToday(DateTime dateTime) {
    DateTime now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  static bool isBeforeNow(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  static bool isBeforeSome(DateTime date, DateTime some) {
    return date.isBefore(some);
  }

  /// 将一个月中的所有日期作为DateTime列表返回，从上一个星期日开始，直到该月的最后一天
  static List<DateTime> daysOfTheMonth(DateTime firstDay) {
    final result = <DateTime>[];

    // First Sunday of the previous month till the first day
    DateTime dateIterator = previousMonday(firstDay);
    while (dateIterator.isBefore(firstDay)) {
      result.add(dateIterator);
      dateIterator = dateIterator.add(_oneDay);
    }

    // First day of the month
    result.add(firstDay);
    dateIterator = dateIterator.add(_oneDay);

    // last day of the month
    while (dateIterator.day != 1) {
      result.add(dateIterator);
      dateIterator = dateIterator.add(_oneDay);
    }

    return result;
  }

  /// 返回从今天起的前一个星期天
  static DateTime previousSunday(DateTime time) {
    DateTime result = time;

    while (result.weekday != 7) {
      result = result.subtract(_oneDay);
    }

    return result;
  }

  /// 返回从今天起的前一个星期一
  static DateTime previousMonday(DateTime time) {
    DateTime result = time;

    while (result.weekday != DateTime.monday) {
      result = result.subtract(_oneDay);
    }

    return result;
  }

  /// 返回这个月的第一天
  /// far 距离今天多少个月
  static DateTime firstDayOfTheMonth(int far) {
    final now = DateTime.now();
    int totalMonths = now.year * 12 + now.month + far;
    int targetYear = totalMonths ~/ 12;
    int targetMonth = totalMonths % 12;
    if (targetMonth == 0) {
      targetMonth = 12;
      targetYear--;
    }
    return DateTime(targetYear, targetMonth, 1);
  }

  static String getWeekDay(DateTime date) {
    // List<String> weekdays = [
    //   "gtd_monday".tr, //  周一
    //   "gtd_tuesday".tr, //  周二
    //   "gtd_wednesday".tr, //  周三
    //   "gtd_thursday".tr, //  周四
    //   "gtd_friday".tr, //  周五
    //   "gtd_saturday".tr, //  周六
    //   "gtd_sunday".tr //  周日
    // ];
    List<String> weekdays = [
      "M", //  周一
      "T", //  周二
      "W", //  周三
      "T", //  周四
      "F", //  周五
      "S", //  周六
      "S" //  周日
    ];
    String weekday = weekdays[date.weekday - 1];
    return weekday;
  }

  //  返回 "02-16 周一" 格式
  static String gtdPickedDateFormat(DateTime time) {
    String month = time.month.toString().padLeft(2, "0");
    String day = time.day.toString().padLeft(2, "0");
    return "$month-$day ${getWeekDay(time)}";
  }

  //  返回 "今天/x天后/x天前" 格式（i18n 通过 Framework.Date.* 翻译键，自动适配当前 locale）
  static String gtdDiffDateFormat(DateTime time) {
    if (isToday(time)) return 'Framework.Date.Today'.tr;
    // 使用日历天数差（去掉时分秒）避免因时刻不同导致结果不稳定
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final timeMidnight = DateTime(time.year, time.month, time.day);
    final diffDays = timeMidnight.difference(todayMidnight).inDays;
    if (diffDays > 0) {
      return 'Framework.Date.DaysAfter'.trParams({'days': '$diffDays'});
    } else {
      return 'Framework.Date.DaysBefore'.trParams({'days': '${diffDays.abs()}'});
    }
  }

  //  返回 "yyyy年MM月dd日" 格式
  static String gtdChineseFormat(DateTime time) {
    return "${time.year}年${time.month.toString().padLeft(2, "0")}月${time.day.toString().padLeft(2, "0")}日";
  }

  static String gtdEndDateFormat(DateTime date) {
    String text = "";
    if (DateTime.now().year == date.year) {
      //  xx-xx 周x
      text =
      "${date.month.toString().padLeft(2, "0")}-${date.day.toString().padLeft(2, "0")} ${getWeekDay(date)}";
    } else {
      //  xxxx-xx-xx 周x
      text =
      "${date.year}-${date.month.toString().padLeft(2, "0")}-${date.day.toString().padLeft(2, "0")} ${getWeekDay(date)}";
    }
    return text;
  }

  static TimeOfDay parseTimeOfDay(String s) {
    return TimeOfDay(hour:int.parse(s.split(":")[0]),minute: int.parse(s.split(":")[1]));
  }

  static DateTime convertTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, time.hour, time.minute);
  }

  //  计算两个日期之间相隔多少天
  static int howManyDaysBetween(DateTime dateA, DateTime dateB) {
    return dateA.difference(dateB).inDays.abs();
  }

  //  获取time是这个月的第几周
  static int getWeekIndex(DateTime time) {
    // var time = DateTime.now(); //当前时间
    int day = time.day; //今天几号：1~31
    int week = time.weekday; // 今天周几：1~7
    int weekIndex = 0;
    for (int i=day; i>=1; i--) {
      week--;
      if (week <= 0) { // 到了周天，要+1
        week = 7;
        weekIndex++;
      }
    }
    if (week != DateTime.sunday) { // 第一天不是周日的话，要+1
      weekIndex++;
    }
    return weekIndex;
  }

  //  计算两个日期之间相差几个星期
  static int weeksBetween(DateTime from, DateTime to) {
    from = DateTime.utc(from.year, from.month, from.day);
    to = DateTime.utc(to.year, to.month, to.day);
    return (to.difference(from).inDays / 7).ceil();
  }

  //  计算两个日期之间相差几个月
  static int monthsBetween(DateTime startDate, DateTime endDate) {
    int monthsDiff = (endDate.year - startDate.year) * 12 + (endDate.month - startDate.month);
    // 如果结束日期的日小于开始日期的日，需要减去1个月
    if (endDate.day < startDate.day) {
      monthsDiff--;
    }
    return monthsDiff;
  }

  //  获取某个日期是今年的第几天
  static int getDayOfYear(DateTime date) {
    final int year = date.year;
    final int month = date.month;
    final int day = date.day;

    int days = 0;

    for (int i = 1; i < month; i++) {
      days += DateUtil.getMonthDays(year, i);
    }

    days += day;

    return days;
  }

  //  获取某个特定月份的天数
  static int getMonthDays(int year, int month) {
    switch (month) {
      case 1:
      case 3:
      case 5:
      case 7:
      case 8:
      case 10:
      case 12:
        return 31;
      case 2:
        if (isLeapYear(year)) {
          return 29;
        } else {
          return 28;
        }
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      default:
        throw ArgumentError('Invalid month: $month');
    }
  }

  //  用于判断某一年是否为闰年
  //  公历年份能被 4 整除的为闰年，但不能被 100 整除的年份不是闰年
  //  能被 400 整除的年份是闰年
  static bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
  }

  //  获取date的这一周的开始时间 星期天
  static DateTime getWeekStart(DateTime date, { int firstDayOfWeek = DateTime.sunday }) {
    DateTime temp = date;
    while(temp.weekday != firstDayOfWeek) {
      temp = temp.subtract(_oneDay);
    }
    return temp;
  }

  static DateTime getWeekEnd(DateTime date, { int firstDayOfWeek = DateTime.sunday }) {
    DateTime temp = getWeekStart(date, firstDayOfWeek: firstDayOfWeek);
    return temp.add(const Duration(days: 6));
  }

  static DateTime getMonthStart(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime getMonthEnd(DateTime date) {
    // 获取下个月的第一天
    DateTime nextMonthFirstDay = DateTime(date.year, date.month + 1, 1);
    // 下个月第一天减去一天就是当前月的最后一天
    return nextMonthFirstDay.subtract(const Duration(days: 1));
  }

  static DateTimeRange getMonthRange(DateTime date) {
    DateTime start = getMonthStart(date);
    DateTime end = getMonthEnd(date);
    return DateTimeRange(start: start, end: end);
  }
  
  static DateTime getStartTime(DateTime date) {
    return DateTime(date.year, date.month, date.day, 0, 0, 0, 0);
  }

  static DateTime getEndTime(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  static DateTimeRange getWeekRange(int index) {
    DateTime start = getWeekStart(DateTime.now().add(Duration(days: 7 * index)));
    DateTime end = start.add(const Duration(days: 6));
    return DateTimeRange(start: getStartTime(start), end: getEndTime(end));
  }

  static int getRelativeWeekIndex(DateTime date) {
    DateTime now = DateTime.now();
    int daysDifference = date.difference(now).inDays;
    return (daysDifference / 7).round();
  }

  static DateTimeRange getMonthRangeByIndex(int index) {
    DateTime now = DateTime.now();
    // 计算目标月份的总月数
    int totalMonths = now.year * 12 + now.month + index;
    // 计算目标年份
    int targetYear = totalMonths ~/ 12;
    // 计算目标月份
    int targetMonth = totalMonths % 12;
    if (targetMonth == 0) {
      targetMonth = 12;
      targetYear--;
    }
    // 获取目标月份的第一天
    DateTime start = getMonthStart(DateTime(targetYear, targetMonth));
    // 获取目标月份的最后一天
    DateTime end = getMonthEnd(DateTime(targetYear, targetMonth));
    return DateTimeRange(start: start, end: end);
  }

  static bool isInRange(DateTime date, DateTimeRange range) {
    // 判断dateToCheck是否在range范围内
    bool isInRange = (date.isAfter(range.start) || date.isSameDay(range.start)) && (date.isBefore(range.end) || date.isSameDay(range.end));
    return isInRange;
  }

  static bool isInLastMonth(DateTime date) {
    DateTime now = DateTime.now();
    // 用总月数差来处理跨年（如1月时上月为去年12月）
    final nowTotal = now.year * 12 + now.month;
    final dateTotal = date.year * 12 + date.month;
    return nowTotal - dateTotal == 1;
  }

  /// 获取农历的日，例如：初一，十五
  static String getLunarDay(DateTime date) {
    Solar solar = Solar.fromYmd(date.year, date.month, date.day);
    Lunar lunarDate = Lunar.fromSolar(solar);
    return lunarDate.getDayInChinese();
  }

  /// 获取农历的月，例如：二月，三月
  static String getLunarMonth(DateTime date) {
    Solar solar = Solar.fromYmd(date.year, date.month, date.day);
    Lunar lunarDate = Lunar.fromSolar(solar);
    return lunarDate.getMonthInChinese();
  }

  static String getLunarYear(DateTime date) {
    Solar solar = Solar.fromYmd(date.year, date.month, date.day);
    Lunar lunarDate = Lunar.fromSolar(solar);
    return lunarDate.getYearInChinese();
  }

  static String getLunar(DateTime date) {
    return "${getLunarYear(date)}年${getLunarMonth(date)}月${getLunarDay(date)}";
  }

  /// 获取年份的干支表示（如：甲子、乙丑等）
  static String getYearInGanZhi(DateTime date) {
    Solar solar = Solar.fromYmd(date.year, date.month, date.day);
    Lunar lunarDate = Lunar.fromSolar(solar);
    return lunarDate.getYearInGanZhi();
  }

  /// 获取年份的天干
  static String getYearGan(DateTime date) {
    Solar solar = Solar.fromYmd(date.year, date.month, date.day);
    Lunar lunarDate = Lunar.fromSolar(solar);
    return lunarDate.getYearGan();
  }

  /// 获取年份的地支
  static String getYearZhi(DateTime date) {
    Solar solar = Solar.fromYmd(date.year, date.month, date.day);
    Lunar lunarDate = Lunar.fromSolar(solar);
    return lunarDate.getYearZhi();
  }

  /// 获取年份的生肖
  static String getYearShengXiao(DateTime date) {
    Solar solar = Solar.fromYmd(date.year, date.month, date.day);
    Lunar lunarDate = Lunar.fromSolar(solar);
    return lunarDate.getYearShengXiao();
  }

  // 计算上一个月份
  // index: 0表示当前月份
  // 1表示上一个月
  // 2表示上上个月
  static DateTime previousMonth(int index) {
    DateTime now = DateTime.now();
    // 计算目标月份的总月数
    int totalMonths = now.year * 12 + now.month - index;
    // 计算目标年份
    int targetYear = totalMonths ~/ 12;
    // 计算目标月份
    int targetMonth = totalMonths % 12;
    if (targetMonth == 0) {
      targetMonth = 12;
      targetYear--;
    }
    return DateTime(targetYear, targetMonth);
  }

  // 计算下一个月份
  // index = 1 下一个月
  // index = 2 下下个月
  static DateTime nextMonth(int index) {
    DateTime now = DateTime.now();
    // 计算目标月份的总月数
    int totalMonths = now.year * 12 + now.month + index;
    // 计算目标年份
    int targetYear = totalMonths ~/ 12;
    // 计算目标月份
    int targetMonth = totalMonths % 12;
    if (targetMonth == 0) {
      targetMonth = 12;
      targetYear--;
    }
    return DateTime(targetYear, targetMonth);
  }

  /// 格式化日期为指定模式的字符串
  ///
  /// 支持的格式模式：
  /// - 'yyyy-MM-dd': 2023-12-25
  /// - 'yyyy年MM月dd日': 2023年12月25日
  /// - 'yyyy-MM': 2023-12
  /// - 'MM月': 12月
  ///
  /// [date] 要格式化的日期
  /// [pattern] 格式模式
  ///
  /// 返回格式化后的字符串
  static String format(DateTime date, String pattern) {
    switch (pattern) {
      case 'yyyy-MM-dd':
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      case 'yyyy年MM月dd日':
        return '${date.year}年${date.month.toString().padLeft(2, '0')}月${date.day.toString().padLeft(2, '0')}日';
      case 'yyyy-MM':
        return '${date.year}-${date.month.toString().padLeft(2, '0')}';
      case 'MM月':
        return '${date.month.toString().padLeft(2, '0')}月';
      default:
        return date.toString();
    }
  }

  /// 获取日期的简短格式字符串 (yyyy-MM-dd)
  static String toDateString(DateTime date) {
    return format(date, 'yyyy-MM-dd');
  }

  /// 获取日期的中文格式字符串 (yyyy年MM月dd日)
  static String toChineseDateString(DateTime date) {
    return format(date, 'yyyy年MM月dd日');
  }

  /// 获取日期的中文格式字符串，带星期信息 (yyyy年MM月dd日 星期X)
  static String formatWithWeekDay(DateTime date) {
    const weekDays = ['一', '二', '三', '四', '五', '六', '日'];
    final weekDay = weekDays[date.weekday - 1];
    return '${format(date, 'yyyy年MM月dd日')} 星期$weekDay';
  }

  /// 获取年月格式字符串 (yyyy-MM)
  static String toYearMonthString(DateTime date) {
    return format(date, 'yyyy-MM');
  }

  /// 获取月份的中文格式字符串 (MM月)
  static String toChineseMonthString(DateTime date) {
    return format(date, 'MM月');
  }
}
