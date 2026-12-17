import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  late SpService sp;

  setUp(() async {
    SpService.setMockInitialValues({});
    sp = SpService.instance;
    await sp.init();
  });

  group('幂等初始化', () {
    test('多次调用 init 不抛异常', () async {
      await sp.init();
      await sp.init();
      expect(sp.isInitialized, isTrue);
    });
  });

  group('String 存取', () {
    test('setString / getString', () async {
      final ok = await sp.setString('key', 'hello');
      expect(ok, isTrue);
      expect(sp.getString('key'), 'hello');
    });

    test('getString 返回默认值', () {
      expect(sp.getString('missing'), '');
      expect(sp.getString('missing', defValue: 'fallback'), 'fallback');
    });
  });

  group('Bool 存取', () {
    test('setBool / getBool', () async {
      final ok = await sp.setBool('flag', true);
      expect(ok, isTrue);
      expect(sp.getBool('flag'), isTrue);
    });

    test('getBool 返回默认值', () {
      expect(sp.getBool('missing'), isFalse);
      expect(sp.getBool('missing', defValue: true), isTrue);
    });
  });

  group('Int 存取', () {
    test('setInt / getInt', () async {
      final ok = await sp.setInt('count', 42);
      expect(ok, isTrue);
      expect(sp.getInt('count'), 42);
    });

    test('getInt 返回默认值', () {
      expect(sp.getInt('missing'), 0);
      expect(sp.getInt('missing', defValue: -1), -1);
    });
  });

  group('Double 存取', () {
    test('setDouble / getDouble', () async {
      final ok = await sp.setDouble('ratio', 3.14);
      expect(ok, isTrue);
      expect(sp.getDouble('ratio'), 3.14);
    });

    test('getDouble 返回默认值', () {
      expect(sp.getDouble('missing'), 0.0);
      expect(sp.getDouble('missing', defValue: 1.5), 1.5);
    });
  });

  group('StringList 存取', () {
    test('setStringList / getStringList', () async {
      final ok = await sp.setStringList('tags', ['a', 'b', 'c']);
      expect(ok, isTrue);
      expect(sp.getStringList('tags'), ['a', 'b', 'c']);
    });

    test('getStringList 返回默认值', () {
      expect(sp.getStringList('missing'), isEmpty);
      expect(sp.getStringList('missing', defValue: ['x']), ['x']);
    });
  });

  group('JSON 存取', () {
    test('setJson / getJson 对象', () async {
      final ok = await sp.setJson('obj', {'name': 'test', 'value': 123});
      expect(ok, isTrue);
      final result = sp.getJson('obj') as Map<String, dynamic>;
      expect(result['name'], 'test');
      expect(result['value'], 123);
    });

    test('setJson / getJson 数组', () async {
      await sp.setJson('arr', [1, 2, 3]);
      final result = sp.getJson('arr') as List;
      expect(result, [1, 2, 3]);
    });

    test('setJson 无效对象返回 false', () async {
      // A circular reference or unencodable value → safeJsonEncode returns null
      final ok = await sp.setJson('bad', Object());
      expect(ok, isFalse);
    });

    test('getJson 不存在的 key 返回 null', () {
      expect(sp.getJson('missing'), isNull);
    });
  });

  group('exists / remove / clean', () {
    test('exists 判断 key 是否存在', () async {
      await sp.setString('hello', 'world');
      expect(sp.exists('hello'), isTrue);
      expect(sp.exists('nope'), isFalse);
    });

    test('remove 删除 key', () async {
      await sp.setString('hello', 'world');
      final ok = await sp.remove('hello');
      expect(ok, isTrue);
      expect(sp.exists('hello'), isFalse);
    });

    test('clean 清除所有数据', () async {
      await sp.setString('a', '1');
      await sp.setInt('b', 2);
      final ok = await sp.clean();
      expect(ok, isTrue);
      expect(sp.getKeys(), isEmpty);
    });
  });

  group('getKeys', () {
    test('返回所有已设置的 key', () async {
      await sp.setString('x', '1');
      await sp.setInt('y', 2);
      final keys = sp.getKeys();
      expect(keys, containsAll(['x', 'y']));
    });
  });

  group('flush', () {
    test('flush 是 no-op，不抛异常', () async {
      await sp.setString('before_flush', 'value');
      await expectLater(sp.flush(), completes);
      // 数据在 flush 后仍然可读
      expect(sp.getString('before_flush'), 'value');
    });
  });
}
