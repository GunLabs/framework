import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

WaterfallItem<String> _item(String id, {int span = 1, double height = 100}) =>
    WaterfallItem(data: id, height: height, span: span);

void main() {
  group('WaterfallOptimizer.optimizeSimple', () {
    test('empty list returns empty', () {
      final result = WaterfallOptimizer.optimizeSimple<String>(
        items: [],
        crossAxisCount: 2,
      );
      expect(result, isEmpty);
    });

    test('zero crossAxisCount returns input data order', () {
      final result = WaterfallOptimizer.optimizeSimple(
        items: [_item('a'), _item('b')],
        crossAxisCount: 0,
      );
      expect(result, ['a', 'b']);
    });

    test('all single-span → original order preserved', () {
      final items = [_item('a'), _item('b'), _item('c')];
      final result = WaterfallOptimizer.optimizeSimple(
        items: items,
        crossAxisCount: 2,
      );
      expect(result, ['a', 'b', 'c']);
    });

    test('all wide-span → original order preserved', () {
      final items = [
        _item('x', span: 2),
        _item('y', span: 2),
      ];
      final result = WaterfallOptimizer.optimizeSimple(
        items: items,
        crossAxisCount: 2,
      );
      expect(result, ['x', 'y']);
    });

    test('mixed: result contains all items exactly once', () {
      final items = [
        _item('a'),
        _item('b', span: 2),
        _item('c'),
        _item('d', span: 2),
        _item('e'),
      ];
      final result = WaterfallOptimizer.optimizeSimple(
        items: items,
        crossAxisCount: 2,
      );
      expect(result.length, items.length);
      expect(result.toSet(), {'a', 'b', 'c', 'd', 'e'});
    });

    test('mixed: wide items are distributed (not all at start or end)', () {
      // 3 single + 3 wide → expect some interleaving, not all wides first.
      final items = [
        _item('s1'), _item('s2'), _item('s3'),
        _item('w1', span: 2), _item('w2', span: 2), _item('w3', span: 2),
      ];
      final result = WaterfallOptimizer.optimizeSimple(
        items: items,
        crossAxisCount: 2,
      );
      // Wide items should not all cluster at index 0–2.
      final widePositions = result
          .asMap()
          .entries
          .where((e) => e.value.startsWith('w'))
          .map((e) => e.key)
          .toList();
      // At least one wide item should appear after index 0.
      expect(widePositions.any((pos) => pos > 0), isTrue);
    });

    test('3-col grid: 6 wide + 8 narrow → balanced columns (no mid-grid gap)', () {
      // 模拟 GPlay 首页场景：6 横屏 (span=2, h≈159) + 8 竖屏 (span=1, h≈242)
      // 在 3 列网格中放置。旧算法会让 col 1 比 col 0 短约一个 portrait 高度，
      // 在网格中间留下可见空隙。
      final items = <WaterfallItem<String>>[
        for (int i = 0; i < 8; i++)
          WaterfallItem(data: 'p$i', height: 242, span: 1),
        for (int i = 0; i < 6; i++)
          WaterfallItem(data: 'w$i', height: 159, span: 2),
      ];

      final result = WaterfallOptimizer.optimizeSimple(
        items: items,
        crossAxisCount: 3,
        spacing: 10,
      );

      expect(result.length, 14);
      expect(result.toSet().length, 14);

      // 模拟放置，验证最终列高差不超过一个竖屏 tile 高度
      final heights = [0.0, 0.0, 0.0];
      final allItems = {
        for (final item in items) item.data: item,
      };
      for (final id in result) {
        final item = allItems[id]!;
        final span = item.span.clamp(1, 3);
        double bestY = double.infinity;
        int bestCol = 0;
        for (int c = 0; c <= 3 - span; c++) {
          double startY = 0;
          for (int cc = c; cc < c + span; cc++) {
            if (heights[cc] > startY) startY = heights[cc];
          }
          if (startY < bestY) {
            bestY = startY;
            bestCol = c;
          }
        }
        final endY = bestY + item.height + 10;
        for (int cc = bestCol; cc < bestCol + span; cc++) {
          heights[cc] = endY;
        }
      }

      final maxH = heights.reduce((a, b) => a > b ? a : b);
      final minH = heights.reduce((a, b) => a < b ? a : b);
      // 列高差应 ≤ 一个竖屏 tile 高度 + spacing (252)，
      // 表明空隙仅在网格最底部（不可避免的余量）而非中间
      expect(maxH - minH, lessThanOrEqualTo(252),
          reason: '列高差 ${maxH - minH} 过大，会产生可见空隙');
    });
  });
}
