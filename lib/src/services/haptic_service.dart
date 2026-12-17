import 'dart:async';

import '../di/fx_service_locator.dart';
import 'package:haptic_feedback/haptic_feedback.dart';

/// 触觉反馈服务（单例模式）
/// 封装 Flutter 内置震动功能，提供符合人机交互规范的触觉反馈
/// 通过阈值控制防止高频触发（300ms冷却时间）
class HapticService {

  static final HapticService _default = HapticService._internal();
  HapticService._internal();
  static HapticService get instance =>
      FxServiceLocator.instance.find<HapticService>() ?? _default;

  // 最后震动时间戳
  DateTime? _lastVibrate;
  // 冷却时间（毫秒）
  static const _cooldown = 300;
  bool _enable = true;

  void enable() => _enable = true;
  void disable() => _enable = false;

  /// [通用型轻量反馈]
  /// 适用场景：按钮点击、选项切换、滑动操作
  /// 效果描述：极短促的微震（iOS≈3ms，Android≈15ms）
  /// 平台差异：iOS Taptic Engine / Android VibrationEffect.EFFECT_TICK
  void lightFeedback() {
    if (!_enable) return;
    _executeWithCooldown(() => Haptics.vibrate(HapticsType.light));
  }

  /// [中度确认反馈]
  /// 适用场景：操作确认、表单提交、重要选项变更
  /// 效果描述：明显的中等强度震动（iOS≈10ms，Android≈50ms）
  /// 平台差异：iOS 物理按键触感 / Android VibrationEffect.EFFECT_HEAVY_CLICK
  void confirmFeedback() {
    if (!_enable) return;
    _executeWithCooldown(() => Haptics.vibrate(HapticsType.medium));
  }

  /// [强效警示反馈]
  /// 适用场景：错误提示、支付失败、危险操作
  /// 效果描述：强烈的持续震动（iOS≈15ms，Android≈100ms）
  /// 平台差异：iOS 系统级警告 / Android VibrationEffect.EFFECT_DOUBLE_CLICK
  void warningFeedback() {
    if (!_enable) return;
    _executeWithCooldown(() => Haptics.vibrate(HapticsType.heavy));
  }

  /// [选择器反馈]
  /// 适用场景：滚轮选择、数值调节、分段控件
  /// 效果描述：清脆的点击感（iOS≈1ms，Android≈10ms）
  /// 平台差异：iOS 非线性滚轮反馈 / Android 虚拟键盘敲击
  void pickerFeedback() {
    if (!_enable) return;
    Haptics.vibrate(HapticsType.selection);
  }

  /// [成功状态反馈]
  /// 适用场景：支付成功、操作完成、状态达成
  /// 效果描述：两次短震动组合（iOS≈10ms+5ms，Android≈50ms+30ms）
  /// 平台差异：iOS 系统成功提示 / Android 自定义组合震动
  void successFeedback() async {
    if (!_enable) return;
    if (_checkCooldown()) return;
    unawaited(Haptics.vibrate(HapticsType.medium));
    await Future.delayed(const Duration(milliseconds: 50));
    unawaited(Haptics.vibrate(HapticsType.light));
    _updateTimestamp();
  }

  /// [渐进增强型反馈]
  /// 适用场景：滑动调节、音量控制、缩放操作
  /// 参数说明：[progress] 0.0-1.0 表示操作进度
  void progressiveFeedback(double progress) {
    if (!_enable) return;
    final intensity = progress.clamp(0.0, 1.0);
    if (intensity > 0.7) {
      Haptics.vibrate(HapticsType.heavy);
    } else if (intensity > 0.3) {
      Haptics.vibrate(HapticsType.medium);
    }
  }

  // 执行带冷却时间的震动
  void _executeWithCooldown(Function() action) {
    if (_checkCooldown()) return;
    action();
    _updateTimestamp();
  }

  // 检查冷却时间
  bool _checkCooldown() {
    final now = DateTime.now();
    return _lastVibrate != null &&
        now.difference(_lastVibrate!).inMilliseconds < _cooldown;
  }

  // 更新时间戳
  void _updateTimestamp() {
    _lastVibrate = DateTime.now();
  }
}