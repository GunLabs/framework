# Changelog

本包遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 规范，版本号遵循 [SemVer](https://semver.org/lang/zh-CN/)。

## [Unreleased]

### Changed
- `fluttertoast` 版本约束上移到 `framework`，统一由 `framework` 提供 `ToastService` 的上游版本边界：从 `^8.2.12` 升级到 `^9.1.0`。

### Rollback Plan（如需回退）
- 如需回退，只需将 `pubspec.yaml` 中的 `fluttertoast` 约束恢复为 `^8.2.12`。

## [0.1.0] - 2026-04-28

> 此版本包含 **若干 BREAKING 改动**，迁移说明见各条目下方。

### Added
- **i18n 键扩展**：`framework_messages.dart` 在所有 18 种语言上新增 11 个键，覆盖 Birthday picker / MultiSelector / 相对日期格式化等之前硬编码的中文文案：
  - `Framework.Birthday.{Title, ShowYear, HideYear, SolarTab, LunarTab}`
  - `Framework.Selector.{LimitReachedTitle, LimitReachedMessage}`
  - `Framework.Date.{Today, DaysAfter, DaysBefore}`（后两者支持 `@days` 参数）
- **`LogService.installDebugPrintHook()` / `uninstallDebugPrintHook()`** 公开 API：app 可按需开启/关闭 `debugPrint` 全局拦截；新增 `LogService.isDebugPrintHookInstalled` 状态查询。
- **stack trace tag 缓存**：`LogService` 解析调用方 tag 时引入 LRU 缓存（容量 256），同一调用点多次触发只走一次正则解析。

### Changed
- `fx_confirm_sheet` / `fx_menu_sheet` / `fx_birthday_picker_sheet` / `custom_form_item_birthday` / `MultiSelectorPage` 全部改为读取 `Framework.*.tr`，移除硬编码中文。
- `DateUtil.gtdDiffDateFormat` 现在通过 `Framework.Date.{Today,DaysAfter,DaysBefore}.tr` 输出，跟随当前 GetX locale 切换语言。其它 `gtdChineseFormat` / `formatWithWeekDay` 因明确为「中文/中国农历专用」语境保留中文输出，不变。
- `LogService` 默认 **不再** 在初始化时自动安装 `debugPrint` 拦截 hook，避免对 hot path 的隐性开销。改为显式 opt-in（见 BREAKING 段）。
- `LogService` 内部正则改为静态预编译 (`_packagePattern`)，避免每次解析重新构建。
- **pubspec.yaml**：`description` 改为有意义的描述；`version` 由 `0.0.1` 升至 `0.1.0` 标记 API 变更。

### Removed / BREAKING
- **`LogService` 不再自动安装 `debugPrint` hook**。
  - 影响：之前 framework 会自动把 `debugPrint(...)` 转发到 `LogService.debug` 并按调用方文件路径打 tag。这一行为现在默认关闭。
  - 迁移：希望保留旧行为的 app，请在 `main()` 里显式调用：
    ```dart
    void main() async {
      WidgetsFlutterBinding.ensureInitialized();
      LogService.installDebugPrintHook(); // 新增：保留旧行为
      // ... 其它初始化
    }
    ```
  - 推荐路径：项目代码直接使用 `LogService.instance.{trace,debug,info,warn,error,fatal}(tag, msg)`，不再依赖 `debugPrint` 自动打 tag。
- **`SpService.init()` 不再调用 `SecureStorageService.resetIfRequested()`**。
  - 影响：`--dart-define=RESET_SECURE_STORAGE=true` 在 `SpService.init()` 之后不再自动清空 Keychain。
  - 迁移：在 `main()` 中按需显式调用：
    ```dart
    await SpService.instance.init();
    await SecureStorageService.instance.resetIfRequested();
    ```
  - 动机：单一职责。`SpService` 只负责 SharedPreferences；安全存储操作归 `SecureStorageService` 自己管理。

### Fixed
- `LogService.log()` 内部当 `LogOutput.write()` 抛错时的 OUTPUT_ERROR 兜底：之前依赖 `_originalDebugPrint`（仅 hook 安装后才有值）；现改为优先用保存的原生 `debugPrint`，未安装时回退到全局 `debugPrint`。

### Notes
- `framework_export` / `framework_calendar` / `framework_charts` 子包未受本次变更影响。
- 旧 0.0.1 占位记录不再保留，本文件为权威变更日志。

---

## [0.0.1]

- 初始版本（来自工作区迁移前的代码）。
