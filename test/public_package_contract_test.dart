import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('public package metadata is ready for release', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final readme = File('README.md').readAsStringSync();
    final license = File('LICENSE').readAsStringSync();
    expect(pubspec, contains('name: framework'));
    expect(pubspec, contains("publish_to: 'none'"));
    expect(pubspec, contains('version: 0.1.0'));
    expect(license, contains('MIT License'));
    expect(license, contains('Copyright (c) 2026 GunLabs'));
    expect(readme, contains('framework_core.dart'));
    expect(readme, contains('framework_vendor.dart'));
    expect(readme, isNot(contains('docs/_workspace')));
    expect(readme, isNot(contains('CLAUDE.md')));
    expect(readme, isNot(contains('../../docs/')));
  });
}
