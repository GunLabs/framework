import 'package:flutter/material.dart';
import 'package:get/get.dart';

typedef FrameworkInitCallback = Future<void> Function();

abstract class ThemeAdapter {
  ThemeMode get initialThemeMode;
  ThemeData get lightTheme;
  ThemeData get darkTheme;
  void setThemeMode(ThemeMode mode);
}

abstract class RouteAdapter {
  List<GetPage<dynamic>> getPages();
  String get initialRoute;
}

abstract class LogAdapter {
  void info(String message);
  void warn(String message);
  void error(String message, {Object? error, StackTrace? stackTrace});
}

class FrameworkConfig {
  FrameworkConfig({
    required this.routeAdapter,
    required this.themeAdapter,
    this.logAdapter,
    this.onInit,
    this.translations,
    this.locale,
    this.fallbackLocale,
    this.localizationsDelegates,
    this.supportedLocales,
    this.splashPage,
    this.builder,
    this.defaultTransition,
    this.transitionDuration,
    this.enableLog = true,
    this.navigatorObservers = const <NavigatorObserver>[],
  });

  final RouteAdapter routeAdapter;
  final ThemeAdapter themeAdapter;
  final LogAdapter? logAdapter;
  final FrameworkInitCallback? onInit;

  final Translations? translations;
  final Locale? locale;
  final Locale? fallbackLocale;
  final List<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final List<Locale>? supportedLocales;
  final Widget? splashPage;
  final TransitionBuilder? builder;
  final Transition? defaultTransition;
  final Duration? transitionDuration;
  final bool enableLog;
  final List<NavigatorObserver> navigatorObservers;
}
