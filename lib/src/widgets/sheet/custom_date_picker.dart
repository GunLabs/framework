

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class CustomDatePicker extends StatelessWidget {

  final CupertinoDatePickerMode mode;
  final ValueChanged<DateTime> onChanged;
  final DateTime? initialDateTime;

  const CustomDatePicker({
    super.key,
    required this.mode,
    required this.onChanged,
    this.initialDateTime
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: ThemeService.instance.getThemeData(context),
      child: CupertinoTheme(
        data: CupertinoThemeData(
          brightness: theme.brightness,
          textTheme: CupertinoTextThemeData(
            dateTimePickerTextStyle: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        child: CupertinoDatePicker(
          initialDateTime: initialDateTime ?? DateTime.now(),
          mode: mode,
          use24hFormat: true,
          showDayOfWeek: false,
          backgroundColor: Colors.transparent,
          onDateTimeChanged: onChanged,
        ),
      ),
    );
  }

}

class CustomTimePicker extends StatelessWidget {

  final CupertinoTimerPickerMode mode;
  final ValueChanged<Duration> onChanged;
  final Duration? initialTimerDuration;

  const CustomTimePicker({
    super.key,
    required this.mode,
    required this.onChanged,
    this.initialTimerDuration
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeService.instance.getThemeData(context),
      child: CupertinoTimerPicker(
        mode: mode,
        initialTimerDuration: initialTimerDuration ?? Duration.zero,
        onTimerDurationChanged: onChanged,
      ),
    );
  }

}

class CustomNumberPicker extends StatefulWidget {

  final ValueChanged<int> onChanged;
  final IndexedWidgetBuilder itemBuilder;
  final int itemCount;
  final int? selectedIndex;

  const CustomNumberPicker({
    super.key,
    required this.onChanged,
    required this.itemBuilder,
    required this.itemCount,
    this.selectedIndex
  });

  @override
  State<CustomNumberPicker> createState() => _CustomNumberPickerState();
}

class _CustomNumberPickerState extends State<CustomNumberPicker> {
  static const int _kLoopingMultiple = 1000; // large enough to feel infinite
  late final FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
  final base = widget.itemCount * (_kLoopingMultiple ~/ 2);
  final initial = base + (widget.selectedIndex ?? 0);
  _controller = FixedExtentScrollController(initialItem: initial);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeService.instance.getThemeData(context),
      child: CupertinoPicker.builder(
        scrollController: _controller,
        itemExtent: 50,
        onSelectedItemChanged: (index) {
          final mapped = index % widget.itemCount;
          widget.onChanged(mapped);
        },
        itemBuilder: (context, index) {
          final mapped = index % widget.itemCount;
          return widget.itemBuilder(context, mapped);
        },
        childCount: widget.itemCount * _kLoopingMultiple,
        // selectionOverlay: Container(
        //   decoration: BoxDecoration(
        //     border: Border(
        //       top: BorderSide(
        //         color: Colors.grey.withValues(alpha: 0.5),
        //         width: 1,
        //       ),
        //       bottom: BorderSide(
        //         color: Colors.grey.withValues(alpha: 0.5),
        //         width: 1,
        //       ),
        //     ),
        //   )
        // ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}