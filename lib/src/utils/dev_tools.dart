/// 开发调试工具集
///
/// 此文件中的所有能力均通过编译时 dart-define 标志控制，生产包零影响。
/// 禁止在此文件中引入任何业务逻辑或运行时副作用。
library;

/// 是否请求在启动时清空 flutter_secure_storage（Keychain）。
///
/// 通过 `--dart-define=RESET_SECURE_STORAGE=true` 启用。
/// 详见 [package:framework] README 的「开发调试」章节。
const bool kResetSecureStorageOnStartup = bool.fromEnvironment(
  'RESET_SECURE_STORAGE',
);
