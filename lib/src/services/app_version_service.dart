import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

typedef AppVersionInfoLoader = Future<AppVersionInfo> Function();

@immutable
class AppVersionInfo {
  final String? version;
  final String? buildNumber;

  const AppVersionInfo({
    this.version,
    this.buildNumber,
  });

  String? get marketingVersion {
    final resolvedVersion = version?.trim();
    if (resolvedVersion == null || resolvedVersion.isEmpty) {
      return null;
    }
    return resolvedVersion;
  }

  String? get resolvedBuildNumber {
    final resolved = buildNumber?.trim();
    if (resolved == null || resolved.isEmpty) {
      return null;
    }
    return resolved;
  }

  String formatLabel({
    String prefix = 'v',
    String placeholder = '--',
  }) {
    final resolvedVersion = marketingVersion ?? placeholder;
    final buffer = StringBuffer(prefix)..write(resolvedVersion);
    final resolvedBuild = resolvedBuildNumber;
    if (resolvedBuild != null) {
      buffer
        ..write('+')
        ..write(resolvedBuild);
    }
    return buffer.toString();
  }
}

class AppVersionService {
  AppVersionService({
    AppVersionInfoLoader? loader,
  }) : _loader = loader ?? _loadFromPlatform;

  static final AppVersionService instance = AppVersionService();

  final AppVersionInfoLoader _loader;
  Future<AppVersionInfo>? _versionInfoFuture;

  Future<AppVersionInfo> getVersionInfo() {
    return _versionInfoFuture ??= _loadVersionInfo();
  }

  Future<String?> getMarketingVersion() async {
    return (await getVersionInfo()).marketingVersion;
  }

  Future<String> getVersionLabel({
    String prefix = 'v',
    String placeholder = '--',
  }) async {
    final info = await getVersionInfo();
    return info.formatLabel(prefix: prefix, placeholder: placeholder);
  }

  Future<AppVersionInfo> _loadVersionInfo() async {
    try {
      return await _loader();
    } catch (_) {
      _versionInfoFuture = null;
      return const AppVersionInfo();
    }
  }

  static Future<AppVersionInfo> _loadFromPlatform() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return AppVersionInfo(
      version: packageInfo.version,
      buildNumber: packageInfo.buildNumber,
    );
  }
}