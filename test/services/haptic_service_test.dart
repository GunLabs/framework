import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HapticService haptic;

  setUp(() {
    // Mock haptic feedback platform channels
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('haptic_feedback'),
      (MethodCall methodCall) async => null,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const OptionalMethodChannel('flutter/hapticfeedback'),
      (MethodCall methodCall) async => null,
    );
    haptic = HapticService.instance;
    haptic.enable();
  });

  group('enable / disable', () {
    test('disable 后 lightFeedback 不触发异常', () {
      haptic.disable();
      // 在测试环境中调用 haptic 不会有实际硬件，但不应抛异常
      expect(() => haptic.lightFeedback(), returnsNormally);
    });

    test('enable 后可正常调用', () {
      haptic.enable();
      expect(() => haptic.lightFeedback(), returnsNormally);
    });
  });

  group('冷却机制', () {
    test('快速连续调用受冷却限制（不抛异常）', () {
      // 连续调用应该被冷却机制拦截，不应抛异常
      expect(() {
        haptic.confirmFeedback();
        haptic.confirmFeedback();
        haptic.confirmFeedback();
      }, returnsNormally);
    });

    test('pickerFeedback 无冷却限制（不抛异常）', () {
      expect(() {
        haptic.pickerFeedback();
        haptic.pickerFeedback();
      }, returnsNormally);
    });
  });

  group('progressiveFeedback', () {
    test('不同进度值不抛异常', () {
      expect(() => haptic.progressiveFeedback(0.0), returnsNormally);
      expect(() => haptic.progressiveFeedback(0.5), returnsNormally);
      expect(() => haptic.progressiveFeedback(1.0), returnsNormally);
    });

    test('超出范围的值被 clamp', () {
      expect(() => haptic.progressiveFeedback(-0.5), returnsNormally);
      expect(() => haptic.progressiveFeedback(1.5), returnsNormally);
    });
  });
}
