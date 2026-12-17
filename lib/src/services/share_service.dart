import 'dart:ui' show Rect;

import '../core/fx_result.dart';
import '../di/fx_service_locator.dart';
import 'package:share_plus/share_plus.dart';

import 'log_service.dart';

class ShareService {

  static final ShareService _default = ShareService._internal();
  ShareService._internal();
  static ShareService get instance =>
      FxServiceLocator.instance.find<ShareService>() ?? _default;

  Future<FxResult<void>> shareText(String text, {String? subject}) async {
    try {
      final result = await Share.share(text, subject: subject);
      if (result.status == ShareResultStatus.success) {
        return const FxResult.success(null);
      }
      return FxResult.failure(result.status, 'Share dismissed or unavailable');
    } catch (e, st) {
      LogService.instance.error('ShareService', 'shareText failed', error: e, stackTrace: st);
      return FxResult.failure(e, 'shareText failed');
    }
  }

  Future<FxResult<void>> shareFileWithText(
    String text,
    String filePath, {
    String? subject,
    Rect? sharePositionOrigin,
  }) async {
    try {
      final result = await Share.shareXFiles(
        [XFile(filePath)],
        text: text,
        subject: subject,
        sharePositionOrigin: sharePositionOrigin,
      );
      if (result.status == ShareResultStatus.success) {
        return const FxResult.success(null);
      }
      return FxResult.failure(result.status, 'Share dismissed or unavailable');
    } catch (e, st) {
      LogService.instance.error('ShareService', 'shareFileWithText failed', error: e, stackTrace: st);
      return FxResult.failure(e, 'shareFileWithText failed');
    }
  }

  Future<FxResult<void>> shareFile(
    String filePath, {
    Rect? sharePositionOrigin,
  }) async {
    try {
      final result = await Share.shareXFiles(
        [XFile(filePath)],
        sharePositionOrigin: sharePositionOrigin,
      );
      if (result.status == ShareResultStatus.success) {
        return const FxResult.success(null);
      }
      return FxResult.failure(result.status, 'Share dismissed or unavailable');
    } catch (e, st) {
      LogService.instance.error('ShareService', 'shareFile failed', error: e, stackTrace: st);
      return FxResult.failure(e, 'shareFile failed');
    }
  }

  Future<FxResult<void>> shareUri(Uri uri) async {
    try {
      final result = await Share.shareUri(uri);
      if (result.status == ShareResultStatus.success) {
        return const FxResult.success(null);
      }
      return FxResult.failure(result.status, 'Share dismissed or unavailable');
    } catch (e, st) {
      LogService.instance.error('ShareService', 'shareUri failed', error: e, stackTrace: st);
      return FxResult.failure(e, 'shareUri failed');
    }
  }

}
