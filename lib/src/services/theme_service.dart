import 'package:flutter/material.dart';

import '../config/framework_config.dart';
import '../di/fx_service_locator.dart';


class ThemeService {

  static final ThemeService _default = ThemeService._internal();
  ThemeService._internal();
  static ThemeService get instance =>
      FxServiceLocator.instance.find<ThemeService>() ?? _default;

  /// 主题模式变化回调，由 framework 初始化时注入（如 Get.changeThemeMode）
  void Function(ThemeMode mode)? onThemeModeChanged;

  /// 由 buildFrameworkApp 注入的主题适配器，
  /// 使 getLightTheme/getDarkTheme 返回 app 实际配置的主题。
  ThemeAdapter? _adapter;

  /// 注入主题适配器。调用后 getLightTheme/getDarkTheme 将委托适配器。
  void configure(ThemeAdapter adapter) {
    _adapter = adapter;
  }

  /// 根据当前主题模式返回对应主题数据
  ///
  /// 使用 [isDarkMode] 内部状态判断，保证与 [switchTheme]/[toggleTheme] 一致。
  ThemeData getThemeData(BuildContext context) {
    return _isDarkMode ? getDarkTheme() : getLightTheme();
  }

  /// 获取当前主题数据（无需 context）
  ThemeData get currentTheme => _isDarkMode ? getDarkTheme() : getLightTheme();

  bool _isDarkMode = false;

  /// 当前是否为暗色模式（只读）
  bool get isDarkMode => _isDarkMode;

  /// 初始化主题
  /// [darkMode] 是否使用暗色主题
  void initializeTheme(bool darkMode) {
    _isDarkMode = darkMode;
  }

  /// 切换主题模式（亮色/暗色）
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    onThemeModeChanged?.call(_isDarkMode ? ThemeMode.dark : ThemeMode.light);
  }

  /// 切换到指定主题模式
  void switchTheme(bool darkMode) {
    _isDarkMode = darkMode;
    onThemeModeChanged?.call(darkMode ? ThemeMode.dark : ThemeMode.light);
  }

  /// 获取亮色主题数据
  ///
  /// 优先使用已配置的 [ThemeAdapter]，未配置时回退到系统默认 Material 3 亮色主题。
  ThemeData getLightTheme() {
    return _adapter?.lightTheme ?? ThemeData.light(useMaterial3: true);
  }

  /// 获取暗色主题数据
  ///
  /// 优先使用已配置的 [ThemeAdapter]，未配置时回退到系统默认 Material 3 暗色主题。
  ThemeData getDarkTheme() {
    return _adapter?.darkTheme ?? ThemeData.dark(useMaterial3: true);
  }

}
