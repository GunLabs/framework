import 'package:flutter/material.dart';

import '../../services/haptic_service.dart';
import 'fx_dialog.dart';

const double _cardPadding = 24;
const double _cardRadius = 16;
const double _buttonRadius = 16;
const double _buttonHeight = 50;
const double _elementSpacing = 16;
const double _smallSpacing = 12;

/// 多选择对话框选项
class FxMultiChoiceOption {
  final String text;
  final IconData? icon;
  final Color? color;
  final bool isPrimary;
  final dynamic value;

  const FxMultiChoiceOption({
    required this.text,
    this.icon,
    this.color,
    this.isPrimary = false,
    this.value,
  });
}

/// 显示多选择对话框
///
/// [context] 上下文
/// [title] 对话框标题
/// [content] 对话框内容
/// [options] 选择选项列表，按钮将按此顺序从上到下排列
/// [warningText] 警告文本，将以红色显示在内容下方
///
/// 返回用户选择的选项值，如果取消则返回null
Future<T?> showFxMultiChoiceDialog<T>(
  BuildContext context, {
  required String title,
  required String content,
  required List<FxMultiChoiceOption> options,
  IconData? titleIcon,
  String? warningText,
}) {
  return showFxDialog(
    context,
    FxMultiChoiceDialog<T>(
      title: title,
      content: content,
      options: options,
      titleIcon: titleIcon,
      warningText: warningText,
    ),
  );
}

class FxMultiChoiceDialog<T> extends StatelessWidget {
  final String title;
  final String content;
  final List<FxMultiChoiceOption> options;
  final IconData? titleIcon;
  final String? warningText;

  const FxMultiChoiceDialog({
    super.key,
    required this.title,
    required this.content,
    required this.options,
    this.titleIcon,
    this.warningText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color popupBackground =
        theme.dialogTheme.backgroundColor ??
        theme.colorScheme.surfaceContainerHigh;

    return Container(
      constraints: BoxConstraints(
        minWidth: 300,
        maxWidth: 360,
        minHeight: 160,
        maxHeight: screenHeight * 0.8, // 最大高度为屏幕高度的80%
      ),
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
          _buildTitle(context),
          const SizedBox(height: _smallSpacing),
          // 内容
          _buildContent(context),
          // 警告文本
          if (warningText != null) ...[
            const SizedBox(height: _smallSpacing),
            _buildWarningText(context),
          ],
          const SizedBox(height: _elementSpacing),
          // 按钮 - 当选项太多时可滚动
          Flexible(child: _buildOptions(context)),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final theme = Theme.of(context);

    if (titleIcon != null) {
      return Row(
        children: [
          Icon(titleIcon, color: theme.colorScheme.primary, size: 24),
          const SizedBox(width: _smallSpacing),
          Expanded(
            child: Text(
              title,
              style: _titleTextStyle(
                theme,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }

    return Text(
      title,
      textAlign: TextAlign.center,
      style: _titleTextStyle(theme, fontSize: 18, fontWeight: FontWeight.w700),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      content,
      textAlign: TextAlign.center,
      style: _bodyTextStyle(theme, fontSize: 14),
    );
  }

  Widget _buildWarningText(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      warningText!,
      textAlign: TextAlign.center,
      style: _bodyTextStyle(
        theme,
        fontSize: 12,
      ).copyWith(color: Colors.red, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildOptions(BuildContext context) {
    const buttonHeight = _buttonHeight + _smallSpacing;
    const maxVisibleButtons = 4; // 最多显示4个按钮，超出则滚动

    final widgets = options.asMap().entries.map((entry) {
      final index = entry.key;
      final option = entry.value;

      Widget button = _buildOptionButton(context, option);

      // 除了最后一个选项，都添加间距
      if (index < options.length - 1) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            button,
            const SizedBox(height: _smallSpacing),
          ],
        );
      }

      return button;
    }).toList();

    // 如果选项较少，使用 Column
    if (options.length <= maxVisibleButtons) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: widgets,
      );
    }

    // 如果选项较多，使用可滚动的 ListView
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: buttonHeight * maxVisibleButtons,
      ),
      child: ListView(shrinkWrap: true, children: widgets),
    );
  }

  Widget _buildOptionButton(BuildContext context, FxMultiChoiceOption option) {
    final theme = Theme.of(context);

    if (option.icon != null) {
      return ElevatedButton.icon(
        style: _getButtonStyle(theme, option),
        icon: Icon(option.icon, size: 18),
        onPressed: () {
          HapticService.instance.lightFeedback();
          Navigator.pop(context, option.value);
        },
        label: Text(option.text),
      );
    }

    return ElevatedButton(
      style: _getButtonStyle(theme, option),
      onPressed: () {
        HapticService.instance.lightFeedback();
        Navigator.pop(context, option.value);
      },
      child: Text(option.text, textAlign: TextAlign.center),
    );
  }

  ButtonStyle _getButtonStyle(ThemeData theme, FxMultiChoiceOption option) {
    if (option.color != null) {
      return ElevatedButton.styleFrom(
        backgroundColor: option.color,
        foregroundColor: _getContrastColor(option.color!),
        minimumSize: const Size(double.infinity, _buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
      );
    }

    if (option.isPrimary) {
      return _primaryButtonStyle(theme);
    }

    return _secondaryButtonStyle(theme);
  }

  Color _getContrastColor(Color backgroundColor) {
    // 简单的对比度计算，实际项目中可能需要更复杂的算法
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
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

TextStyle _bodyTextStyle(
  ThemeData theme, {
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
}) {
  return (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
    fontSize: fontSize ?? 14,
    fontWeight: fontWeight ?? FontWeight.w400,
    color: color ?? theme.colorScheme.onSurfaceVariant,
    height: 1.5,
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
