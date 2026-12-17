import 'package:flutter/material.dart';

import '../di/fx_service_locator.dart';
import '../router/fx_router_adapter.dart';

class RouteService {

  static final RouteService _default = RouteService._internal();
  RouteService._internal();
  static RouteService get instance =>
      FxServiceLocator.instance.find<RouteService>() ?? _default;

  void to(dynamic page, {bool preventDuplicates = true, ValueChanged<dynamic>? onBack}) {
    FxRouterAdapter.instance.to<dynamic>(page, preventDuplicates: preventDuplicates)
        .then((value) => onBack?.call(value));
  }

  void pushToView(
    String pagName, {
    dynamic arguments,
    bool offAll = false,
    bool offLast = false,
    /// 是否防止重复跳转同一页面
    bool preventDuplicates = true,
    ValueChanged<dynamic>? onBack,
  }) {
    final Future<dynamic> future;
    if (offAll) {
      future = FxRouterAdapter.instance.offAllNamed(pagName, arguments: arguments);
    } else if (offLast) {
      future = FxRouterAdapter.instance.offNamed(pagName, arguments: arguments, preventDuplicates: preventDuplicates);
    } else {
      future = FxRouterAdapter.instance.toNamed(
        pagName,
        arguments: arguments,
        preventDuplicates: preventDuplicates,
      );
    }
    future.then((value) => onBack?.call(value));
  }

  void popView({dynamic result}) {
    FxRouterAdapter.instance.back(result: result);
  }

}
