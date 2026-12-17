import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  group('generateSecureNonce', () {
    test('default length is 32', () {
      final nonce = generateSecureNonce();
      expect(nonce.length, 32);
    });

    test('custom length 1', () {
      final nonce = generateSecureNonce(length: 1);
      expect(nonce.length, 1);
    });

    test('custom length 10', () {
      final nonce = generateSecureNonce(length: 10);
      expect(nonce.length, 10);
    });

    test('custom length 64', () {
      final nonce = generateSecureNonce(length: 64);
      expect(nonce.length, 64);
    });

    test('custom length 128', () {
      final nonce = generateSecureNonce(length: 128);
      expect(nonce.length, 128);
    });

    test('output only contains URL-safe characters', () {
      final nonce = generateSecureNonce(length: 256);
      expect(nonce, matches(RegExp(r'^[A-Za-z0-9\-_]+$')));
    });

    test('two calls produce different values', () {
      final nonce1 = generateSecureNonce();
      final nonce2 = generateSecureNonce();
      expect(nonce1, isNot(equals(nonce2)));
    });

    test('very short length (1) works', () {
      final nonce = generateSecureNonce(length: 1);
      expect(nonce, isNotEmpty);
      expect(nonce.length, 1);
      expect(nonce, matches(RegExp(r'^[A-Za-z0-9\-_]$')));
    });
  });
}
