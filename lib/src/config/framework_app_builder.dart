import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import 'framework_config.dart';
import '../i18n/combined_translations.dart';
import '../i18n/framework_messages.dart';
import '../pages/framework_splash/view.dart';
import '../services/route_service.dart';
import '../services/theme_service.dart';

const Duration _defaultTransitionDuration = Duration(milliseconds: 400);

Widget buildFrameworkApp(FrameworkConfig config) {
  // 注入 GetX 主题切换回调，使 ThemeService 不直接依赖 GetX
  ThemeService.instance.onThemeModeChanged = Get.changeThemeMode;
  // 注入主题适配器，使 ThemeService 返回 app 实际配置的主题
  ThemeService.instance.configure(config.themeAdapter);

  Widget? home = config.splashPage;
  if (home == null && config.onInit != null) {
    home = FrameworkSplashPage(
      onLoad: config.onInit!,
      onCompleted: () {
        RouteService.instance.pushToView(
          config.routeAdapter.initialRoute,
          offAll: true,
        );
      },
    );
  }

  final Translations translations = _buildTranslations(config.translations);

  return GetMaterialApp(
    debugShowCheckedModeBanner: false,
    enableLog: config.enableLog,
    getPages: config.routeAdapter.getPages(),
    initialRoute: home == null ? config.routeAdapter.initialRoute : null,
    defaultTransition: config.defaultTransition ?? Transition.cupertino,
    transitionDuration: config.transitionDuration ?? _defaultTransitionDuration,
    theme: config.themeAdapter.lightTheme,
    darkTheme: config.themeAdapter.darkTheme,
    themeMode: config.themeAdapter.initialThemeMode,
    translations: translations,
    locale: config.locale,
    fallbackLocale: config.fallbackLocale,
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      ...?config.localizationsDelegates,
    ],
    supportedLocales:
        config.supportedLocales ??
        const [
          Locale("en", "US"),
          Locale("zh", "CN"),
          Locale("ja", "JP"),
          Locale("ko", "KR"),
          Locale("vi", "VN"),
        ],
    builder: (context, child) {
      child = FToastBuilder()(context, child);
      if (config.builder != null) {
        child = config.builder!(context, child);
      }
      return child;
    },
    home: home,
    navigatorObservers: config.navigatorObservers,
  );
}

Translations _buildTranslations(Translations? appTranslations) {
  if (appTranslations == null) {
    return FrameworkMessages();
  }

  if (appTranslations is CombinedTranslations) {
    return appTranslations;
  }

  return CombinedTranslations([FrameworkMessages(), appTranslations]);
}
