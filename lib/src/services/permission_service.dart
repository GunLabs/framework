

import '../di/fx_service_locator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'log_service.dart';

class PermissionService {

  static final PermissionService _default = PermissionService._internal();
  PermissionService._internal();
  static PermissionService get instance =>
      FxServiceLocator.instance.find<PermissionService>() ?? _default;

  Future<PermissionStatus> requestPermission(Permission permission) async {
    try {
      return await permission.request();
    } catch (e, st) {
      LogService.instance.error('PermissionService', 'requestPermission failed', error: e, stackTrace: st);
      return PermissionStatus.denied;
    }
  }

  Future<bool> tryOpenAppSettings() async {
    try {
      return await openAppSettings();
    } catch (e, st) {
      LogService.instance.error('PermissionService', 'tryOpenAppSettings failed', error: e, stackTrace: st);
      return false;
    }
  }

}