import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../extensions/datetime.dart';
import '../../services/haptic_service.dart';

class CustomCupertinoDatePicker extends StatefulWidget {
  const CustomCupertinoDatePicker({super.key});

  @override
  State<CustomCupertinoDatePicker> createState() =>
      _CustomCupertinoDatePickerState();
}

class _CustomCupertinoDatePickerState extends State<CustomCupertinoDatePicker> {
  DateTime date = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _DatePickerIconButton(
                  icon: CupertinoIcons.xmark,
                  size: 24,
                  onTap: () {
                    HapticService.instance.lightFeedback();
                    Navigator.of(context).pop();
                  },
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      date.yyyyMMdd,
                      style:
                          (Theme.of(context).textTheme.titleMedium ??
                                  const TextStyle())
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.none,
                                decorationColor: Colors.transparent,
                              ),
                    ),
                  ),
                ),
                _DatePickerIconButton(
                  icon: CupertinoIcons.checkmark_alt,
                  size: 24,
                  onTap: () {
                    HapticService.instance.lightFeedback();
                    Navigator.of(context).pop(date);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CupertinoDatePicker(
              initialDateTime: DateTime.now(),
              mode: CupertinoDatePickerMode.date,
              use24hFormat: true,
              // This shows day of week alongside day of month
              showDayOfWeek: false,
              // This is called when the user changes the date.
              onDateTimeChanged: (DateTime newDate) {
                setState(() => date = newDate);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 日期选择器头部图标按钮，源码级复制自 framework CustomIconButton（删除前）
/// 仅保留本文件使用的 icon/size/onTap 形态，视觉与行为零变化。
class _DatePickerIconButton extends StatelessWidget {
  const _DatePickerIconButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final double? size;
  final GestureTapCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: () {
          HapticService.instance.lightFeedback();
          onTap();
        },
        child: SizedBox(
          height: 40,
          width: 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Container(
                  alignment: Alignment.center,
                  child: Icon(icon, size: size ?? 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
