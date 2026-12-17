import 'dart:convert';

import '../di/fx_service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/json_util.dart';
import 'log_service.dart';

class SpService {

  static final SpService _default = SpService._internal();
  SpService._internal();
  static SpService get instance =>
      FxServiceLocator.instance.find<SpService>() ?? _default;

  late SharedPreferences _preferences;
  bool _initialized = false;

  /// 是否已初始化
  bool get isInitialized => _initialized;

  /// 在测试环境中预注入首选项数据，避免直接依赖 shared_preferences。
  ///
  /// 仅供测试调用，业务代码请勿使用。
  static void setMockInitialValues(Map<String, Object> values) {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(values);
  }

  /// 重置测试宿主的初始化状态，使下一次 init 重新读取 mock preferences。
  static void resetForTest() {
    final service = FxServiceLocator.instance.find<SpService>() ?? _default;
    service._initialized = false;
  }

  /// 初始化 SpService，支持幂等调用（多次调用只会初始化一次）。
  ///
  /// **注意**：自 0.1.0 起，此方法 **不再** 自动调用 `SecureStorageService.resetIfRequested()`。
  /// 如果你的 app 依赖 `--dart-define=RESET_SECURE_STORAGE=true` 来清空 Keychain，请在
  /// `main()` 中显式调用：
  ///
  /// ```dart
  /// await SpService.instance.init();
  /// await SecureStorageService.instance.resetIfRequested();
  /// ```
  ///
  /// 这样做的目的是单一职责：SpService 只负责 SharedPreferences，安全存储归 SecureStorageService。
  Future<void> init() async {
    if (_initialized) return;
    try {
      _preferences = await SharedPreferences.getInstance();
      _initialized = true;
    } catch (e, st) {
      LogService.instance.fatal('SpService', 'init failed', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<bool> setString(String key, String value) =>
      _preferences.setString(key, value);

  String getString(String key, {String? defValue} ) {
    return _preferences.getString(key) ?? (defValue ?? '');
  }

  Future<bool> setBool(String key, bool value) =>
      _preferences.setBool(key, value);

  bool getBool(String key, {bool? defValue}) {
    return _preferences.getBool(key) ?? (defValue ?? false);
  }

  Future<bool> setInt(String key, int value) =>
      _preferences.setInt(key, value);

  int getInt(String key, {int? defValue}) {
    return _preferences.getInt(key) ?? (defValue ?? 0);
  }

  Future<bool> setDouble(String key, double value) =>
      _preferences.setDouble(key, value);

  double getDouble(String key, {double? defValue}) {
    return _preferences.getDouble(key) ?? (defValue ?? 0);
  }

  Future<bool> setStringList(String key, List<String> value) =>
      _preferences.setStringList(key, value);

  List<String> getStringList(String key, {List<String>? defValue}) {
    return _preferences.getStringList(key) ?? (defValue ?? []);
  }

  Future<bool> setJson(String key, Object value) {
    final String? json = JsonUtil.safeJsonEncode(value);
    if (json == null) return Future.value(false);
    return _preferences.setString(key, json);
  }
  
  Object? getJson(String key) {
    String value = getString(key);
    if (value.isNotEmpty) {
      try {
        return jsonDecode(value);
      } catch (e) {
        LogService.instance.error('SpService', 'getJson decode failed', error: e);
        return null;
      }
    }
    return null;
  }

  bool exists(String key) {
    return _preferences.containsKey(key);
  }
  Future<bool> remove(String key) => _preferences.remove(key);

  Future<bool> clean() => _preferences.clear();

  List<String> getKeys() {
    return _preferences.getKeys().toList();
  }

  /// No-op flush for lifecycle callers.
  ///
  /// SharedPreferences set* methods already return `Future<bool>` and await
  /// the native write, so there are no pending writes to flush. This method
  /// exists so lifecycle callers (e.g. `didChangeAppLifecycleState`) can call
  /// `flush()` without knowing the underlying storage implementation.
  Future<void> flush() async {}

}
