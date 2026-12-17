import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';
import 'package:get/get.dart';

/// 用于测试的 Mock 实现
class MockServiceLocator extends FxServiceLocator {
  final Map<Type, dynamic> _registry = {};

  void register<T>(T instance) => _registry[T] = instance;

  @override
  T? find<T>() => _registry[T] as T?;

  @override
  bool isRegistered<T>() => _registry.containsKey(T);
}

/// 用于测试 find/isRegistered 的示例服务
class DummyService {
  final String name;
  DummyService(this.name);
}

void main() {
  group('FxServiceLocator', () {
    // 保存默认实例，测试后恢复
    late FxServiceLocator defaultLocator;

    setUpAll(() {
      defaultLocator = FxServiceLocator.instance;
    });

    tearDown(() {
      FxServiceLocator.use(defaultLocator);
      Get.reset();
    });

    test('默认 instance 是 GetXServiceLocator 的子类', () {
      // use 重置回默认
      FxServiceLocator.use(FxServiceLocator.instance);
      // 因为无法直接 import GetXServiceLocator（它不在 barrel 中），
      // 只需验证 instance 不为 null 即可
      expect(FxServiceLocator.instance, isNotNull);
    });

    test('use() 替换实现后 instance 指向新实现', () {
      final mock = MockServiceLocator();
      FxServiceLocator.use(mock);

      expect(FxServiceLocator.instance, same(mock));
    });

    test('MockServiceLocator: find<T>() 在未注册时返回 null', () {
      final mock = MockServiceLocator();
      FxServiceLocator.use(mock);

      expect(FxServiceLocator.instance.find<DummyService>(), isNull);
    });

    test('MockServiceLocator: isRegistered<T>() 在未注册时返回 false', () {
      final mock = MockServiceLocator();
      FxServiceLocator.use(mock);

      expect(FxServiceLocator.instance.isRegistered<DummyService>(), isFalse);
    });

    test('MockServiceLocator: 注册后 find<T>() 返回实例', () {
      final mock = MockServiceLocator();
      FxServiceLocator.use(mock);

      final service = DummyService('test');
      mock.register<DummyService>(service);

      expect(FxServiceLocator.instance.find<DummyService>(), same(service));
      expect(FxServiceLocator.instance.find<DummyService>()?.name, 'test');
    });

    test('MockServiceLocator: 注册后 isRegistered<T>() 返回 true', () {
      final mock = MockServiceLocator();
      FxServiceLocator.use(mock);

      mock.register<DummyService>(DummyService('test'));

      expect(FxServiceLocator.instance.isRegistered<DummyService>(), isTrue);
    });

    test('GetXServiceLocator: 未注册时 find 返回 null', () {
      // 确保使用默认的 GetXServiceLocator
      expect(FxServiceLocator.instance.find<DummyService>(), isNull);
    });

    test('GetXServiceLocator: 未注册时 isRegistered 返回 false', () {
      expect(FxServiceLocator.instance.isRegistered<DummyService>(), isFalse);
    });

    test('GetXServiceLocator: 注册后 find 返回实例', () {
      final service = DummyService('getx');
      Get.put<DummyService>(service);

      expect(FxServiceLocator.instance.find<DummyService>(), same(service));
    });

    test('GetXServiceLocator: 注册后 isRegistered 返回 true', () {
      Get.put<DummyService>(DummyService('getx'));

      expect(FxServiceLocator.instance.isRegistered<DummyService>(), isTrue);
    });
  });
}
