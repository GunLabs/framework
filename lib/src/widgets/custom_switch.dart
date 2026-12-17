import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../services/haptic_service.dart';

class CustomSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double? scale;

  const CustomSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.scale,
  });

  @override
  State<CustomSwitch> createState() => _CustomSwitchState();
}

class _CustomSwitchState extends State<CustomSwitch>
    with SingleTickerProviderStateMixin {
  static const double _trackWidth = 51.0;
  static const double _trackHeight = 31.0;
  static const double _thumbSize = 27.0;
  static const Duration _animationDuration = Duration(milliseconds: 180);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
      value: widget.value ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(CustomSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double target = widget.value ? 1.0 : 0.0;
    if (oldWidget.value != widget.value) {
      _animateTo(target);
    } else if ((_controller.value - target).abs() > 0.001) {
      _animateTo(target);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    _controller.animateTo(
      target,
      curve: Curves.easeOutCubic,
      duration: _animationDuration,
    );
  }

  void _emitChanged(bool newValue) {
    if (newValue == widget.value) {
      return;
    }
    HapticService.instance.lightFeedback();
    widget.onChanged(newValue);
  }

  void _handleTap() {
    final bool target = !widget.value;
    _animateTo(target ? 1.0 : 0.0);
    _emitChanged(target);
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final double delta = (details.primaryDelta ?? 0.0) / _trackWidth;
    _controller.value = (_controller.value + delta).clamp(0.0, 1.0);
  }

  void _handleDragEnd(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0.0;
    final bool shouldTurnOn;
    if (velocity.abs() > 300) {
      shouldTurnOn = velocity > 0;
    } else {
      shouldTurnOn = _controller.value >= 0.5;
    }
    _animateTo(shouldTurnOn ? 1.0 : 0.0);
    _emitChanged(shouldTurnOn);
  }

  void _handleDragCancel() {
    _animateTo(widget.value ? 1.0 : 0.0);
  }

  Color _resolveTrackColor(BuildContext context, double t) {
    final theme = Theme.of(context);
    final Color onColor = theme.colorScheme.primary;
    final Color offColor = theme.brightness == Brightness.dark
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFD1D1D6);
    return Color.lerp(offColor, onColor, t) ?? onColor;
  }

  @override
  Widget build(BuildContext context) {
    final double scale = widget.scale ?? 1.0;
    return Transform.scale(
      scale: scale,
      alignment: Alignment.center,
      child: Semantics(
        checked: widget.value,
        inMutuallyExclusiveGroup: true,
        button: true,
        onTap: _handleTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleTap,
          onHorizontalDragStart: (_) => _controller.stop(),
          onHorizontalDragUpdate: _handleDragUpdate,
          onHorizontalDragEnd: _handleDragEnd,
          onHorizontalDragCancel: _handleDragCancel,
          child: SizedBox(
            width: _trackWidth,
            height: _trackHeight,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final double t = _controller.value;
                final Alignment alignment = Alignment.lerp(
                  Alignment.centerLeft,
                  Alignment.centerRight,
                  t,
                )!;
                final Color trackColor = _resolveTrackColor(context, t);
                final double shadowOpacity = lerpDouble(0.25, 0.4, t)!;
                final double blurRadius = lerpDouble(2, 6, t)!;

                return Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(_trackHeight / 2),
                  ),
                  child: Align(
                    alignment: alignment,
                    child: Container(
                      width: _thumbSize,
                      height: _thumbSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(_thumbSize / 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: shadowOpacity),
                            blurRadius: blurRadius,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}