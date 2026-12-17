import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/haptic_service.dart';
import 'fx_dialog.dart';

const double _cardPadding = 24;
const double _cardRadius = 16;
const double _buttonRadius = 16;
const double _buttonHeight = 50;
const double _elementSpacing = 16;
const double _smallSpacing = 12;

Future<bool?> showFxConfirmDialog(
  BuildContext context,
  String title,
  String content, {
  String? cancelText,
  String? confirmText,
}) {
  return showFxDialog(
    context,
    FxConfirmDialog(
      title: title,
      content: content,
      cancelText: cancelText ?? "Framework.Dialog.Cancel".tr,
      confirmText: confirmText ?? "Framework.Dialog.Confirm".tr,
    ),
  );
}

class FxConfirmDialog extends StatelessWidget {
  final String title;
  final String content;
  final String cancelText;
  final String confirmText;

  const FxConfirmDialog({
    super.key,
    required this.title,
    required this.content,
    required this.cancelText,
    required this.confirmText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color popupBackground =
        theme.dialogTheme.backgroundColor ??
        theme.colorScheme.surfaceContainerHigh;
    return Container(
      constraints: const BoxConstraints(minWidth: 300, maxWidth: 360),
      padding: const EdgeInsets.all(_cardPadding),
      decoration: BoxDecoration(
        color: popupBackground,
        borderRadius: BorderRadius.circular(_cardRadius),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.scrim.withValues(
              alpha: isDark ? 0.42 : 0.14,
            ),
            blurRadius: isDark ? 34 : 24,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.68 : 0.45,
          ),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 标题
          Text(
            title,
            textAlign: TextAlign.center,
            style: _titleTextStyle(
              theme,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: _smallSpacing),
          // 内容
          Text(
            content,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: _elementSpacing),
          // 按钮
          Row(
            children: [
              Expanded(child: _buildCancelButton(context)),
              const SizedBox(width: _smallSpacing),
              Expanded(child: _buildConfirmButton(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    final theme = Theme.of(context);
    return ElevatedButton(
      style: _secondaryButtonStyle(theme),
      onPressed: () {
        HapticService.instance.lightFeedback();
        Navigator.pop(context);
      },
      child: Text(cancelText),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    final theme = Theme.of(context);
    return ElevatedButton(
      style: _primaryButtonStyle(theme),
      onPressed: () {
        HapticService.instance.lightFeedback();
        Navigator.pop(context, true);
      },
      child: FittedBox(child: Text(confirmText)),
    );
  }
}

TextStyle _titleTextStyle(
  ThemeData theme, {
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
}) {
  return (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
    fontSize: fontSize ?? 24,
    fontWeight: fontWeight ?? FontWeight.w600,
    color: color ?? theme.colorScheme.onSurface,
    height: 1.2,
  );
}

ButtonStyle _primaryButtonStyle(ThemeData theme) {
  return ElevatedButton.styleFrom(
    elevation: 0,
    backgroundColor: theme.colorScheme.primary,
    foregroundColor: theme.colorScheme.onPrimary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_buttonRadius),
    ),
    minimumSize: const Size(double.infinity, _buttonHeight),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );
}

ButtonStyle _secondaryButtonStyle(ThemeData theme) {
  return ElevatedButton.styleFrom(
    elevation: 0,
    backgroundColor: theme.colorScheme.surfaceContainerHighest,
    foregroundColor: theme.colorScheme.onSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_buttonRadius),
    ),
    minimumSize: const Size(double.infinity, _buttonHeight),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );
}
