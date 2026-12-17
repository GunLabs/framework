import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('gfocus-only widget 下沉边界', () {
    test('framework 不再保留 simple grid/entity modify sheet', () {
      const removedFiles = [
        'lib/src/widgets/sheet/simple_grid_picker_sheet.dart',
        'lib/src/widgets/sheet/entity_modify_sheet.dart',
        'lib/src/widgets/dialog/fx_search_dialog.dart',
        'lib/src/pages/multi_selector_page/multi_selector_page.dart',
        'lib/src/pages/single_selector_page.dart',
        'lib/src/widgets/custom_leading_widget.dart',
        'lib/src/widgets/fx_player_bottom_sheet.dart',
      ];

      final existingFiles = removedFiles
          .where((path) => File(path).existsSync())
          .toList();

      expect(existingFiles, isEmpty);
    });

    test('framework_core 不再导出 gfocus-only sheet', () {
      final source = File('lib/framework_core.dart').readAsStringSync();

      expect(
        source,
        isNot(contains('src/widgets/sheet/simple_grid_picker_sheet.dart')),
      );
      expect(
        source,
        isNot(contains('src/widgets/sheet/entity_modify_sheet.dart')),
      );
      expect(
        source,
        isNot(contains('src/widgets/dialog/fx_search_dialog.dart')),
      );
      expect(
        source,
        isNot(
          contains('src/pages/multi_selector_page/multi_selector_page.dart'),
        ),
      );
      expect(source, isNot(contains('src/pages/single_selector_page.dart')));
      expect(
        source,
        isNot(contains('src/widgets/sheet/custom_date_picker.dart')),
      );
      expect(source, isNot(contains('src/widgets/custom_leading_widget.dart')));
      expect(
        source,
        isNot(contains('src/widgets/fx_player_bottom_sheet.dart')),
      );
    });
  });
}
