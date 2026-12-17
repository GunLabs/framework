import 'package:flutter/material.dart';

import '../../services/app_version_service.dart';

/// Displays the current application version in a compact label.
class AppVersionLabel extends StatefulWidget {
  const AppVersionLabel({
    super.key,
    this.version,
    this.buildNumber,
    this.padding = const EdgeInsets.all(8),
    this.textStyle,
    this.prefix = 'v',
    this.autoFetch = true,
    this.placeholder = '--',
  });

  /// Semantic version string, e.g. `1.2.3`. When null, the widget will attempt
  /// to resolve it via [PackageInfo] if [autoFetch] is true.
  final String? version;

  /// Build number string, typically provided by the platform. When null, the
  /// widget will attempt to resolve it via [PackageInfo] if [autoFetch] is true.
  final String? buildNumber;

  /// Optional padding around the rendered text.
  final EdgeInsetsGeometry padding;

  /// Optional custom text style override.
  final TextStyle? textStyle;

  /// Prefix displayed before the version string, defaults to `v`.
  final String prefix;

  /// Whether to automatically fetch version/build numbers from the platform
  /// when explicit values are not provided.
  final bool autoFetch;

  /// Placeholder text displayed when the version has not yet been resolved.
  final String placeholder;

  @override
  State<AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<AppVersionLabel> {
  String? _resolvedVersion;
  String? _resolvedBuildNumber;

  @override
  void initState() {
    super.initState();
    _resolvedVersion = widget.version;
    _resolvedBuildNumber = widget.buildNumber;
    _maybeFetchVersionInfo();
  }

  @override
  void didUpdateWidget(covariant AppVersionLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.version != oldWidget.version) {
      _resolvedVersion = widget.version;
    }
    if (widget.buildNumber != oldWidget.buildNumber) {
      _resolvedBuildNumber = widget.buildNumber;
    }
    _maybeFetchVersionInfo();
  }

  void _maybeFetchVersionInfo() {
    final bool missingVersion =
        (_resolvedVersion == null || _resolvedVersion!.isEmpty) &&
        widget.autoFetch;
    final bool missingBuild =
        (_resolvedBuildNumber == null || _resolvedBuildNumber!.isEmpty) &&
        widget.autoFetch;
    if (!missingVersion && !missingBuild) {
      return;
    }

    AppVersionService.instance.getVersionInfo().then((AppVersionInfo info) {
      if (!mounted) {
        return;
      }
      setState(() {
        _resolvedVersion =
            _resolvedVersion == null || _resolvedVersion!.isEmpty
                ? info.marketingVersion
                : _resolvedVersion;
        _resolvedBuildNumber =
            _resolvedBuildNumber == null || _resolvedBuildNumber!.isEmpty
                ? info.resolvedBuildNumber
                : _resolvedBuildNumber;
      });
    }).catchError((_) {
      // Ignore errors; the placeholder text will be shown instead.
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle effectiveStyle = widget.textStyle ??
        theme.textTheme.bodySmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurfaceVariant,
        ) ??
        const TextStyle(fontSize: 12, fontWeight: FontWeight.bold);

    final String versionText =
        (_resolvedVersion == null || _resolvedVersion!.isEmpty)
            ? widget.placeholder
            : _resolvedVersion!;
    final String? buildText =
        (_resolvedBuildNumber == null || _resolvedBuildNumber!.isEmpty)
            ? null
            : _resolvedBuildNumber;

    final StringBuffer buffer = StringBuffer(widget.prefix)..write(versionText);
    if (buildText != null) {
      buffer.write('+');
      buffer.write(buildText);
    }

    return Padding(
      padding: widget.padding,
      child: Text(
        buffer.toString(),
        style: effectiveStyle,
      ),
    );
  }
}
