import 'package:get/get.dart';

import 'fx_service_locator.dart';

/// Default [FxServiceLocator] implementation backed by GetX.
class GetXServiceLocator extends FxServiceLocator {
  @override
  T? find<T>() => Get.isRegistered<T>() ? Get.find<T>() : null;

  @override
  bool isRegistered<T>() => Get.isRegistered<T>();
}
