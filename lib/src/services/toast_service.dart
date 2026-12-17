import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../di/fx_service_locator.dart';

import 'log_service.dart';

const double _toastHorizontalPadding = 24;
const double _toastVerticalPadding = 12;
const double _toastFontSize = 16;

/// macOS toast 语义。外观由 app 的 [ToastMacPresenter] 决定。
enum ToastTone { neutral, success, error, warning }

/// macOS 上替换 FToast 的展示回调。未设置时仍走内置 FToast。
typedef ToastMacPresenter =
    void Function(
      BuildContext context,
      String message,
      ToastTone tone,
      Duration duration,
    );

/// iOS 上替换 Fluttertoast 的展示回调。
/// 返回 true 表示 app 已绘制。返回 false 时仍走 Fluttertoast。
typedef ToastIosPresenter =
    bool Function(
      BuildContext context,
      String message,
      ToastTone tone,
      Duration duration,
    );

/// iPad 上替换系统 toast 的展示回调。未设置时仍走原生 toast。
typedef ToastIpadPresenter =
    void Function(
      BuildContext context,
      String message,
      ToastTone tone,
      Duration duration,
    );

class ToastService {
  static final ToastService _default = ToastService._internal();

  ToastService._internal();

  static ToastService get instance =>
      FxServiceLocator.instance.find<ToastService>() ?? _default;

  // 检查是否需要使用 FToast（macOS 不支持原生 toast）
  bool get _useFToast => defaultTargetPlatform == TargetPlatform.macOS;

  // FToast 实例
  FToast? _fToast;

  ToastMacPresenter? _macPresenter;
  ToastIpadPresenter? _ipadPresenter;

  /// 仅 macOS 生效。用于让 app 自己绘制底部 toast，避免 FToast 把内容拉满窗口。
  void setMacPresenter(ToastMacPresenter? presenter) {
    _macPresenter = presenter;
  }

  ToastIosPresenter? _iosPresenter;

  /// 仅 iOS 生效。未设置时仍走 Fluttertoast，其它 app 不受影响。
  void setIosPresenter(ToastIosPresenter? presenter) {
    _iosPresenter = presenter;
  }

  void setIpadPresenter(ToastIpadPresenter? presenter) {
    _ipadPresenter = presenter;
  }

  // 初始化 FToast（需要在有 context 时调用）
  void _ensureFToastInitialized(BuildContext context) {
    _fToast ??= FToast();
    _fToast!.init(context);
  }

  // 获取全局 context（每个来源均校验 mounted，避免使用已卸载的 context）
  BuildContext? get _globalContext {
    // 优先使用 Get.overlayContext，因为它保证能找到 Overlay
    final overlayCtx = Get.overlayContext;
    if (overlayCtx != null && overlayCtx.mounted) return overlayCtx;

    // 其次尝试 Get.context
    final ctx = Get.context;
    if (ctx != null && ctx.mounted) return ctx;

    // 最后尝试 focusManager，但 primaryFocus 的 context 可能已卸载，必须校验
    try {
      final focusCtx =
          WidgetsBinding.instance.focusManager.primaryFocus?.context;
      if (focusCtx != null && focusCtx.mounted) return focusCtx;
    } catch (_) {
      // ignore
    }

    return null;
  }

  Widget _buildToastWidget(String message, Color backgroundColor) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: _toastHorizontalPadding,
        vertical: _toastVerticalPadding,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25.0),
        color: backgroundColor,
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: _toastFontSize),
      ),
    );
  }

  void _showFToast(
    String message,
    Color backgroundColor,
    ToastGravity gravity,
    ToastTone tone, {
    Duration duration = const Duration(seconds: 2),
  }) {
    final context = _globalContext;
    if (context == null) {
      LogService.instance.warn(
        'ToastService',
        'Cannot show toast, no valid BuildContext available',
      );
      return;
    }

    final presenter = _macPresenter;
    if (presenter != null) {
      presenter(context, message, tone, duration);
      return;
    }

    _ensureFToastInitialized(context);

    _fToast?.showToast(
      child: _buildToastWidget(message, backgroundColor),
      gravity: gravity,
      toastDuration: duration,
    );
  }

  void _showNativeToast(
    String message,
    Color backgroundColor,
    ToastGravity gravity, {
    Toast toastLength = Toast.LENGTH_SHORT,
  }) {
    Future<void>(() async {
      try {
        await Fluttertoast.showToast(
          msg: message,
          toastLength: toastLength,
          gravity: gravity,
          timeInSecForIosWeb: 1,
          backgroundColor: backgroundColor,
          textColor: Colors.white,
          fontSize: _toastFontSize,
        );
      } catch (e, st) {
        LogService.instance.warn(
          'ToastService',
          'Native toast unavailable, skip showing message: $message',
          error: e,
          stackTrace: st,
        );
      }
    });
  }

  void _show(
    String message,
    Color backgroundColor,
    ToastGravity gravity,
    ToastTone tone, {
    Toast toastLength = Toast.LENGTH_SHORT,
    Duration fToastDuration = const Duration(seconds: 2),
  }) {
    if (_useFToast) {
      _showFToast(
        message,
        backgroundColor,
        gravity,
        tone,
        duration: fToastDuration,
      );
      return;
    }
    final ipadPresenter = _ipadPresenter;
    final context = _globalContext;
    if (ipadPresenter != null && context != null) {
      ipadPresenter(context, message, tone, fToastDuration);
      return;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        _tryIosPresenter(message, tone, fToastDuration)) {
      return;
    }
    _showNativeToast(
      message,
      backgroundColor,
      gravity,
      toastLength: toastLength,
    );
  }

  bool _tryIosPresenter(String message, ToastTone tone, Duration duration) {
    final presenter = _iosPresenter;
    if (presenter == null) return false;
    final context = _globalContext;
    if (context == null) return false;
    return presenter(context, message, tone, duration);
  }

  void showText(String message, {ToastGravity gravity = ToastGravity.CENTER}) {
    _show(
      message,
      Colors.black.withValues(alpha: 0.8),
      gravity,
      ToastTone.neutral,
    );
  }

  void showLongText(
    String message, {
    ToastGravity gravity = ToastGravity.CENTER,
  }) {
    _show(
      message,
      Colors.black.withValues(alpha: 0.8),
      gravity,
      ToastTone.neutral,
      toastLength: Toast.LENGTH_LONG,
      fToastDuration: const Duration(seconds: 4),
    );
  }

  void showSuccess(
    String message, {
    ToastGravity gravity = ToastGravity.CENTER,
  }) {
    _show(
      message,
      Colors.green.withValues(alpha: 0.8),
      gravity,
      ToastTone.success,
    );
  }

  void showError(String message, {ToastGravity gravity = ToastGravity.CENTER}) {
    _show(message, Colors.red.withValues(alpha: 0.8), gravity, ToastTone.error);
  }

  void showWarning(
    String message, {
    ToastGravity gravity = ToastGravity.CENTER,
  }) {
    _show(
      message,
      Colors.orange.withValues(alpha: 0.8),
      gravity,
      ToastTone.warning,
    );
  }
}
