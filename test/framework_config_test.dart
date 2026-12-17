import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';
import 'package:get/get.dart';

/// Mock ThemeAdapter
class MockThemeAdapter extends ThemeAdapter {
  ThemeMode _mode = ThemeMode.system;

  @override
  ThemeMode get initialThemeMode => _mode;

  @override
  ThemeData get lightTheme => ThemeData.light();

  @override
  ThemeData get darkTheme => ThemeData.dark();

  @override
  void setThemeMode(ThemeMode mode) => _mode = mode;
}

/// Mock RouteAdapter
class MockRouteAdapter extends RouteAdapter {
  @override
  List<GetPage> getPages() => [
        GetPage(name: '/home', page: () => const SizedBox()),
      ];

  @override
  String get initialRoute => '/home';
}

/// Mock LogAdapter
class MockLogAdapter extends LogAdapter {
  final List<String> logs = [];

  @override
  void info(String message) => logs.add('[INFO] $message');

  @override
  void warn(String message) => logs.add('[WARN] $message');

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      logs.add('[ERROR] $message');
}

void main() {
  group('FrameworkConfig', () {
    late MockRouteAdapter routeAdapter;
    late MockThemeAdapter themeAdapter;

    setUp(() {
      routeAdapter = MockRouteAdapter();
      themeAdapter = MockThemeAdapter();
    });

    test('必填字段正确赋值', () {
      final config = FrameworkConfig(
        routeAdapter: routeAdapter,
        themeAdapter: themeAdapter,
      );

      expect(config.routeAdapter, same(routeAdapter));
      expect(config.themeAdapter, same(themeAdapter));
    });

    test('可选字段默认值为 null 或 true', () {
      final config = FrameworkConfig(
        routeAdapter: routeAdapter,
        themeAdapter: themeAdapter,
      );

      expect(config.logAdapter, isNull);
      expect(config.onInit, isNull);
      expect(config.translations, isNull);
      expect(config.locale, isNull);
      expect(config.fallbackLocale, isNull);
      expect(config.localizationsDelegates, isNull);
      expect(config.supportedLocales, isNull);
      expect(config.splashPage, isNull);
      expect(config.builder, isNull);
      expect(config.defaultTransition, isNull);
      expect(config.transitionDuration, isNull);
      expect(config.enableLog, isTrue);
    });

    test('enableLog 可设置为 false', () {
      final config = FrameworkConfig(
        routeAdapter: routeAdapter,
        themeAdapter: themeAdapter,
        enableLog: false,
      );

      expect(config.enableLog, isFalse);
    });

    test('navigatorObservers 默认是空列表', () {
      final config = FrameworkConfig(
        routeAdapter: routeAdapter,
        themeAdapter: themeAdapter,
      );

      expect(config.navigatorObservers, isEmpty);
    });

    test('所有可选字段可正常赋值', () {
      final logAdapter = MockLogAdapter();
      Future<void> initCallback() async {}

      final config = FrameworkConfig(
        routeAdapter: routeAdapter,
        themeAdapter: themeAdapter,
        logAdapter: logAdapter,
        onInit: initCallback,
        locale: const Locale('zh', 'CN'),
        fallbackLocale: const Locale('en', 'US'),
        supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
        splashPage: const SizedBox(),
        defaultTransition: Transition.fade,
        transitionDuration: const Duration(milliseconds: 300),
        enableLog: false,
      );

      expect(config.logAdapter, same(logAdapter));
      expect(config.onInit, same(initCallback));
      expect(config.locale, const Locale('zh', 'CN'));
      expect(config.fallbackLocale, const Locale('en', 'US'));
      expect(config.supportedLocales?.length, 2);
      expect(config.splashPage, isA<SizedBox>());
      expect(config.defaultTransition, Transition.fade);
      expect(config.transitionDuration, const Duration(milliseconds: 300));
      expect(config.enableLog, isFalse);
    });
  });

  testWidgets('buildFrameworkApp 把 navigatorObservers 交给导航', (tester) async {
    Get.testMode = true;
    addTearDown(Get.reset);
    final observer = _SeenObserver();
    await tester.pumpWidget(
      buildFrameworkApp(
        FrameworkConfig(
          routeAdapter: MockRouteAdapter(),
          themeAdapter: MockThemeAdapter(),
          navigatorObservers: <NavigatorObserver>[observer],
          enableLog: false,
        ),
      ),
    );
    await tester.pump();
    expect(observer.pushed, isNotEmpty);
  });

  group('ThemeAdapter', () {
    test('初始主题模式', () {
      final adapter = MockThemeAdapter();
      expect(adapter.initialThemeMode, ThemeMode.system);
    });

    test('setThemeMode 切换主题', () {
      final adapter = MockThemeAdapter();
      adapter.setThemeMode(ThemeMode.dark);
      expect(adapter.initialThemeMode, ThemeMode.dark);

      adapter.setThemeMode(ThemeMode.light);
      expect(adapter.initialThemeMode, ThemeMode.light);
    });

    test('提供 light 和 dark 主题', () {
      final adapter = MockThemeAdapter();
      expect(adapter.lightTheme, isA<ThemeData>());
      expect(adapter.darkTheme, isA<ThemeData>());
    });
  });

  group('RouteAdapter', () {
    test('返回路由列表', () {
      final adapter = MockRouteAdapter();
      final pages = adapter.getPages();
      expect(pages, isNotEmpty);
      expect(pages.first.name, '/home');
    });

    test('提供初始路由', () {
      final adapter = MockRouteAdapter();
      expect(adapter.initialRoute, '/home');
    });
  });

  group('LogAdapter', () {
    test('info/warn/error 方法正常工作', () {
      final adapter = MockLogAdapter();

      adapter.info('信息');
      adapter.warn('警告');
      adapter.error('错误', error: Exception('test'));

      expect(adapter.logs.length, 3);
      expect(adapter.logs[0], '[INFO] 信息');
      expect(adapter.logs[1], '[WARN] 警告');
      expect(adapter.logs[2], '[ERROR] 错误');
    });
  });
}

class _SeenObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushed = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}
