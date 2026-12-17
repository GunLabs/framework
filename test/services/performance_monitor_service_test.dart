import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PerformanceMonitorService monitor;

  setUp(() {
    monitor = PerformanceMonitorService.instance;
    // 确保干净状态
    monitor.dispose();
  });

  tearDown(() {
    monitor.dispose();
  });

  group('初始化与生命周期', () {
    test('初始状态为未监控', () {
      expect(monitor.isMonitoring, isFalse);
    });

    test('init 后进入监控状态', () {
      monitor.init();
      expect(monitor.isMonitoring, isTrue);
    });

    test('dispose 后停止监控', () {
      monitor.init();
      monitor.dispose();
      expect(monitor.isMonitoring, isFalse);
    });

    test('重复 init 不会出错', () {
      monitor.init();
      monitor.init();
      expect(monitor.isMonitoring, isTrue);
    });
  });

  group('回调机制', () {
    test('init 时可注册 onIssue 回调', () {
      monitor.init(onIssue: (issue) {});
      expect(monitor.onPerformanceIssue, isNotNull);
      // 回调注册成功，后续由内部监控触发
      monitor.dispose();
    });

    test('onPerformanceIssue 可在 init 后手动设置', () {
      monitor.init();
      monitor.onPerformanceIssue = (issue) {};
      expect(monitor.onPerformanceIssue, isNotNull);
    });
  });

  group('resetHangState', () {
    test('重置丢帧计数和卡顿状态', () {
      monitor.init();
      monitor.resetHangState();
      expect(monitor.droppedFrameCount, 0);
    });
  });

  group('PerformanceIssue 数据类', () {
    test('创建时自动生成 timestamp', () {
      final issue = PerformanceIssue(
        severity: PerformanceSeverity.warning,
        reason: 'test',
      );
      expect(issue.timestamp, isNotNull);
      expect(issue.severity, PerformanceSeverity.warning);
      expect(issue.reason, 'test');
    });

    test('可传入自定义 timestamp', () {
      final ts = DateTime(2024, 1, 1);
      final issue = PerformanceIssue(
        severity: PerformanceSeverity.critical,
        reason: 'critical test',
        timestamp: ts,
      );
      expect(issue.timestamp, ts);
    });
  });
}
