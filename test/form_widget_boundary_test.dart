import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('framework 不再保留或导出 legacy form widgets', () {
    const removedPaths = [
      'lib/src/widgets/form/custom_long_divider.dart',
      'lib/src/widgets/form/custom_short_divider.dart',
      'lib/src/widgets/form/custom_form_section.dart',
      'lib/src/widgets/form/custom_form_item_row.dart',
      'lib/src/widgets/form/custom_form_item_menu.dart',
      'lib/src/widgets/form/custom_form_item_prefix_widget.dart',
      'lib/src/widgets/form/custom_form_item_drop_down_menu.dart',
      'lib/src/widgets/form/custom_form_item_selector.dart',
      'lib/src/widgets/form/custom_form_item_switch.dart',
      'lib/src/widgets/form/custom_form_item_text_button.dart',
      'lib/src/widgets/form/custom_form_item_text_field.dart',
      'lib/src/widgets/form/custom_form_item_time.dart',
      'lib/src/widgets/form/custom_form_item_slider.dart',
      'lib/src/widgets/custom_dropdown_menu.dart',
      'lib/src/widgets/custom_check_box.dart',
    ];

    final existingFiles = removedPaths
        .where((path) => File(path).existsSync())
        .toList();
    expect(existingFiles, isEmpty);

    final barrel = File('lib/framework_core.dart').readAsStringSync();
    for (final path in removedPaths) {
      expect(barrel, isNot(contains(path.replaceFirst('lib/', ''))));
    }
  });
}
