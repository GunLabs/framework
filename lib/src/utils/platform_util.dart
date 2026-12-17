import 'package:flutter/foundation.dart';

/// Cross-platform detection utilities.
///
/// Provides consistent platform checks for responsive layouts and
/// platform-specific behavior.
abstract final class PlatformUtil {
  /// Whether running on macOS.
  static bool get isMacOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  /// Whether running on iOS.
  static bool get isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Whether running on Android.
  static bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Whether running on Windows.
  static bool get isWindows => !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  /// Whether running on Linux.
  static bool get isLinux => !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  /// Whether running in a web browser.
  static bool get isWeb => kIsWeb;

  /// Whether running on a desktop platform (macOS / Windows / Linux).
  static bool get isDesktop => isMacOS || isWindows || isLinux;

  /// Whether running on a mobile platform (iOS / Android).
  static bool get isMobile => isIOS || isAndroid;

  /// Whether running on an Apple platform (iOS / macOS).
  static bool get isApple => isIOS || isMacOS;

  /// Returns `true` when a wide/sidebar layout should be used.
  ///
  /// - Desktop: always wide.
  /// - Tablet/iPad: wide when [screenWidth] ≥ 600.
  /// - Phone: never wide.
  static bool shouldUseWideLayout(double screenWidth) {
    if (isDesktop) return true;
    return screenWidth >= 600;
  }
}
