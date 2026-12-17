import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 通用 Cupertino 风格 Picker 底部弹出容器
///
/// 封装了所有 picker 共享的布局逻辑：
/// - showCupertinoModalPopup 调用
/// - barrierColor
/// - Align(bottomCenter) + 弹性缩放动画
/// - Container（高度、宽度自适应、圆角装饰）
/// - Column（ModernHeaderIndicator + Expanded child）
class CupertinoPickerShell extends StatelessWidget {
  final double height;
  final Widget child;
  final Color? backgroundColor;
  final BoxDecoration? decorationOverride;

  const CupertinoPickerShell({
    super.key,
    required this.height,
    required this.child,
    this.backgroundColor,
    this.decorationOverride,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isWideScreen =
        defaultTargetPlatform == TargetPlatform.macOS || screenWidth >= 600;

    final decoration =
        decorationOverride ??
        BoxDecoration(
          color:
              backgroundColor ??
              theme.bottomSheetTheme.backgroundColor ??
              theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.scrim.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.42 : 0.14,
              ),
              blurRadius: theme.brightness == Brightness.dark ? 34 : 24,
              offset: const Offset(0, 8),
            ),
          ],
        );

    return Align(
      alignment: Alignment.bottomCenter,
      child: _ElasticScaleFadeIn(
        child: Container(
          height: height,
          width: isWideScreen ? 400 : null,
          margin: EdgeInsets.only(
            left: isWideScreen ? 0 : 16,
            right: isWideScreen ? 0 : 16,
            bottom:
                MediaQuery.viewInsetsOf(context).bottom +
                MediaQuery.paddingOf(context).bottom +
                32,
          ),
          decoration: decoration,
          child: Column(
            children: [
              const SizedBox(height: 12),
              const _HeaderIndicator(),
              const SizedBox(height: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIndicator extends StatelessWidget {
  const _HeaderIndicator();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: isDark
            ? const Color.fromRGBO(255, 255, 255, 0.2)
            : const Color.fromRGBO(0, 0, 0, 0.1),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _ElasticScaleFadeIn extends StatelessWidget {
  const _ElasticScaleFadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    return TweenAnimationBuilder<double>(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 800),
      curve: Curves.elasticOut,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (_, progress, c) => Transform.scale(
        scale: (0.8 + 0.2 * progress).clamp(0.0, 2.0),
        child: Opacity(opacity: progress.clamp(0.0, 1.0), child: c),
      ),
      child: child,
    );
  }
}
