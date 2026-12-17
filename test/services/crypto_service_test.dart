import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

void main() {
  late CryptoService cryptoService;

  setUp(() {
    cryptoService = CryptoService.instance;
  });

  group('md5EncodeToString', () {
    test('produces known hash for "hello"', () {
      expect(
        cryptoService.md5EncodeToString('hello'),
        equals('5d41402abc4b2a76b9719d911017c592'),
      );
    });

    test('produces known hash for empty string', () {
      expect(
        cryptoService.md5EncodeToString(''),
        equals('d41d8cd98f00b204e9800998ecf8427e'),
      );
    });

    test('handles unicode input', () {
      final hash = cryptoService.md5EncodeToString('你好世界');
      expect(hash, isA<String>());
      expect(hash.length, equals(32));
    });

    test('returns consistent results for same input', () {
      final first = cryptoService.md5EncodeToString('consistency');
      final second = cryptoService.md5EncodeToString('consistency');
      expect(first, equals(second));
    });

    test('returns different results for different inputs', () {
      final hashA = cryptoService.md5EncodeToString('alpha');
      final hashB = cryptoService.md5EncodeToString('beta');
      expect(hashA, isNot(equals(hashB)));
    });
  });

  group('sha256Encode', () {
    test('produces known hash for "hello"', () {
      expect(
        cryptoService.sha256Encode('hello'),
        equals(
          '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
        ),
      );
    });

    test('produces known hash for empty string', () {
      expect(
        cryptoService.sha256Encode(''),
        equals(
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        ),
      );
    });

    test('handles unicode input', () {
      final hash = cryptoService.sha256Encode('你好世界');
      expect(hash, isA<String>());
      expect(hash.length, equals(64));
    });

    test('returns consistent results for same input', () {
      final first = cryptoService.sha256Encode('consistency');
      final second = cryptoService.sha256Encode('consistency');
      expect(first, equals(second));
    });

    test('returns different results for different inputs', () {
      final hashA = cryptoService.sha256Encode('alpha');
      final hashB = cryptoService.sha256Encode('beta');
      expect(hashA, isNot(equals(hashB)));
    });
  });
}
