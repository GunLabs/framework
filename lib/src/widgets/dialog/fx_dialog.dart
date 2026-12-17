import 'package:flutter/material.dart';

Future<T?> showFxDialog<T>(
  BuildContext context,
  Widget child, {
  bool barrierDismissible = true,
}) {
  final reduceMotion =
      MediaQuery.disableAnimationsOf(context) ||
      View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
  return showGeneralDialog<T?>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200),
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return FxDialog(barrierDismissible: barrierDismissible, child: child);
        },
  );
}

class FxDialog extends StatelessWidget {
  final Widget child;
  final bool barrierDismissible;

  const FxDialog({
    super.key,
    required this.child,
    this.barrierDismissible = true,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GestureDetector(
      child: Material(
        type: MaterialType.transparency,
        child: ColoredBox(
          color: theme.colorScheme.scrim.withValues(alpha: 0.56),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: _ElasticScaleFadeIn(child: child),
            ),
          ),
        ),
      ),
      onTap: () {
        if (!barrierDismissible) return;
        Navigator.pop(context);
      },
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
