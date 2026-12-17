import 'package:flutter/services.dart';

import '../services/log_service.dart';

/// Biometric authentication wrapper.
///
/// Provides a single entry-point for triggering biometric verification.
/// The current implementation is a placeholder; integrate `local_auth` or
/// a similar plugin to add real logic.
class BiometricGuard {
  const BiometricGuard();

  /// Returns `true` if authentication succeeded (or is not required).
  Future<bool> ensureAuthenticated() async {
    try {
      LogService.instance.debug('BiometricGuard', 'Simulating biometric check');
      return true;
    } on PlatformException catch (error, stackTrace) {
      LogService.instance.error(
        'BiometricGuard',
        'Biometric check failed',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
