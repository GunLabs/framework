import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  testWidgets('暗色主题的转圈使用 colorScheme.primary', (tester) async {
    const primary = Color(0xFFD99165);
    const surface = Color(0xFF24201D);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(
            primary: primary,
            surface: surface,
          ),
        ),
        home: const FxLoadingDialog(),
      ),
    );

    final indicator = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(indicator.color, primary);
    expect(
      Theme.of(tester.element(find.byType(FxLoadingDialog))).primaryColor,
      surface,
    );
  });

  testWidgets('亮色主题的转圈仍使用 colorScheme.primary', (tester) async {
    const primary = Color(0xFFA96543);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: const ColorScheme.light(primary: primary),
        ),
        home: const FxLoadingDialog(),
      ),
    );

    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .color,
      primary,
    );
  });
}
