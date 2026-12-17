import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  group('FxResult', () {
    group('FxSuccess', () {
      test('isSuccess true, isFailure false', () {
        const result = FxResult.success(42);
        expect(result.isSuccess, isTrue);
        expect(result.isFailure, isFalse);
      });

      test('valueOrNull 返回值', () {
        const result = FxResult.success('hello');
        expect(result.valueOrNull, 'hello');
      });

      test('errorOrNull 为 null', () {
        const result = FxResult.success(1);
        expect(result.errorOrNull, isNull);
        expect(result.messageOrNull, isNull);
      });

      test('getOrDefault 返回 success 值', () {
        const result = FxResult.success(10);
        expect(result.getOrDefault(0), 10);
      });

      test('void success: FxResult<void>', () {
        const FxResult<void> result = FxResult.success(null);
        expect(result.isSuccess, isTrue);
        // void 类型不能用 valueOrNull，用 isSuccess 判断即可
      });

      test('toString 包含值', () {
        const result = FxResult.success(99);
        expect(result.toString(), contains('99'));
      });
    });

    group('FxFailure', () {
      test('isFailure true, isSuccess false', () {
        final result = FxResult<int>.failure(Exception('err'));
        expect(result.isFailure, isTrue);
        expect(result.isSuccess, isFalse);
      });

      test('errorOrNull 返回 error', () {
        final error = Exception('boom');
        final result = FxResult<void>.failure(error, 'something broke');
        expect(result.errorOrNull, error);
        expect(result.messageOrNull, 'something broke');
      });

      test('valueOrNull 为 null', () {
        final result = FxResult<String>.failure(Exception('err'));
        expect(result.valueOrNull, isNull);
      });

      test('getOrDefault 返回 defaultValue', () {
        final result = FxResult<int>.failure(Exception('err'));
        expect(result.getOrDefault(99), 99);
      });

      test('toString 包含 error 信息', () {
        final result = FxResult<void>.failure(Exception('test'), 'msg');
        expect(result.toString(), contains('msg'));
      });
    });

    group('fold', () {
      test('success 走 onSuccess', () {
        const result = FxResult.success(5);
        final out = result.fold(
          onSuccess: (v) => 'ok:$v',
          onFailure: (_, __) => 'fail',
        );
        expect(out, 'ok:5');
      });

      test('failure 走 onFailure', () {
        final result = FxResult<int>.failure(Exception('err'), 'oops');
        final out = result.fold(
          onSuccess: (v) => 'ok',
          onFailure: (_, msg) => 'fail:$msg',
        );
        expect(out, 'fail:oops');
      });
    });

    group('pattern matching', () {
      test('switch on FxSuccess', () {
        const FxResult<int> result = FxResult.success(7);
        final label = switch (result) {
          FxSuccess(:final value) => 'success:$value',
          FxFailure(:final message) => 'failure:$message',
        };
        expect(label, 'success:7');
      });

      test('switch on FxFailure', () {
        final FxResult<int> result = FxResult.failure(Exception('x'), 'bad');
        final label = switch (result) {
          FxSuccess(:final value) => 'success:$value',
          FxFailure(:final message) => 'failure:$message',
        };
        expect(label, 'failure:bad');
      });
    });
  });
}
