

import 'package:flutter/material.dart';

extension TimeOfDayExtension on TimeOfDay {

  String get hhMM {
    String hour = this.hour.toString().padLeft(2, '0');
    String minute = this.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

}