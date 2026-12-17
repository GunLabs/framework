/// Waterfall layout optimizer.
///
/// Reorders items to minimise blank areas in masonry / waterfall grids by
/// interleaving wide (span ≥ 2) and narrow (span = 1) items.
library;

/// A single item with height metadata for waterfall layout.
class WaterfallItem<T> {
  const WaterfallItem({
    required this.data,
    required this.height,
    this.span = 1,
  });

  final T data;
  final double height;

  /// Column span (1 = normal, 2+ = wide).
  final int span;
}

/// Optimises waterfall item ordering to reduce blank space.
class WaterfallOptimizer {
  /// Greedy column-height-aware interleaving.
  ///
  /// Simulates the waterfall column placement and, at each step, picks the
  /// next wide or narrow item that results in the most balanced column
  /// heights. This pushes unavoidable gaps to the bottom of the grid
  /// instead of leaving visible holes in the middle.
  static List<T> optimizeSimple<T>({
    required List<WaterfallItem<T>> items,
    required int crossAxisCount,
    double spacing = 0,
  }) {
    if (items.isEmpty || crossAxisCount <= 0) {
      return items.map((e) => e.data).toList();
    }

    final singleSpanItems = items.where((e) => e.span == 1).toList();
    final doubleSpanItems = items.where((e) => e.span >= 2).toList();

    if (singleSpanItems.isEmpty) {
      return doubleSpanItems.map((e) => e.data).toList();
    }
    if (doubleSpanItems.isEmpty) {
      return singleSpanItems.map((e) => e.data).toList();
    }

    final heights = List<double>.filled(crossAxisCount, 0.0);
    final result = <T>[];
    int si = 0;
    int di = 0;

    while (si < singleSpanItems.length || di < doubleSpanItems.length) {
      final bool canSingle = si < singleSpanItems.length;
      final bool canDouble = di < doubleSpanItems.length;

      if (canSingle && !canDouble) {
        _applyPlacement(heights, singleSpanItems[si], crossAxisCount, spacing);
        result.add(singleSpanItems[si++].data);
      } else if (!canSingle && canDouble) {
        _applyPlacement(heights, doubleSpanItems[di], crossAxisCount, spacing);
        result.add(doubleSpanItems[di++].data);
      } else {
        // 尝试两种选择，选列高差更小的
        final sHeights = List<double>.of(heights);
        _applyPlacement(sHeights, singleSpanItems[si], crossAxisCount, spacing);
        final sImbalance = _imbalance(sHeights);

        final dHeights = List<double>.of(heights);
        _applyPlacement(dHeights, doubleSpanItems[di], crossAxisCount, spacing);
        final dImbalance = _imbalance(dHeights);

        if (dImbalance <= sImbalance) {
          heights.setAll(0, dHeights);
          result.add(doubleSpanItems[di++].data);
        } else {
          heights.setAll(0, sHeights);
          result.add(singleSpanItems[si++].data);
        }
      }
    }

    return result;
  }

  /// 模拟瀑布流放置：将 [item] 放到最短的合法列组，更新 [heights]。
  static void _applyPlacement<T>(
    List<double> heights,
    WaterfallItem<T> item,
    int crossAxisCount,
    double spacing,
  ) {
    final int span = item.span.clamp(1, crossAxisCount);
    double bestStartY = double.infinity;
    int bestCol = 0;
    for (int col = 0; col <= crossAxisCount - span; col++) {
      double startY = 0;
      for (int c = col; c < col + span; c++) {
        if (heights[c] > startY) startY = heights[c];
      }
      if (startY < bestStartY) {
        bestStartY = startY;
        bestCol = col;
      }
    }
    final double endY = bestStartY + item.height + spacing;
    for (int c = bestCol; c < bestCol + span; c++) {
      heights[c] = endY;
    }
  }

  /// 列高差 = 最高列 - 最矮列。
  static double _imbalance(List<double> heights) {
    double max = 0, min = double.infinity;
    for (final double h in heights) {
      if (h > max) max = h;
      if (h < min) min = h;
    }
    return max - min;
  }
}
