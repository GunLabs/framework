import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  late ThemeService service;

  setUp(() {
    service = ThemeService.instance;
    // 重置到亮色模式和稳定的测试主题适配器。
    service.initializeTheme(false);
    service.configure(_FallbackThemeAdapter());
  });

  group('initializeTheme', () {
    test('默认为亮色模式', () {
      service.initializeTheme(false);
      expect(service.isDarkMode, isFalse);
    });

    test('设置暗色模式', () {
      service.initializeTheme(true);
      expect(service.isDarkMode, isTrue);
    });
  });

  group('getLightTheme / getDarkTheme', () {
    test('返回适配器提供的亮暗主题', () {
      service.initializeTheme(false);
      final light = service.getLightTheme();
      final dark = service.getDarkTheme();
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
    });
  });

  group('currentTheme', () {
    test('亮色模式返回亮色主题', () {
      service.initializeTheme(false);
      expect(service.currentTheme.brightness, Brightness.light);
    });

    test('暗色模式返回暗色主题', () {
      service.initializeTheme(true);
      expect(service.currentTheme.brightness, Brightness.dark);
    });

    test('与 getLightTheme/getDarkTheme brightness 一致', () {
      service.initializeTheme(false);
      expect(
        service.currentTheme.brightness,
        service.getLightTheme().brightness,
      );

      service.initializeTheme(true);
      expect(
        service.currentTheme.brightness,
        service.getDarkTheme().brightness,
      );
    });
  });

  group('getThemeData 与 isDarkMode 一致性', () {
    testWidgets('亮色模式下 getThemeData 返回亮色主题', (tester) async {
      service.initializeTheme(false);
      late ThemeData result;
      await tester.pumpWidget(
        MaterialApp(
          theme: service.getLightTheme(),
          darkTheme: service.getDarkTheme(),
          themeMode: ThemeMode.dark, // 即使 context 是暗色
          home: Builder(
            builder: (context) {
              result = service.getThemeData(context);
              return const SizedBox();
            },
          ),
        ),
      );
      // getThemeData 应基于 isDarkMode（false），而非 context brightness
      expect(result.brightness, Brightness.light);
    });

    testWidgets('暗色模式下 getThemeData 返回暗色主题', (tester) async {
      service.initializeTheme(true);
      late ThemeData result;
      await tester.pumpWidget(
        MaterialApp(
          theme: service.getLightTheme(),
          darkTheme: service.getDarkTheme(),
          themeMode: ThemeMode.light, // 即使 context 是亮色
          home: Builder(
            builder: (context) {
              result = service.getThemeData(context);
              return const SizedBox();
            },
          ),
        ),
      );
      // getThemeData 应基于 isDarkMode（true），而非 context brightness
      expect(result.brightness, Brightness.dark);
    });
  });

  group('toggleTheme', () {
    test('从亮切换到暗', () {
      service.initializeTheme(false);
      service.toggleTheme();
      expect(service.isDarkMode, isTrue);
    });

    test('从暗切换到亮', () {
      service.initializeTheme(true);
      service.toggleTheme();
      expect(service.isDarkMode, isFalse);
    });

    test('连续切换回原状态', () {
      service.initializeTheme(false);
      service.toggleTheme();
      service.toggleTheme();
      expect(service.isDarkMode, isFalse);
    });
  });

  group('switchTheme', () {
    test('切换到暗色', () {
      service.initializeTheme(false);
      service.switchTheme(true);
      expect(service.isDarkMode, isTrue);
    });

    test('切换到亮色', () {
      service.initializeTheme(true);
      service.switchTheme(false);
      expect(service.isDarkMode, isFalse);
    });
  });

  group('configure (ThemeAdapter 委托)', () {
    test('配置测试适配器后返回其亮暗主题', () {
      service.configure(_FallbackThemeAdapter());
      expect(service.getLightTheme().brightness, Brightness.light);
      expect(service.getDarkTheme().brightness, Brightness.dark);
    });

    test('配置自定义适配器后委托适配器返回主题', () {
      final customLight = ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.light,
        ),
      );
      final customDark = ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      );

      service.configure(
        _CustomThemeAdapter(light: customLight, dark: customDark),
      );

      expect(service.getLightTheme(), same(customLight));
      expect(service.getDarkTheme(), same(customDark));
    });

    test('currentTheme 也委托适配器', () {
      final customDark = ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.dark,
        ),
      );

      service.configure(
        _CustomThemeAdapter(
          light: ThemeData.light(useMaterial3: true),
          dark: customDark,
        ),
      );

      service.initializeTheme(true);
      expect(service.currentTheme, same(customDark));
    });
  });
}

/// 测试适配器：提供稳定的 Material 主题用于重置单例状态。
class _FallbackThemeAdapter implements ThemeAdapter {
  @override
  ThemeMode get initialThemeMode => ThemeMode.light;
  @override
  ThemeData get lightTheme => ThemeData.light(useMaterial3: true);
  @override
  ThemeData get darkTheme => ThemeData.dark(useMaterial3: true);
  @override
  void setThemeMode(ThemeMode mode) {}
}

/// 自定义适配器：返回指定的主题数据。
class _CustomThemeAdapter implements ThemeAdapter {
  _CustomThemeAdapter({required this.light, required this.dark});
  final ThemeData light;
  final ThemeData dark;

  @override
  ThemeMode get initialThemeMode => ThemeMode.light;
  @override
  ThemeData get lightTheme => light;
  @override
  ThemeData get darkTheme => dark;
  @override
  void setThemeMode(ThemeMode mode) {}
}
