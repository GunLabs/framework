import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:framework/framework_core.dart';

// ---------------------------------------------------------------------------
// In-memory fake for FlutterSecureStorage used in unit tests.
// FlutterSecureStorage.setMockInitialValues sets up the fake implementation
// provided by the flutter_secure_storage package itself.
// ---------------------------------------------------------------------------

void main() {
  setUp(() {
    // Reset to a clean slate before every test.
    FlutterSecureStorage.setMockInitialValues({});
  });

  final service = SecureStorageService.instance;

  // ── setString / getString ─────────────────────────────────────────────────

  group('setString / getString', () {
    test('stores and retrieves a plain string', () async {
      await service.setString('token', 'abc123');
      expect(await service.getString('token'), 'abc123');
    });

    test('returns null for a key that was never written', () async {
      expect(await service.getString('does_not_exist'), isNull);
    });

    test('overwrites a previously stored value', () async {
      await service.setString('key', 'first');
      await service.setString('key', 'second');
      expect(await service.getString('key'), 'second');
    });
  });

  // ── remove ────────────────────────────────────────────────────────────────

  group('remove', () {
    test('deleted key returns null on next read', () async {
      await service.setString('tmp', 'value');
      await service.remove('tmp');
      expect(await service.getString('tmp'), isNull);
    });

    test('removing a non-existent key does not throw', () async {
      await expectLater(service.remove('ghost'), completes);
    });
  });

  // ── exists ────────────────────────────────────────────────────────────────

  group('exists', () {
    test('returns true after setString', () async {
      await service.setString('present', 'yes');
      expect(await service.exists('present'), isTrue);
    });

    test('returns false for unknown key', () async {
      expect(await service.exists('absent'), isFalse);
    });

    test('returns false after remove', () async {
      await service.setString('x', '1');
      await service.remove('x');
      expect(await service.exists('x'), isFalse);
    });
  });

  // ── clearAll ──────────────────────────────────────────────────────────────

  group('clearAll', () {
    test('wipes all stored entries', () async {
      await service.setString('a', '1');
      await service.setString('b', '2');
      await service.clearAll();
      expect(await service.getString('a'), isNull);
      expect(await service.getString('b'), isNull);
    });
  });

  // ── setJson / getJson ─────────────────────────────────────────────────────

  group('setJson / getJson', () {
    test('round-trips a Map', () async {
      await service.setJson('prefs', {'theme': 'dark', 'size': 14});
      final result = await service.getJson('prefs') as Map<String, dynamic>;
      expect(result['theme'], 'dark');
      expect(result['size'], 14);
    });

    test('getJson returns null for a List (safeJsonDecode only handles Map)', () async {
      // JsonUtil.safeJsonDecode returns null for non-Map JSON, so storing a
      // List via setJson round-trips as null — this is a known limitation.
      await service.setJson('ids', [1, 2, 3]);
      expect(await service.getJson('ids'), isNull);
    });

    test('getJson returns null for missing key', () async {
      expect(await service.getJson('missing'), isNull);
    });

    test('getJson returns null for empty string stored under key', () async {
      // Simulate a key that holds an empty string (e.g. written by another path).
      await service.setString('empty', '');
      expect(await service.getJson('empty'), isNull);
    });
  });
}
