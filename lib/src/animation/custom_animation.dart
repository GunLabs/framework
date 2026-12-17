

import 'package:flutter/cupertino.dart';

AnimationStyle customSheetAnimationStyle = const AnimationStyle(
  curve: Curves.fastEaseInToSlowEaseOut,
  duration: Duration(milliseconds: 100),
  reverseCurve: Curves.fastOutSlowIn,
  reverseDuration: Duration(milliseconds: 100),
);