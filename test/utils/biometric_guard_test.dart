import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  group('BiometricGuard.ensureAuthenticated', () {
    // The current implementation is a placeholder that always returns true.
    // These tests lock in that contract so regressions surface when a real
    // biometric plugin is wired in.

    test('returns true (placeholder always succeeds)', () async {
      const guard = BiometricGuard();
      expect(await guard.ensureAuthenticated(), isTrue);
    });

    test('can be called multiple times without error', () async {
      const guard = BiometricGuard();
      final r1 = await guard.ensureAuthenticated();
      final r2 = await guard.ensureAuthenticated();
      expect(r1, isTrue);
      expect(r2, isTrue);
    });

    test('const constructor produces equal instances', () {
      const a = BiometricGuard();
      const b = BiometricGuard();
      // Const instances are identical.
      expect(identical(a, b), isTrue);
    });
  });
}
