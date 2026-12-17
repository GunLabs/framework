import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('framework 视觉边界', () {
    test('源码不再依赖 design_shim 私有视觉常量', () {
      final offenders = _dartFiles('lib')
          .where((file) => file.readAsStringSync().contains('design_shim'))
          .map((file) => file.path)
          .toList();

      expect(offenders, isEmpty);
    });

    test('源码不再消费 legacy 视觉 token 或 CustomExtensionStyle', () {
      final legacyPattern = RegExp(
        r'\b(DesignTokens|SemanticColors|FxSpacing|CustomExtensionStyle)\b|\.customStyle\b',
      );
      final allowed = {
        'lib/src/constants/design_tokens.dart',
        'lib/src/constants/fx_spacing.dart',
        'lib/src/constants/semantic_colors.dart',
        'lib/src/theme/custom_extension_style.dart',
      };

      final offenders = _dartFiles('lib')
          .where((file) => !allowed.contains(_normalize(file.path)))
          .where((file) => legacyPattern.hasMatch(file.readAsStringSync()))
          .map((file) => file.path)
          .toList();

      expect(offenders, isEmpty);
    });

    test('framework_core 不再导出 legacy 视觉 token', () {
      final source = File('lib/framework_core.dart').readAsStringSync();

      expect(source, isNot(contains('src/theme/custom_extension_style.dart')));
      expect(source, isNot(contains('src/constants/semantic_colors.dart')));
      expect(source, isNot(contains('src/constants/fx_spacing.dart')));
      expect(source, isNot(contains('src/constants/design_tokens.dart')));
    });
  });
}

Iterable<File> _dartFiles(String root) {
  return Directory(root)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
}

String _normalize(String path) => path.replaceAll('\\', '/');
