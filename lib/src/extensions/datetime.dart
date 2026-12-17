
import 'package:flutter/material.dart';

extension DateTimeExt on DateTime {

  String get yyyyMM {
    DateTime date = toLocal();
    String year = date.year.toString();
    String month = date.month.toString().padLeft(2, '0');
    return "$year-$month";
  }

  String get yyyyMMdd {
    DateTime date = toLocal();
    String year = date.year.toString();
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');
    return "$year-$month-$day";
  }

  String get mmDD {
    DateTime date = toLocal();
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');
    return "$month-$day";
  }

  String get hhMM {
    DateTime date = toLocal();
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  String get hms {
    DateTime date = toLocal();
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');
    String second = date.second.toString().padLeft(2, '0');
    return "$hour:$minute:$second";
  }

  String get yyyyMMdd$hhMMss {
    DateTime date = toLocal();
    String year = date.year.toString();
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');
    String second = date.second.toString().padLeft(2, '0');
    return "$year-$month-$day $hour:$minute:$second";
  }

  String get yyyyMM$weekIndex {
    DateTime date = toLocal();
    String year = date.year.toString();
    String month = date.month.toString().padLeft(2, '0');
    // 获取当前日期是本月的第几周
    int weekIndex = (date.day + 6 - date.weekday) ~/ 7;
    return "$year-$month-$weekIndex";
  }

  /// 判断是否是同一天（年月日相等）
  bool isSameDay(DateTime? selectedDate) {
    if (selectedDate == null) return false;

    DateTime date = selectedDate.toLocal();

    if (year != date.year) return false;

    if (month != date.month) return false;

    return day == date.day;
  }

  bool isInRange(DateTimeRange range) {
    return range.start.millisecondsSinceEpoch <= millisecondsSinceEpoch && millisecondsSinceEpoch <= range.end.millisecondsSinceEpoch;
  }

}