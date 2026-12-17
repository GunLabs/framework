import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../di/fx_service_locator.dart';

import 'log_service.dart';

/// 性能问题严重程度
enum PerformanceSeverity { warning, critical }

/// 性能问题报告
class PerformanceIssue {
  final PerformanceSeverity severity;
  final String reason;
  final DateTime timestamp;

  PerformanceIssue({
    required this.severity,
    required this.reason,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// 性能问题回调类型
typedef PerformanceIssueCallback = void Function(PerformanceIssue issue);

/// 性能监控服务 - 用于检测和报告严重的性能问题
class PerformanceMonitorService {
  static final PerformanceMonitorService _default = PerformanceMonitorService._internal();
  static PerformanceMonitorService get instance =>
      FxServiceLocator.instance.find<PerformanceMonitorService>() ?? _default;

  PerformanceMonitorService._internal();

  Timer? _performanceTimer;
  void Function(List<FrameTiming>)? _frameTimingsCallback;
  bool _isMonitoring = false;

  // 性能阈值配置
  static const Duration _monitorInterval = Duration(seconds: 2);
  static const Duration _criticalHangDuration = Duration(seconds: 10);
  static const int _criticalDroppedFrames = 30; // 连续丢帧数量阈值

  int _droppedFrameCount = 0;
  bool _isHanging = false;

  /// 性能问题回调，由使用方注册来决定如何处理性能问题
  PerformanceIssueCallback? onPerformanceIssue;

  /// 初始化性能监控
  void init({PerformanceIssueCallback? onIssue}) {
    if (_isMonitoring) return;

    onPerformanceIssue = onIssue;
    _isMonitoring = true;
    LogService.instance.info('PerformanceMonitor', 'monitoring started');

    // 启动UI线程监控
    _startUIThreadMonitoring();

    // 启动帧率监控
    _startFrameRateMonitoring();

    // 监听内存压力
    _setupMemoryPressureListener();
  }

  /// 停止性能监控
  void dispose() {
    _performanceTimer?.cancel();
    if (_frameTimingsCallback != null) {
      SchedulerBinding.instance.removeTimingsCallback(_frameTimingsCallback!);
      _frameTimingsCallback = null;
    }
    _isMonitoring = false;
    LogService.instance.info('PerformanceMonitor', 'monitoring stopped');
  }

  /// 启动UI线程监控
  void _startUIThreadMonitoring() {
    _performanceTimer = Timer.periodic(_monitorInterval, (timer) {
      _checkUIThreadHealth();
    });
  }

  /// 启动帧率监控
  void _startFrameRateMonitoring() {
    if (!kDebugMode) {
      _frameTimingsCallback = _onFrameTimings;
      SchedulerBinding.instance.addTimingsCallback(_frameTimingsCallback!);
    }
  }

  /// 检查UI线程健康状况
  void _checkUIThreadHealth() {
    final currentTime = DateTime.now();

    // 使用microtask检测UI线程是否卡死
    scheduleMicrotask(() {
      final responseTime = DateTime.now().difference(currentTime);

      if (responseTime > _criticalHangDuration) {
        _reportIssue(PerformanceSeverity.critical, 'UI thread frozen for ${responseTime.inSeconds}s');
      } else if (responseTime > const Duration(seconds: 5)) {
        _reportIssue(PerformanceSeverity.warning, 'UI thread slow response ${responseTime.inSeconds}s');
      }
    });
  }

  /// 帧时间回调（由 SchedulerBinding 触发，提供真实帧时间数据）
  void _onFrameTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      // totalSpan = 构建 + 光栅化总时长，超过 50ms 认为丢帧（3 帧 @60fps）
      if (timing.totalSpan > const Duration(milliseconds: 50)) {
        _droppedFrameCount++;
        if (_droppedFrameCount > _criticalDroppedFrames) {
          _reportIssue(PerformanceSeverity.critical,
              'dropped $_droppedFrameCount consecutive frames');
        }
      } else {
        _droppedFrameCount = 0;
      }
    }
  }

  /// 设置内存压力监听
  void _setupMemoryPressureListener() {
    // 监听系统内存压力警告
    SystemChannels.lifecycle.setMessageHandler((message) {
      if (message == 'AppLifecycleState.paused') {
        // 应用暂停时重置监控状态
        _droppedFrameCount = 0;
        _isHanging = false;
      }
      return Future.value();
    });
  }

  /// 报告性能问题（通过日志 + 回调通知，不强制退出）
  void _reportIssue(PerformanceSeverity severity, String reason) {
    if (_isHanging && severity == PerformanceSeverity.critical) return; // 防止重复触发

    final issue = PerformanceIssue(severity: severity, reason: reason);

    if (severity == PerformanceSeverity.critical) {
      _isHanging = true;
      LogService.instance.fatal('PerformanceMonitor', reason);
    } else {
      LogService.instance.warn('PerformanceMonitor', reason);
    }

    // 通知使用方，由使用方决定如何处理
    onPerformanceIssue?.call(issue);
  }

  /// 重置卡顿状态（在问题恢复后调用）
  void resetHangState() {
    _isHanging = false;
    _droppedFrameCount = 0;
  }

  /// 获取当前监控状态
  bool get isMonitoring => _isMonitoring;

  /// 获取当前丢帧数量
  int get droppedFrameCount => _droppedFrameCount;
}
