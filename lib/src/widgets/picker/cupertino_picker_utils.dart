import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../sheet/custom_cupertino_date_picker.dart';
import '../sheet/custom_date_picker.dart';
import '../sheet/fx_lunar_date_picker.dart';
import 'cupertino_picker_shell.dart';

/// 日期范围选择器
Future<DateTimeRange?> showFxDateRangePicker(
  BuildContext context, {
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? currentDate,
}) async {
  return showDateRangePicker(
    context: context,
    firstDate: firstDate ?? DateTime.now().subtract(const Duration(days: 365)),
    lastDate: lastDate ?? DateTime.now().add(const Duration(days: 365)),
    currentDate: currentDate ?? DateTime.now(),
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    locale: Localizations.localeOf(context),
    useRootNavigator: false,
    builder: (context, child) {
      return MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: child!,
      );
    },
  );
}

/// Cupertino 日期选择器（带确认按钮，返回选中的 DateTime）
Future<DateTime?> showCupertinoDatePicker(BuildContext context) async {
  return showCupertinoModalPopup<DateTime?>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (BuildContext context) => const CupertinoPickerShell(
      height: 216 + 50 + 32,
      child: CustomCupertinoDatePicker(),
    ),
  );
}

/// Cupertino 日期选择器（即时回调模式）
Future<void> showCupertinoDatePickerImmediate(
  BuildContext context, {
  required ValueChanged<DateTime> onChanged,
  CupertinoDatePickerMode mode = CupertinoDatePickerMode.date,
  DateTime? initialDateTime,
  BoxDecoration? decoration,
  Color? barrierColor,
}) async {
  final ThemeData theme = Theme.of(context);
  final bool isDark = theme.brightness == Brightness.dark;
  final Color popupBackground =
      theme.bottomSheetTheme.backgroundColor ??
      theme.colorScheme.surfaceContainerHigh;

  final baseDecoration = BoxDecoration(
    color: popupBackground,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: theme.colorScheme.scrim.withValues(alpha: isDark ? 0.42 : 0.14),
        blurRadius: isDark ? 34 : 24,
        offset: const Offset(0, 8),
      ),
    ],
    border: Border.all(
      color: theme.colorScheme.outlineVariant.withValues(
        alpha: isDark ? 0.72 : 0.38,
      ),
      width: 1,
    ),
  );

  unawaited(
    showCupertinoModalPopup<DateTime?>(
      context: context,
      barrierColor:
          barrierColor ?? Colors.black.withValues(alpha: isDark ? 0.62 : 0.45),
      builder: (BuildContext context) {
        return CupertinoPickerShell(
          height: 216 + 32,
          decorationOverride: decoration ?? baseDecoration,
          child: CustomDatePicker(
            onChanged: onChanged,
            mode: mode,
            initialDateTime: initialDateTime,
          ),
        );
      },
    ),
  );
}

/// Cupertino 农历日期选择器（即时回调模式）
Future<void> showCupertinoLunarDatePickerImmediate(
  BuildContext context, {
  required ValueChanged<DateTime> onChanged,
  CupertinoDatePickerMode mode = CupertinoDatePickerMode.date,
  DateTime? initialDateTime,
  bool showLunar = true,
  BoxDecoration? decoration,
  Color? barrierColor,
}) async {
  unawaited(
    showCupertinoModalPopup<DateTime?>(
      context: context,
      barrierColor: barrierColor ?? Colors.black.withValues(alpha: 0.5),
      builder: (BuildContext context) {
        final double height =
            (showLunar && mode == CupertinoDatePickerMode.date)
            ? 286 + 32
            : 216 + 32;
        final child = FxLunarDatePicker(
          onChanged: onChanged,
          mode: mode,
          initialDateTime: initialDateTime,
          showLunar: showLunar,
        );
        if (decoration == null) {
          return CupertinoPickerShell(height: height, child: child);
        }
        return CupertinoPickerShell(
          height: height,
          decorationOverride: decoration,
          child: child,
        );
      },
    ),
  );
}

/// Cupertino 时间选择器（即时回调模式）
Future<void> showCupertinoTimePickerImmediate(
  BuildContext context, {
  required ValueChanged<Duration> onChanged,
  CupertinoTimerPickerMode mode = CupertinoTimerPickerMode.hm,
  Duration? initialTimerDuration,
}) async {
  unawaited(
    showCupertinoModalPopup<Duration?>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (BuildContext context) {
        return CupertinoPickerShell(
          height: 216 + 32,
          child: CustomTimePicker(
            onChanged: onChanged,
            mode: mode,
            initialTimerDuration: initialTimerDuration,
          ),
        );
      },
    ),
  );
}

/// Cupertino 数字选择器（即时回调模式）
Future<void> showCupertinoNumberPickerImmediate(
  BuildContext context, {
  required ValueChanged<int> onChanged,
  required IndexedWidgetBuilder itemBuilder,
  required int itemCount,
  int? selectedIndex,
}) async {
  unawaited(
    showCupertinoModalPopup<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (BuildContext context) {
        return CupertinoPickerShell(
          height: 216 + 32,
          child: CustomNumberPicker(
            onChanged: onChanged,
            itemBuilder: itemBuilder,
            itemCount: itemCount,
            selectedIndex: selectedIndex,
          ),
        );
      },
    ),
  );
}
