import 'package:get/get.dart';

import 'fx_router_adapter.dart';

/// Default [FxRouterAdapter] implementation backed by GetX navigation.
class GetXRouterAdapter extends FxRouterAdapter {
  @override
  Future<T?> to<T>(dynamic page, {bool preventDuplicates = true}) =>
      Get.to<T>(page, preventDuplicates: preventDuplicates) ??
      Future.value(null);

  @override
  Future<T?> toNamed<T>(
    String routeName, {
    dynamic arguments,
    bool preventDuplicates = true,
  }) =>
      Get.toNamed<T>(
        routeName,
        arguments: arguments,
        preventDuplicates: preventDuplicates,
      ) ??
      Future.value(null);

  @override
  Future<T?> offNamed<T>(String routeName, {dynamic arguments, bool preventDuplicates = true}) =>
      Get.offNamed<T>(routeName, arguments: arguments, preventDuplicates: preventDuplicates) ?? Future.value(null);

  @override
  Future<T?> offAllNamed<T>(String routeName, {dynamic arguments}) =>
      Get.offAllNamed<T>(routeName, arguments: arguments) ?? Future.value(null);

  @override
  void back<T>({T? result}) => Get.back<T>(result: result);
}
