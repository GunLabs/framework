import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/log_service.dart';

// 单例机制：确保同一时间只显示一个 Loading Dialog
bool _isDialogShowing = false;
Completer<void>? _dialogCompleter;

/// 显示加载对话框（单例模式）
Future<void> showFxLoadingDialog(BuildContext context, {String? text}) async {
  if (_isDialogShowing) {
    LogService.instance.debug(
      'FxLoadingDialog',
      'Loading Dialog 已经在显示中，忽略重复调用',
    );
    return;
  }

  _isDialogShowing = true;
  _dialogCompleter = Completer<void>();

  final reduceMotion =
      MediaQuery.disableAnimationsOf(context) ||
      View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
  unawaited(
    showDialog(
      barrierDismissible: false,
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      animationStyle: reduceMotion
          ? const AnimationStyle(
              duration: Duration.zero,
              reverseDuration: Duration.zero,
            )
          : null,
      builder: (context) => FxLoadingDialog(text: text),
    ).then((_) {
      _isDialogShowing = false;
      if (!_dialogCompleter!.isCompleted) {
        _dialogCompleter!.complete();
      }
      _dialogCompleter = null;
    }),
  );

  return _dialogCompleter!.future;
}

/// 隐藏加载对话框
void hideFxLoadingDialog(BuildContext context) {
  if (_isDialogShowing) {
    Navigator.of(context, rootNavigator: true).pop();
    _isDialogShowing = false;
    if (_dialogCompleter != null && !_dialogCompleter!.isCompleted) {
      _dialogCompleter!.complete();
    }
  }
}

/// 现代化的加载对话框组件
class FxLoadingDialog extends StatefulWidget {
  final String? text;

  const FxLoadingDialog({super.key, this.text});

  @override
  State<FxLoadingDialog> createState() => _FxLoadingDialogState();
}

class _FxLoadingDialogState extends State<FxLoadingDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    if (reduceMotion) _animationController.value = 1;
  }

  void _startAnimations() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_animationController.value == 1) return;
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color:
                      Theme.of(context).dialogTheme.backgroundColor ??
                      Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 暗色 Material 3 的 primaryColor 等于 surface，转圈会和底色融在一起。
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),

                    if (widget.text != null) ...[
                      const SizedBox(height: 20),
                      Text(
                        widget.text!,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
