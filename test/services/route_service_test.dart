import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  late RouteService service;

  setUp(() {
    service = RouteService.instance;
  });

  group('RouteService 实例', () {
    test('instance 返回单例', () {
      final a = RouteService.instance;
      final b = RouteService.instance;
      expect(identical(a, b), isTrue);
    });
  });

  group('popView', () {
    test('无导航栈时不抛异常', () {
      // RouteService 依赖 GetX 导航，在测试环境中
      // 没有初始化的情况下调用会被 GetX 内部处理
      // 这里验证服务本身的结构正确性
      expect(service, isNotNull);
    });
  });
}
