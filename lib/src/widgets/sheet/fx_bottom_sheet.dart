import 'package:flutter/material.dart';

import '../../animation/custom_animation.dart';

/// 框架统一的 BottomSheet 入口，默认使用框架动画样式。
Future<T?> showFxBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  AnimationStyle? animationStyle,
  Color? backgroundColor,
  double? elevation,
  ShapeBorder? shape,
  Clip? clipBehavior,
  BoxConstraints? constraints,
  bool isScrollControlled = false,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool showDragHandle = false,
  bool useSafeArea = false,
  Color? barrierColor,
  Offset? anchorPoint,
  RouteSettings? routeSettings,
  AnimationController? transitionAnimationController,
}) {
  return showModalBottomSheet<T>(
    context: context,
    builder: builder,
    backgroundColor: backgroundColor,
    elevation: elevation,
    shape: shape,
    clipBehavior: clipBehavior,
    constraints: constraints,
    isScrollControlled: isScrollControlled,
    useRootNavigator: useRootNavigator,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: showDragHandle,
    useSafeArea: useSafeArea,
    barrierColor: barrierColor,
    anchorPoint: anchorPoint,
    routeSettings: routeSettings,
    transitionAnimationController: transitionAnimationController,
    sheetAnimationStyle: animationStyle ?? FxAnimationStyles.sheet,
  );
}

class FxAnimationStyles {
  FxAnimationStyles._();

  /// 默认 BottomSheet 动画样式。
  static AnimationStyle sheet = customSheetAnimationStyle;
}
