

import 'package:flutter/material.dart';

extension DatetimeRangeExt on DateTimeRange {

  List<DateTime> get list {
    List<DateTime> dates = [];
    DateTime current = start;
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

}