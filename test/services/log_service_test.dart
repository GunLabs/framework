import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

/// 测试用 LogOutput，收集所有日志记录
class _CollectorOutput implements LogOutput {
  final List<LogRecord> records = [];

  @override
  bool supportsTag(String tag) => true;

  @override
  void write(LogRecord record) {
    records.add(record);
  }

  void clear() => records.clear();
}

/// 仅接受指定 tag 的 LogOutput
class _TagFilterOutput implements LogOutput {
  final String acceptedTag;
  final List<LogRecord> records = [];

  _TagFilterOutput(this.acceptedTag);

  @override
  bool supportsTag(String tag) => tag == acceptedTag;

  @override
  void write(LogRecord record) {
    records.add(record);
  }
}

void main() {
  late LogService log;
  late _CollectorOutput collector;

  setUp(() {
    log = LogService.instance;
    log.clearOutputs();
    collector = _CollectorOutput();
    log.registerOutput(collector);
    log.setThreshold(LogLevel.trace);
  });

  group('日志级别过滤', () {
    test('低于阈值的日志不输出', () {
      log.setThreshold(LogLevel.warn);
      log.debug('test', 'should be filtered');
      log.info('test', 'should also be filtered');
      log.warn('test', 'should pass');
      expect(collector.records, hasLength(1));
      expect(collector.records.first.level, LogLevel.warn);
    });

    test('所有级别均可输出（trace 阈值）', () {
      log.trace('t', 'trace msg');
      log.debug('t', 'debug msg');
      log.info('t', 'info msg');
      log.warn('t', 'warn msg');
      log.error('t', 'error msg');
      log.fatal('t', 'fatal msg');
      expect(collector.records, hasLength(6));
    });
  });

  group('日志记录内容', () {
    test('包含正确的 tag 和 message', () {
      log.info('MyService', 'something happened');
      final record = collector.records.first;
      expect(record.tag, 'MyService');
      expect(record.message, 'something happened');
      expect(record.level, LogLevel.info);
    });

    test('包含 error 和 stackTrace', () {
      final error = Exception('test error');
      final stack = StackTrace.current;
      log.error('Svc', 'failed', error: error, stackTrace: stack);
      final record = collector.records.first;
      expect(record.error, error);
      expect(record.stackTrace, stack);
    });

    test('timestamp 自动生成', () {
      final before = DateTime.now();
      log.info('t', 'msg');
      final after = DateTime.now();
      final ts = collector.records.first.timestamp;
      expect(ts.isAfter(before) || ts.isAtSameMomentAs(before), isTrue);
      expect(ts.isBefore(after) || ts.isAtSameMomentAs(after), isTrue);
    });
  });

  group('多 Output 支持', () {
    test('所有 output 都收到日志', () {
      final collector2 = _CollectorOutput();
      log.registerOutput(collector2);
      log.info('t', 'msg');
      expect(collector.records, hasLength(1));
      expect(collector2.records, hasLength(1));
    });

    test('重复注册同一 output 不会重复输出', () {
      log.registerOutput(collector); // 再次注册
      log.info('t', 'msg');
      expect(collector.records, hasLength(1));
    });

    test('unregisterOutput 移除后不再输出', () {
      log.unregisterOutput(collector);
      log.info('t', 'msg');
      expect(collector.records, isEmpty);
    });
  });

  group('Tag 过滤', () {
    test('仅输出匹配 tag 的日志到对应 output', () {
      final filtered = _TagFilterOutput('API');
      log.registerOutput(filtered);

      log.info('API', 'api call');
      log.info('DB', 'db query');

      expect(filtered.records, hasLength(1));
      expect(filtered.records.first.tag, 'API');
      // collector 收到全部
      expect(collector.records, hasLength(2));
    });
  });

  group('LogService.instance 便捷方法', () {
    test('info 通过 LogService 输出', () {
      LogService.instance.info('Global', 'global info');
      expect(collector.records, hasLength(1));
      expect(collector.records.first.tag, 'Global');
      expect(collector.records.first.level, LogLevel.info);
    });

    test('error 通过 LogService 输出', () {
      LogService.instance.error('Global', 'global error');
      expect(collector.records, hasLength(1));
      expect(collector.records.first.level, LogLevel.error);
    });
  });
}
