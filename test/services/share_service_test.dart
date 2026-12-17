import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dev.fluttercommunity.plus/share');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('文件分享透传锚点，省略参数保持原平台调用，取消保留失败结果', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return calls.length == 1 ? 'saved' : '';
    });
    const origin = Rect.fromLTWH(20, 30, 44, 44);
    expect(
      (await ShareService.instance.shareFileWithText(
        'PDF',
        '/tmp/card.pdf',
        subject: 'Pocket',
        sharePositionOrigin: origin,
      )).isSuccess,
      isTrue,
    );
    expect(calls.single.arguments, containsPair('originX', 20.0));
    expect(calls.single.arguments, containsPair('originY', 30.0));
    expect(calls.single.arguments, containsPair('originWidth', 44.0));
    expect(calls.single.arguments, containsPair('originHeight', 44.0));
    expect(
      (await ShareService.instance.shareFileWithText(
        'PDF',
        '/tmp/card.pdf',
      )).isFailure,
      isTrue,
    );
    expect(calls.last.arguments, isNot(contains('originX')));
  });

  test('shareFile 传入位置时带上原点，省略时不带', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return calls.length == 1 ? 'saved' : '';
    });
    const origin = Rect.fromLTWH(12, 24, 36, 48);
    expect(
      (await ShareService.instance.shareFile(
        '/tmp/note.png',
        sharePositionOrigin: origin,
      )).isSuccess,
      isTrue,
    );
    expect(calls.single.arguments, containsPair('originX', 12.0));
    expect(calls.single.arguments, containsPair('originY', 24.0));
    expect(calls.single.arguments, containsPair('originWidth', 36.0));
    expect(calls.single.arguments, containsPair('originHeight', 48.0));
    expect(
      (await ShareService.instance.shareFile('/tmp/note.png')).isFailure,
      isTrue,
    );
    expect(calls.last.arguments, isNot(contains('originX')));
  });
}
