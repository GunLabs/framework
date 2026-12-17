import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../utils/date_util.dart';

/// 带农历显示的日期选择器组件
/// 在标准的 CupertinoDatePicker 基础上添加农历信息显示
class FxLunarDatePicker extends StatefulWidget {
  /// 日期选择模式
  final CupertinoDatePickerMode mode;
  
  /// 日期变化回调
  final ValueChanged<DateTime> onChanged;
  
  /// 初始日期时间
  final DateTime? initialDateTime;
  
  /// 是否显示农历信息
  final bool showLunar;

  const FxLunarDatePicker({
    super.key,
    required this.mode,
    required this.onChanged,
    this.initialDateTime,
    this.showLunar = true,
  });

  @override
  State<FxLunarDatePicker> createState() => _FxLunarDatePickerState();
}

class _FxLunarDatePickerState extends State<FxLunarDatePicker> {
  late DateTime _currentDate;

  @override
  void initState() {
    super.initState();
    _currentDate = widget.initialDateTime ?? DateTime.now();
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      _currentDate = date;
    });
    widget.onChanged(date);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 农历信息显示区域
        if (widget.showLunar && widget.mode == CupertinoDatePickerMode.date)
          _buildLunarInfo(),
        
        // 日期选择器
        Expanded(
          child: CupertinoDatePicker(
            initialDateTime: _currentDate,
            mode: widget.mode,
            use24hFormat: true,
            showDayOfWeek: false,
            onDateTimeChanged: _onDateChanged,
          ),
        ),
      ],
    );
  }

  /// 构建农历信息显示区域
  Widget _buildLunarInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // 公历日期
          Text(
            DateUtil.formatWithWeekDay(_currentDate),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          // 农历日期
          Text(
            DateUtil.getLunar(_currentDate),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          // 干支年份信息
          Text(
            '${DateUtil.getYearInGanZhi(_currentDate)}年（${DateUtil.getYearShengXiao(_currentDate)}年）',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}