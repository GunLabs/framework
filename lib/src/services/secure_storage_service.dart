import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../di/fx_service_locator.dart';

import '../utils/dev_tools.dart';
import '../utils/json_util.dart';
import 'log_service.dart';
import 'storage_service.dart';

/// 用于加密存储敏感数据（如访问令牌、刷新令牌等）的安全存储服务。
/// 仅在确有安全需求时使用，普通配置数据仍推荐保留在 SpService。
class SecureStorageService implements StorageService {
  SecureStorageService._internal();
  static final SecureStorageService _default = SecureStorageService._internal();
  static SecureStorageService get instance =>
      FxServiceLocator.instance.find<SecureStorageService>() ?? _default;

  static const AndroidOptions _androidOptions = AndroidOptions();

  static const IOSOptions _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock,
  );

  // macOS 默认走 Data Protection Keychain，需要 `keychain-access-groups`
  // entitlement + 真实 Team ID 签名才能写入，debug/ad-hoc 签名下会报
  // -34018 errSecMissingEntitlement。回退到普通登录 Keychain（无需该
  // entitlement），代价是不支持跨 App 共享 Keychain 分组，本服务未使用
  // 该特性，无实际影响。
  static const MacOsOptions _macOsOptions = MacOsOptions(
    accessibility: KeychainAccessibility.first_unlock,
    usesDataProtectionKeychain: false,
  );

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<bool> setString(String key, String value) async {
    try {
      await _storage.write(
        key: key,
        value: value,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
        mOptions: _macOsOptions,
      );
      return true;
    } catch (e, st) {
      LogService.instance.error('SecureStorageService', 'setString failed (key=$key)', error: e, stackTrace: st);
      return false;
    }
  }

  /// 需要区分缺值与存储故障时，显式启用 [throwOnError]。
  @override
  Future<String?> getString(String key, {bool throwOnError = false}) async {
    try {
      return await _storage.read(
        key: key,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
        mOptions: _macOsOptions,
      );
    } catch (e, st) {
      LogService.instance.error('SecureStorageService', 'getString failed (key=$key)', error: e, stackTrace: st);
      if (throwOnError) rethrow;
      return null;
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      await _storage.delete(
        key: key,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
        mOptions: _macOsOptions,
      );
    } catch (e, st) {
      LogService.instance.error('SecureStorageService', 'remove failed (key=$key)', error: e, stackTrace: st);
    }
  }

  @override
  Future<bool> exists(String key) async {
    try {
      return await _storage.containsKey(
        key: key,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
        mOptions: _macOsOptions,
      );
    } catch (e, st) {
      LogService.instance.error('SecureStorageService', 'exists failed (key=$key)', error: e, stackTrace: st);
      return false;
    }
  }

  Future<void> clearAll() async {
    try {
      await _storage.deleteAll(
        aOptions: _androidOptions,
        iOptions: _iosOptions,
        mOptions: _macOsOptions,
      );
    } catch (e, st) {
      LogService.instance.error('SecureStorageService', 'clearAll failed', error: e, stackTrace: st);
    }
  }

  /// 在 main() 启动时调用，仅当编译时传入 `--dart-define=RESET_SECURE_STORAGE=true` 时，
  /// 才会清空所有 flutter_secure_storage 数据，并打印日志。
  ///
  /// 适用场景：开发/测试阶段需要清除 iOS Keychain 残留数据（卸载 App 不会清除 Keychain）。
  ///
  /// 使用方式（在 `main()` 的 `WidgetsFlutterBinding.ensureInitialized()` 之后调用）：
  /// ```dart
  /// await SecureStorageService.instance.resetIfRequested();
  /// ```
  ///
  /// 在 VS Code launch.json 或命令行中传入：
  /// ```
  /// --dart-define=RESET_SECURE_STORAGE=true
  /// ```
  Future<void> resetIfRequested() async {
    if (!kResetSecureStorageOnStartup) return;
    await clearAll();
    LogService.instance.info('SecureStorageService', '✅ RESET_SECURE_STORAGE=true — 已清空所有 flutter_secure_storage 数据');
  }

  Future<void> setJson(String key, Object value) async {
    try {
      final encoded = JsonUtil.safeJsonEncode(value);
      if (encoded != null) {
        await setString(key, encoded);
      }
    } catch (e, st) {
      LogService.instance.error('SecureStorageService', 'setJson failed (key=$key)', error: e, stackTrace: st);
    }
  }

  Future<dynamic> getJson(String key) async {
    try {
      final value = await getString(key);
      if (value == null || value.isEmpty) {
        return null;
      }
      return JsonUtil.safeJsonDecode(value);
    } catch (e, st) {
      LogService.instance.error('SecureStorageService', 'getJson failed (key=$key)', error: e, stackTrace: st);
      return null;
    }
  }
}
