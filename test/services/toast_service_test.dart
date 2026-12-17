import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';
import 'package:get/get.dart';

void main() {
  late ToastService service;

  setUp(() {
    service = ToastService.instance;
  });

  group('ToastService 实例', () {
    test('instance 返回单例', () {
      final a = ToastService.instance;
      final b = ToastService.instance;
      expect(identical(a, b), isTrue);
    });
  });

  group('showText', () {
    testWidgets('无 context 时不抛异常', (tester) async {
      // 在没有初始化 GetX 的环境下，_globalContext 为 null，
      // 应该静默失败而不抛异常
      expect(() => service.showText('hello'), returnsNormally);
      await tester.pump(const Duration(milliseconds: 1));
    });
  });

  group('showLongText', () {
    testWidgets('无 context 时不抛异常', (tester) async {
      expect(() => service.showLongText('hello long'), returnsNormally);
      await tester.pump(const Duration(milliseconds: 1));
    });
  });

  group('showSuccess', () {
    testWidgets('无 context 时不抛异常', (tester) async {
      expect(() => service.showSuccess('success'), returnsNormally);
      await tester.pump(const Duration(milliseconds: 1));
    });
  });

  group('showError', () {
    testWidgets('无 context 时不抛异常', (tester) async {
      expect(() => service.showError('error'), returnsNormally);
      await tester.pump(const Duration(milliseconds: 1));
    });
  });

  group('showWarning', () {
    testWidgets('无 context 时不抛异常', (tester) async {
      expect(() => service.showWarning('warning'), returnsNormally);
      await tester.pump(const Duration(milliseconds: 1));
    });
  });

  group('_globalContext mounted 校验（P2-10）', () {
    testWidgets('unmounted context 不会被使用', (tester) async {
      BuildContext? capturedCtx;

      // 构建一个可被移除的 widget 来获取其 context
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (ctx) {
              capturedCtx = ctx;
              return const SizedBox();
            },
          ),
        ),
      );

      // context 此时有效
      expect(capturedCtx, isNotNull);
      expect(capturedCtx!.mounted, isTrue);

      // 卸载 widget tree
      await tester.pumpWidget(const SizedBox());

      // context 现在已卸载
      expect(capturedCtx!.mounted, isFalse);

      // ToastService 不应使用已卸载的 context，应静默失败
      expect(() => service.showText('after unmount'), returnsNormally);
      await tester.pump(const Duration(milliseconds: 1));
    });
  });

  group('iOS presenter', () {
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      ToastService.instance.setIosPresenter(null);
      ToastService.instance.setMacPresenter(null);
    });

    testWidgets('返回 true 时吃掉这次展示', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      String? seenMessage;
      ToastTone? seenTone;
      Duration? seenDuration;
      var showToastCalls = 0;
      const channel = MethodChannel('PonnamKarthik/fluttertoast');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
        if (call.method == 'showToast') {
          showToastCalls += 1;
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      ToastService.instance.setIosPresenter((context, message, tone, duration) {
        seenMessage = message;
        seenTone = tone;
        seenDuration = duration;
        return true;
      });
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      ToastService.instance.showSuccess('已保存');
      await tester.pump();

      expect(seenMessage, '已保存');
      expect(seenTone, ToastTone.success);
      expect(seenDuration, const Duration(seconds: 2));
      expect(showToastCalls, 0);
      expect(tester.takeException(), isNull);
      // testWidgets 在 tearDown 前检查 debug 变量，必须在用例返回前清掉。
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('showError 仍把 2 秒交给回调', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      Duration? seenDuration;
      ToastTone? seenTone;
      ToastService.instance.setIosPresenter((context, message, tone, duration) {
        seenTone = tone;
        seenDuration = duration;
        return true;
      });
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      ToastService.instance.showError('失败');
      await tester.pump();

      expect(seenTone, ToastTone.error);
      expect(seenDuration, const Duration(seconds: 2));
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('showLongText 把 4 秒交给回调', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      Duration? seenDuration;
      ToastService.instance.setIosPresenter((context, message, tone, duration) {
        seenDuration = duration;
        return true;
      });
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      ToastService.instance.showLongText('较长');
      await tester.pump();

      expect(seenDuration, const Duration(seconds: 4));
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('返回 false 时回调被调用且不抛异常', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      var calls = 0;
      ToastService.instance.setIosPresenter((context, message, tone, duration) {
        calls++;
        return false;
      });
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      ToastService.instance.showWarning('注意');
      await tester.pump(const Duration(milliseconds: 1));

      expect(calls, 1);
      expect(tester.takeException(), isNull);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('没有 context 时不调用回调', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      var calls = 0;
      ToastService.instance.setIosPresenter((context, message, tone, duration) {
        calls++;
        return true;
      });
      expect(() => ToastService.instance.showText('无树'), returnsNormally);
      await tester.pump(const Duration(milliseconds: 1));
      expect(calls, 0);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('macOS 不调用 iOS 回调', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      var iosCalls = 0;
      var macCalls = 0;
      ToastService.instance.setIosPresenter((context, message, tone, duration) {
        iosCalls++;
        return true;
      });
      ToastService.instance.setMacPresenter((context, message, tone, duration) {
        macCalls++;
      });
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      ToastService.instance.showSuccess('桌面');
      await tester.pump();

      expect(iosCalls, 0);
      expect(macCalls, 1);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
