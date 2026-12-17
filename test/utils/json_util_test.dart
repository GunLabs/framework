// ignore_for_file: deprecated_member_use
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';

class _TestUser {
  final String name;
  final int age;
  _TestUser(this.name, this.age);
  factory _TestUser.fromJson(Map<String, dynamic> json) =>
      _TestUser(json['name'], json['age']);
  Map<String, dynamic> toJson() => {'name': name, 'age': age};
}

void main() {
  group('JsonUtil', () {
    // ── encodeObj ──────────────────────────────────────────────────────

    group('encodeObj', () {
      test('encodes a Map to JSON string', () {
        final result = JsonUtil.encodeObj({'name': 'Alice', 'age': 30});
        expect(result, '{"name":"Alice","age":30}');
      });

      test('encodes a List to JSON string', () {
        final result = JsonUtil.encodeObj([1, 2, 3]);
        expect(result, '[1,2,3]');
      });

      test('returns null for null input', () {
        expect(JsonUtil.encodeObj(null), isNull);
      });
    });

    // ── getObj ─────────────────────────────────────────────────────────

    group('getObj', () {
      test('decodes valid JSON string to object', () {
        const source = '{"name":"Bob","age":25}';
        final user = JsonUtil.getObj<_TestUser>(
            source, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(user, isNotNull);
        expect(user!.name, 'Bob');
        expect(user.age, 25);
      });

      test('returns null for null input', () {
        final result = JsonUtil.getObj<_TestUser>(
            null, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });

      test('returns null for empty string', () {
        final result = JsonUtil.getObj<_TestUser>(
            '', (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });

      test('returns null for invalid JSON', () {
        final result = JsonUtil.getObj<_TestUser>(
            '{bad}', (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });
    });

    // ── getObject ──────────────────────────────────────────────────────

    group('getObject', () {
      test('decodes from JSON string', () {
        const source = '{"name":"Carol","age":40}';
        final user = JsonUtil.getObject<_TestUser>(
            source, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(user, isNotNull);
        expect(user!.name, 'Carol');
        expect(user.age, 40);
      });

      test('decodes from Map', () {
        final source = <String, dynamic>{'name': 'Dave', 'age': 35};
        final user = JsonUtil.getObject<_TestUser>(
            source, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(user, isNotNull);
        expect(user!.name, 'Dave');
      });

      test('returns null for null input', () {
        final result = JsonUtil.getObject<_TestUser>(
            null, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });

      test('returns null for empty string input', () {
        final result = JsonUtil.getObject<_TestUser>(
            '', (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });

      test('returns null for invalid JSON string', () {
        final result = JsonUtil.getObject<_TestUser>(
            'not json', (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });
    });

    // ── getObjList ─────────────────────────────────────────────────────

    group('getObjList', () {
      test('decodes JSON array string to list', () {
        const source =
            '[{"name":"Eve","age":20},{"name":"Frank","age":22}]';
        final users = JsonUtil.getObjList<_TestUser>(
            source, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(users, isNotNull);
        expect(users!.length, 2);
        expect(users[0].name, 'Eve');
        expect(users[1].name, 'Frank');
      });

      test('handles nested JSON strings in array', () {
        final innerJson = json.encode({'name': 'Grace', 'age': 28});
        final source = json.encode([innerJson]);
        final users = JsonUtil.getObjList<_TestUser>(
            source, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(users, isNotNull);
        expect(users!.length, 1);
        expect(users[0].name, 'Grace');
      });

      test('returns null for null input', () {
        final result = JsonUtil.getObjList<_TestUser>(
            null, (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });

      test('returns null for empty string', () {
        final result = JsonUtil.getObjList<_TestUser>(
            '', (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });

      test('returns null for invalid JSON', () {
        final result = JsonUtil.getObjList<_TestUser>(
            'not-array', (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(result, isNull);
      });

      test('decodes empty JSON array', () {
        final users = JsonUtil.getObjList<_TestUser>(
            '[]', (m) => _TestUser.fromJson(m as Map<String, dynamic>));
        expect(users, isNotNull);
        expect(users, isEmpty);
      });
    });

    // ── getObjectList ──────────────────────────────────────────────────

    group('getObjectList', () {
      test('decodes from JSON array string', () {
        const source = '[{"name":"Hank","age":50}]';
        final users = JsonUtil.getObjectList<_TestUser>(
            source, (m) => _TestUser.fromJson(m));
        expect(users, isNotNull);
        expect(users!.first.name, 'Hank');
      });

      test('decodes from List of Maps', () {
        final source = [
          <String, dynamic>{'name': 'Ivy', 'age': 31}
        ];
        final users = JsonUtil.getObjectList<_TestUser>(
            source, (m) => _TestUser.fromJson(m));
        expect(users, isNotNull);
        expect(users!.first.name, 'Ivy');
      });

      test('handles nested JSON strings in List', () {
        final innerJson = json.encode({'name': 'Jack', 'age': 27});
        final source = [innerJson];
        final users = JsonUtil.getObjectList<_TestUser>(
            source, (m) => _TestUser.fromJson(m));
        expect(users, isNotNull);
        expect(users!.first.name, 'Jack');
      });

      test('returns null for null input', () {
        final result = JsonUtil.getObjectList<_TestUser>(
            null, (m) => _TestUser.fromJson(m));
        expect(result, isNull);
      });

      test('returns null for empty string input', () {
        final result = JsonUtil.getObjectList<_TestUser>(
            '', (m) => _TestUser.fromJson(m));
        expect(result, isNull);
      });

      test('returns null for invalid JSON string', () {
        final result = JsonUtil.getObjectList<_TestUser>(
            '{bad}', (m) => _TestUser.fromJson(m));
        expect(result, isNull);
      });
    });

    // ── getList ────────────────────────────────────────────────────────

    group('getList', () {
      test('converts list of maps to typed list', () {
        final data = [
          {'name': 'Kate', 'age': 29},
          {'name': 'Leo', 'age': 33},
        ];
        final users =
            JsonUtil.getList<_TestUser>(data, (j) => _TestUser.fromJson(j));
        expect(users.length, 2);
        expect(users[0].name, 'Kate');
        expect(users[1].name, 'Leo');
      });

      test('returns empty list for null data', () {
        final users =
            JsonUtil.getList<_TestUser>(null, (j) => _TestUser.fromJson(j));
        expect(users, isEmpty);
      });

      test('returns empty list for empty input list', () {
        final users =
            JsonUtil.getList<_TestUser>([], (j) => _TestUser.fromJson(j));
        expect(users, isEmpty);
      });
    });

    // ── safeJsonDecode ─────────────────────────────────────────────────

    group('safeJsonDecode', () {
      test('decodes valid JSON object string', () {
        const input = '{"key":"value","num":42}';
        final result = JsonUtil.safeJsonDecode(input);
        expect(result, isNotNull);
        expect(result!['key'], 'value');
        expect(result['num'], 42);
      });

      test('returns null for null input', () {
        expect(JsonUtil.safeJsonDecode(null), isNull);
      });

      test('returns null for empty string', () {
        expect(JsonUtil.safeJsonDecode(''), isNull);
      });

      test('returns null for invalid JSON', () {
        expect(JsonUtil.safeJsonDecode('{invalid}'), isNull);
      });

      test('returns null for JSON array (not a Map)', () {
        expect(JsonUtil.safeJsonDecode('[1,2,3]'), isNull);
      });

      test('returns null for JSON primitive string', () {
        expect(JsonUtil.safeJsonDecode('"hello"'), isNull);
      });
    });

    // ── safeJsonEncode ─────────────────────────────────────────────────

    group('safeJsonEncode', () {
      test('encodes map to JSON string', () {
        final result = JsonUtil.safeJsonEncode({'a': 1, 'b': 'two'});
        expect(result, '{"a":1,"b":"two"}');
      });

      test('encodes list to JSON string', () {
        final result = JsonUtil.safeJsonEncode([1, 'x', true]);
        expect(result, '[1,"x",true]');
      });

      test('returns null for null input', () {
        expect(JsonUtil.safeJsonEncode(null), isNull);
      });
    });

    // ── fromJsonString ─────────────────────────────────────────────────

    group('fromJsonString', () {
      test('decodes valid JSON string to typed object', () {
        const input = '{"name":"Mia","age":26}';
        final user = JsonUtil.fromJsonString<_TestUser>(
            input, (j) => _TestUser.fromJson(j));
        expect(user, isNotNull);
        expect(user!.name, 'Mia');
        expect(user.age, 26);
      });

      test('returns null for null input', () {
        final result = JsonUtil.fromJsonString<_TestUser>(
            null, (j) => _TestUser.fromJson(j));
        expect(result, isNull);
      });

      test('returns null for empty string', () {
        final result = JsonUtil.fromJsonString<_TestUser>(
            '', (j) => _TestUser.fromJson(j));
        expect(result, isNull);
      });

      test('returns null for invalid JSON', () {
        final result = JsonUtil.fromJsonString<_TestUser>(
            'broken', (j) => _TestUser.fromJson(j));
        expect(result, isNull);
      });

      test('returns null when decoded value is not a Map', () {
        final result = JsonUtil.fromJsonString<_TestUser>(
            '[1,2]', (j) => _TestUser.fromJson(j));
        expect(result, isNull);
      });
    });

    // ── toJsonString ───────────────────────────────────────────────────

    group('toJsonString', () {
      test('encodes Map to JSON string', () {
        final result =
            JsonUtil.toJsonString<Map<String, dynamic>>({'x': 1});
        expect(result, '{"x":1}');
      });

      test('encodes object with toJson to JSON string', () {
        final user = _TestUser('Nate', 45);
        final result = JsonUtil.toJsonString(user);
        expect(result, isNotNull);
        final decoded = json.decode(result!);
        expect(decoded['name'], 'Nate');
        expect(decoded['age'], 45);
      });

      test('returns null for null input', () {
        expect(JsonUtil.toJsonString(null), isNull);
      });
    });

    // ── toJsonMap ──────────────────────────────────────────────────────

    group('toJsonMap', () {
      test('returns same Map for Map input', () {
        final map = <String, dynamic>{'name': 'Olivia', 'age': 38};
        final result = JsonUtil.toJsonMap(map);
        expect(result, same(map));
      });

      test('converts object with toJson to Map', () {
        final user = _TestUser('Pat', 55);
        final result = JsonUtil.toJsonMap(user);
        expect(result, isNotNull);
        expect(result!['name'], 'Pat');
        expect(result['age'], 55);
      });

      test('returns null for null input', () {
        expect(JsonUtil.toJsonMap(null), isNull);
      });
    });
  });
}
