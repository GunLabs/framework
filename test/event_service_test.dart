import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

/// 记录事件调用的 Mock 监听器
class MockEventListener extends EventListener {
  final List<(String, dynamic)> calls = [];

  @override
  void onEvent(String eventId, dynamic data) {
    calls.add((eventId, data));
  }
}

void main() {
  late EventService service;

  setUp(() {
    // 每个测试使用全新的 EventService instance（通过反射私有构造不可行，
    // 但 EventService.instance 是单例，所以我们直接用单例并在 tearDown 清理）
    service = EventService.instance;
  });

  group('EventService', () {
    late MockEventListener listener;

    setUp(() {
      listener = MockEventListener();
    });

    tearDown(() {
      // 清理：移除监听器避免测试间干扰
      service.removeListener('test.event', listener);
      service.removeListener('other.event', listener);
    });

    test('注册监听器并触发事件，验证回调被调用', () {
      service.addListener('test.event', listener);
      service.dispatchEvent('test.event');

      expect(listener.calls.length, 1);
      expect(listener.calls.first.$1, 'test.event');
      expect(listener.calls.first.$2, isNull);
    });

    test('事件数据正确传递给监听器', () {
      service.addListener('test.event', listener);
      service.dispatchEvent('test.event', data: {'key': 'value'});

      expect(listener.calls.length, 1);
      expect(listener.calls.first.$2, {'key': 'value'});
    });

    test('事件数据支持不同类型', () {
      service.addListener('test.event', listener);

      service.dispatchEvent('test.event', data: 42);
      service.dispatchEvent('test.event', data: 'hello');
      service.dispatchEvent('test.event', data: [1, 2, 3]);

      expect(listener.calls.length, 3);
      expect(listener.calls[0].$2, 42);
      expect(listener.calls[1].$2, 'hello');
      expect(listener.calls[2].$2, [1, 2, 3]);
    });

    test('多个监听器监听同一事件，全部收到回调', () {
      final listener2 = MockEventListener();

      service.addListener('test.event', listener);
      service.addListener('test.event', listener2);
      service.dispatchEvent('test.event', data: 'shared');

      expect(listener.calls.length, 1);
      expect(listener2.calls.length, 1);
      expect(listener.calls.first.$2, 'shared');
      expect(listener2.calls.first.$2, 'shared');

      // 清理
      service.removeListener('test.event', listener2);
    });

    test('removeListener 后不再触发回调', () {
      service.addListener('test.event', listener);
      service.dispatchEvent('test.event');
      expect(listener.calls.length, 1);

      service.removeListener('test.event', listener);
      service.dispatchEvent('test.event');
      // 移除后调用次数不变
      expect(listener.calls.length, 1);
    });

    test('dispatch 不存在的事件不抛异常', () {
      expect(
        () => service.dispatchEvent('nonexistent.event', data: 'test'),
        returnsNormally,
      );
    });

    test('removeListener 不存在的事件不抛异常', () {
      expect(
        () => service.removeListener('nonexistent.event', listener),
        returnsNormally,
      );
    });

    test('同一监听器重复添加不会重复触发', () {
      service.addListener('test.event', listener);
      service.addListener('test.event', listener);
      service.dispatchEvent('test.event');

      // 应只触发一次
      expect(listener.calls.length, 1);
    });

    test('listener 在 onEvent 中 removeListener 不抛 ConcurrentModificationError', () {
      // 自移除监听器：收到事件后立即注销自己
      final selfRemovingListener = _SelfRemovingEventListener(service, 'test.event');

      service.addListener('test.event', listener);
      service.addListener('test.event', selfRemovingListener);

      // 不应抛出 ConcurrentModificationError
      expect(
        () => service.dispatchEvent('test.event', data: 'concurrent'),
        returnsNormally,
      );

      // 两个 listener 都应收到本次事件
      expect(listener.calls.length, 1);
      expect(selfRemovingListener.calls.length, 1);

      // 第二次 dispatch 后，selfRemovingListener 已被移除，不再收到
      service.dispatchEvent('test.event', data: 'after');
      expect(listener.calls.length, 2);
      expect(selfRemovingListener.calls.length, 1);
    });

    test('不同事件互不影响', () {
      final otherListener = MockEventListener();

      service.addListener('test.event', listener);
      service.addListener('other.event', otherListener);

      service.dispatchEvent('test.event', data: 'a');
      service.dispatchEvent('other.event', data: 'b');

      expect(listener.calls.length, 1);
      expect(listener.calls.first.$2, 'a');
      expect(otherListener.calls.length, 1);
      expect(otherListener.calls.first.$2, 'b');

      // 清理
      service.removeListener('other.event', otherListener);
    });
  });
}

/// 收到事件后立即从 EventService 中移除自身的监听器，用于测试并发安全性。
class _SelfRemovingEventListener extends EventListener {
  _SelfRemovingEventListener(this._service, this._eventId);

  final EventService _service;
  final String _eventId;
  final List<(String, dynamic)> calls = [];

  @override
  void onEvent(String eventId, dynamic data) {
    calls.add((eventId, data));
    _service.removeListener(_eventId, this);
  }
}
