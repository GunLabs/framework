import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  testWidgets('不传外框时圆角仍是 20', (tester) async {
    await tester.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (context) => CupertinoButton(
            onPressed: () {
              showCupertinoDatePickerImmediate(context, onChanged: (_) {});
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final box = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .firstWhere((candidate) {
          final candidateDecoration = candidate.decoration;
          return candidateDecoration is BoxDecoration &&
              candidateDecoration.borderRadius == BorderRadius.circular(20);
        });
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(20));
  });

  testWidgets('传入外框时使用传入的圆角', (tester) async {
    const passed = BoxDecoration(
      color: Color(0xFFFFFFFF),
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    await tester.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (context) => CupertinoButton(
            onPressed: () {
              showCupertinoDatePickerImmediate(
                context,
                onChanged: (_) {},
                decoration: passed,
                barrierColor: const Color(0x66000000),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final box = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .firstWhere((candidate) {
          final candidateDecoration = candidate.decoration;
          return candidateDecoration is BoxDecoration &&
              candidateDecoration.borderRadius == BorderRadius.circular(12);
        });
    expect(
      (box.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(12),
    );
  });
}
