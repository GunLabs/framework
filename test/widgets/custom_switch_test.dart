import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  group('CustomSwitch', () {
    Widget buildApp({
      required bool value,
      required ValueChanged<bool> onChanged,
      double? scale,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: CustomSwitch(
              value: value,
              onChanged: onChanged,
              scale: scale,
            ),
          ),
        ),
      );
    }

    testWidgets('初始值 false 渲染成功', (tester) async {
      await tester.pumpWidget(buildApp(
        value: false,
        onChanged: (_) {},
      ));

      expect(find.byType(CustomSwitch), findsOneWidget);
    });

    testWidgets('初始值 true 渲染成功', (tester) async {
      await tester.pumpWidget(buildApp(
        value: true,
        onChanged: (_) {},
      ));

      expect(find.byType(CustomSwitch), findsOneWidget);
    });

    testWidgets('点击触发 onChanged 并翻转值', (tester) async {
      bool? receivedValue;
      await tester.pumpWidget(buildApp(
        value: false,
        onChanged: (v) => receivedValue = v,
      ));

      await tester.tap(find.byType(CustomSwitch));
      await tester.pump();

      expect(receivedValue, true);
    });

    testWidgets('从 true 点击切换为 false', (tester) async {
      bool? receivedValue;
      await tester.pumpWidget(buildApp(
        value: true,
        onChanged: (v) => receivedValue = v,
      ));

      await tester.tap(find.byType(CustomSwitch));
      await tester.pump();

      expect(receivedValue, false);
    });

    testWidgets('外部更新 value 触发动画', (tester) async {
      bool currentValue = false;

      await tester.pumpWidget(buildApp(
        value: currentValue,
        onChanged: (v) => currentValue = v,
      ));

      // 更新为 true
      await tester.pumpWidget(buildApp(
        value: true,
        onChanged: (v) => currentValue = v,
      ));

      // 等待动画完成
      await tester.pumpAndSettle();

      expect(find.byType(CustomSwitch), findsOneWidget);
    });

    testWidgets('scale 参数传入后正常渲染', (tester) async {
      await tester.pumpWidget(buildApp(
        value: false,
        onChanged: (_) {},
        scale: 0.8,
      ));

      // 验证 CustomSwitch 接收 scale 参数后仍正常渲染
      final widget = tester.widget<CustomSwitch>(find.byType(CustomSwitch));
      expect(widget.scale, 0.8);
    });

    testWidgets('包含 Semantics widget', (tester) async {
      await tester.pumpWidget(buildApp(
        value: true,
        onChanged: (_) {},
      ));

      // CustomSwitch 内部用 Semantics 包装，验证存在即可
      expect(find.byType(Semantics), findsWidgets);
    });

    testWidgets('连续切换值正确', (tester) async {
      final values = <bool>[];
      bool current = false;

      await tester.pumpWidget(buildApp(
        value: current,
        onChanged: (v) => values.add(v),
      ));

      // 第一次点击：false → true
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      expect(values.last, true);

      // 更新为 true 后再次点击
      await tester.pumpWidget(buildApp(
        value: true,
        onChanged: (v) => values.add(v),
      ));
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      expect(values.last, false);
    });
  });
}
