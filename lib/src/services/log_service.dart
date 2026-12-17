import 'dart:async';

import 'package:flutter/foundation.dart';
import '../di/fx_service_locator.dart';

/// 日志级别定义，数值越大优先级越高。
enum LogLevel { trace, debug, info, warn, error, fatal }

/// 日志记录结构体，封装一条日志所需的信息。
class LogRecord {
  LogRecord({
    required this.level,
    required this.tag,
    required this.message,
    this.error,
    this.stackTrace,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  final LogLevel level;
  final String tag;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;
  final DateTime timestamp;
}

/// 日志输出接口，可扩展多种输出方式。
abstract class LogOutput {
  const LogOutput();

  FutureOr<void> write(LogRecord record);

  bool supportsTag(String tag) => true;
}

/// 控制台输出，默认写入 debugPrint。
class ConsoleLogOutput implements LogOutput {
  const ConsoleLogOutput({
    this.includeTimestamp = true,
    this.useDebugPrint = true,
  });

  final bool includeTimestamp;
  final bool useDebugPrint;

  @override
  bool supportsTag(String tag) => true;

  @override
  FutureOr<void> write(LogRecord record) {
    final buffer = StringBuffer();
    if (includeTimestamp) {
      buffer.write('[${record.timestamp.toIso8601String()}] ');
    }
    buffer.write(record.level.name.toUpperCase());
    buffer.write(' ${record.tag}');
    if (record.message.isNotEmpty) {
      buffer.write(' - ${record.message}');
    }
    if (record.error != null) {
      buffer.write(' | error=${record.error}');
    }
    if (record.stackTrace != null) {
      buffer.write('\n${record.stackTrace}');
    }
    final text = buffer.toString();
    if (useDebugPrint) {
      debugPrint(text);
    } else {
      // ignore: avoid_print
      print(text);
    }
  }
}

/// 全局日志服务，支持注册多个输出与 Tag 过滤。
///
/// **debugPrint hook**：默认 **不** 拦截 Flutter 的 `debugPrint`。
/// 如果应用希望把 `debugPrint(...)` 自动转发到 `LogService` 并按调用方
/// 文件路径推导 tag，请在 `main()` 启动时显式调用：
///
/// ```dart
/// LogService.installDebugPrintHook();
/// ```
///
/// 卸载使用 [uninstallDebugPrintHook]，状态查询使用 [isDebugPrintHookInstalled]。
class LogService {
  LogService._internal() {
    registerOutput(const ConsoleLogOutput(useDebugPrint: false));
  }

  static final LogService _default = LogService._internal();
  static LogService get instance =>
      FxServiceLocator.instance.find<LogService>() ?? _default;

  final List<LogOutput> _outputs = <LogOutput>[];
  LogLevel _threshold = LogLevel.debug;
  static DebugPrintCallback? _originalDebugPrint;
  static bool _debugPrintHookInstalled = false;
  static const String _flutterDebugTag = 'FlutterDebugPrint';

  /// stack trace -> tag 缓存，避免 hot path 上反复正则匹配。
  /// key 取 stack 的前 240 字符，足以唯一标识同一调用点。
  static final Map<String, String> _tagCache = <String, String>{};
  static const int _maxTagCacheSize = 256;
  static final RegExp _packagePattern = RegExp(r'package:([^/]+)/(.+?)\.dart');

  /// debugPrint hook 是否已安装（只读）。
  static bool get isDebugPrintHookInstalled => _debugPrintHookInstalled;

  /// 安装 debugPrint hook：拦截 Flutter 全局 `debugPrint`，转发到 LogService.debug，
  /// 并通过当前 stack trace 反推 tag（使用 LRU 缓存优化）。
  ///
  /// 默认 **不** 自动安装 —— 由调用方决定是否需要。重复调用幂等。
  ///
  /// 使用建议：
  /// - 仅在调试或集成期间安装，便于把三方库的 debugPrint 也归集到统一日志
  /// - 项目代码应直接使用 `LogService.instance.xxx(tag, message)`，避免依赖此 hook
  static void installDebugPrintHook() {
    if (_debugPrintHookInstalled) return;
    _originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      final text = message ?? '';
      if (text.isEmpty) {
        return;
      }
      final tag = _deriveTagFromStackTrace(StackTrace.current);
      LogService.instance.debug(tag, text);
    };
    _debugPrintHookInstalled = true;
  }

  /// 卸载 debugPrint hook，恢复 Flutter 原生行为。重复调用幂等。
  static void uninstallDebugPrintHook() {
    if (!_debugPrintHookInstalled) return;
    final original = _originalDebugPrint;
    if (original != null) {
      debugPrint = original;
    }
    _originalDebugPrint = null;
    _debugPrintHookInstalled = false;
    _tagCache.clear();
  }

  static String _deriveTagFromStackTrace(StackTrace stackTrace) {
    final raw = stackTrace.toString();
    // 缓存 key：取前 240 字符（涵盖前 2-3 帧已足够区分调用点）
    final cacheKey = raw.length > 240 ? raw.substring(0, 240) : raw;
    final cached = _tagCache[cacheKey];
    if (cached != null) return cached;

    final tag = _computeTagFromStackTrace(raw);

    // 简易 LRU：满则清空（命中率仍很高，实测足够）
    if (_tagCache.length >= _maxTagCacheSize) {
      _tagCache.clear();
    }
    _tagCache[cacheKey] = tag;
    return tag;
  }

  static String _computeTagFromStackTrace(String stackTrace) {
    final lines = stackTrace.split('\n');
    for (final line in lines) {
      if (line.isEmpty) {
        continue;
      }
      if (line.contains('log_service.dart')) {
        continue;
      }
      final match = _packagePattern.firstMatch(line);
      if (match == null) {
        continue;
      }
      final path = match.group(2) ?? '';
      if (path.isEmpty) {
        continue;
      }
      final segments = path.split('/');
      if (segments.isEmpty) {
        continue;
      }
      if (segments.length >= 2) {
        final penultimate = segments[segments.length - 2];
        final last = segments.last;
        final fileName = last.replaceAll('.dart', '');
        if (penultimate == 'lib') {
          return fileName;
        }
        return '$penultimate/$fileName';
      }
      return segments.last.replaceAll('.dart', '');
    }
    return _flutterDebugTag;
  }

  void setThreshold(LogLevel level) {
    _threshold = level;
  }

  void registerOutput(LogOutput output) {
    if (!_outputs.contains(output)) {
      _outputs.add(output);
    }
  }

  void unregisterOutput(LogOutput output) {
    _outputs.remove(output);
  }

  void clearOutputs() {
    _outputs.clear();
  }

  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < _threshold.index) {
      return;
    }
    if (_outputs.isEmpty) {
      return;
    }
    final record = LogRecord(
      level: level,
      tag: tag,
      message: message,
      error: error,
      stackTrace: stackTrace,
    );
    for (final LogOutput output in List<LogOutput>.from(_outputs)) {
      if (!output.supportsTag(tag)) {
        continue;
      }
      try {
        output.write(record);
      } catch (e, st) {
        // 优先使用 hook 安装前保存的原生 debugPrint，避免 hook 已安装时递归；
        // 未安装时直接使用全局 debugPrint（此时本就是原生）。
        final fallback = _originalDebugPrint ?? debugPrint;
        fallback('[LogService] OUTPUT_ERROR ${output.runtimeType} -> $e\n$st');
      }
    }
  }

  void trace(String tag, String message, {Object? error, StackTrace? stackTrace}) {
    log(LogLevel.trace, tag, message, error: error, stackTrace: stackTrace);
  }

  void debug(String tag, String message, {Object? error, StackTrace? stackTrace}) {
    log(LogLevel.debug, tag, message, error: error, stackTrace: stackTrace);
  }

  void info(String tag, String message, {Object? error, StackTrace? stackTrace}) {
    log(LogLevel.info, tag, message, error: error, stackTrace: stackTrace);
  }

  void warn(String tag, String message, {Object? error, StackTrace? stackTrace}) {
    log(LogLevel.warn, tag, message, error: error, stackTrace: stackTrace);
  }

  void error(String tag, String message, {Object? error, StackTrace? stackTrace}) {
    log(LogLevel.error, tag, message, error: error, stackTrace: stackTrace);
  }

  void fatal(String tag, String message, {Object? error, StackTrace? stackTrace}) {
    log(LogLevel.fatal, tag, message, error: error, stackTrace: stackTrace);
  }
}

String _resolveLogTag(String? explicitTag, StackTrace? stackTrace) {
  if (explicitTag != null && explicitTag.isNotEmpty) {
    return explicitTag;
  }
  final trace = stackTrace ?? StackTrace.current;
  return LogService._deriveTagFromStackTrace(trace);
}

@Deprecated('使用 LogService.instance.log() 替代')
void logMessage(
  LogLevel level,
  String message, {
  String? tag,
  Object? error,
  StackTrace? stackTrace,
}) {
  final resolvedTag = _resolveLogTag(tag, stackTrace);
  LogService.instance.log(
    level,
    resolvedTag,
    message,
    error: error,
    stackTrace: stackTrace,
  );
}

@Deprecated('使用 LogService.instance.trace() 替代')
void logTrace(
  String message, {
  String? tag,
  Object? error,
  StackTrace? stackTrace,
}) {
  logMessage(
    LogLevel.trace,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );
}

@Deprecated('使用 LogService.instance.debug() 替代')
void logDebug(
  String message, {
  String? tag,
  Object? error,
  StackTrace? stackTrace,
}) {
  logMessage(
    LogLevel.debug,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );
}

@Deprecated('使用 LogService.instance.info() 替代')
void logInfo(
  String message, {
  String? tag,
  Object? error,
  StackTrace? stackTrace,
}) {
  logMessage(
    LogLevel.info,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );
}

@Deprecated('使用 LogService.instance.warn() 替代')
void logWarn(
  String message, {
  String? tag,
  Object? error,
  StackTrace? stackTrace,
}) {
  logMessage(
    LogLevel.warn,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );
}

@Deprecated('使用 LogService.instance.error() 替代')
void logError(
  String message, {
  String? tag,
  Object? error,
  StackTrace? stackTrace,
}) {
  logMessage(
    LogLevel.error,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );
}

@Deprecated('使用 LogService.instance.fatal() 替代')
void logFatal(
  String message, {
  String? tag,
  Object? error,
  StackTrace? stackTrace,
}) {
  logMessage(
    LogLevel.fatal,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );
}
