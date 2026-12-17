import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// 显示 ICP 备案号信息的轻量徽章。
class IcpBadge extends StatelessWidget {
  const IcpBadge({
    super.key,
    required this.identifier,
    this.onTap,
    this.openIcon = true,
    this.minHitHeight,
  });

  /// 备案号文本，例如“桂ICP备2025072478号-5A”。
  final String identifier;

  /// 点击回调，默认会打开工信部备案查询网站。
  final FutureOr<void> Function()? onTap;

  /// 是否显示“新窗口”图标。
  final bool openIcon;

  /// 可点区域的最小高度。为空时跟徽章内容一样高。
  final double? minHitHeight;

  static const String _defaultUrl =
      'https://beian.miit.gov.cn/#/Integrated/index';

  Future<void> _handleTap() async {
    final FutureOr<void> Function()? callback = onTap;
    if (callback != null) {
      await callback();
      return;
    }

    final Uri uri = Uri.parse(_defaultUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Widget content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_user_outlined, size: 14, color: colors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              identifier,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (openIcon) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.open_in_new,
              size: 12,
              color: colors.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ],
        ],
      ),
    );

    final Widget hitChild = minHitHeight == null
        ? content
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHitHeight!),
            child: Center(child: content),
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          unawaited(_handleTap());
        },
        child: hitChild,
      ),
    );
  }
}
