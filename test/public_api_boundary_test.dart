import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final frameworkCore = File('lib/framework_core.dart');
  final allowlist = File('test/fixtures/framework_core_exports_allowlist.txt');

  List<String> frameworkCoreExports() {
    final source = frameworkCore.readAsStringSync();
    return RegExp(
      r"^export '([^']+)';$",
      multiLine: true,
    ).allMatches(source).map((match) => match.group(1)!).toList();
  }

  List<String> allowlistExports() => allowlist
      .readAsLinesSync()
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !line.startsWith('#'))
      .toList();

  test('framework_core exports match the public API allowlist', () {
    expect(
      allowlist.existsSync(),
      isTrue,
      reason: '新增或删除 framework_core.dart export 前，先更新并审查 public API allowlist。',
    );

    expect(frameworkCoreExports(), orderedEquals(allowlistExports()));
  });

  test('framework_core 不得重新导出已清退的视觉公共面', () {
    final exports = frameworkCoreExports();
    const blockedFragments = [
      'src/internal/design_shim.dart',
      'src/constants/design_tokens.dart',
      'src/constants/fx_spacing.dart',
      'src/constants/semantic_colors.dart',
      'src/theme/custom_extension_style.dart',
      'src/widgets/form/',
      'src/widgets/custom_dropdown_menu.dart',
      'src/widgets/custom_check_box.dart',
      'src/widgets/dialog/fx_search_dialog.dart',
      'src/pages/multi_selector_page.dart',
      'src/pages/single_selector_page.dart',
      'src/widgets/sheet/entity_modify_sheet.dart',
      'src/widgets/sheet/simple_grid_picker_sheet.dart',
      'src/widgets/sheet/custom_date_picker.dart',
      'src/widgets/custom_emoji_picker_sheet/',
      'src/widgets/custom_color_picker_sheet/',
      'src/widgets/sheet/custom_icon_with_color_sheet/',
      'src/widgets/custom_app_bar.dart',
      'src/widgets/custom_icon_button.dart',
      'src/widgets/fx_slidable.dart',
      'src/widgets/empty_state_widget.dart',
      'src/widgets/skeleton/shimmer_effect.dart',
      'src/widgets/fx_indexed_stack.dart',
      'src/widgets/layout/header_body_layout_delegate.dart',
    ];

    for (final blocked in blockedFragments) {
      expect(
        exports.where((path) => path.contains(blocked)),
        isEmpty,
        reason: '$blocked 已从 framework public API 清退，禁止回流。',
      );
    }
  });
}
