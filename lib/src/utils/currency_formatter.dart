/// Number and currency formatting utilities.
abstract final class CurrencyFormatter {
  /// Formats [amount] in compact notation.
  ///
  /// Thresholds (applied to the absolute value):
  /// - ≥ 1 000 000 000 → `1.23B`
  /// - ≥ 1 000 000     → `1.23M`
  /// - ≥ 1 000         → `1.23k`
  /// - otherwise       → `1.23`
  ///
  /// Negative amounts preserve the sign: `formatCompact(-2500)` → `'-2.5k'`.
  static String formatCompact(double amount) {
    final bool negative = amount < 0;
    final double abs = amount.abs();
    String result;
    if (abs >= 1e9) {
      result = '${(abs / 1e9).toStringAsFixed(2)}B';
    } else if (abs >= 1e6) {
      result = '${(abs / 1e6).toStringAsFixed(2)}M';
    } else if (abs >= 1e3) {
      result = '${(abs / 1e3).toStringAsFixed(2)}k';
    } else {
      result = abs.toStringAsFixed(2);
    }
    return negative ? '-$result' : result;
  }

  /// Formats [amount] as a plain number with [decimal] places.
  ///
  /// When [trimTrailingZeros] is true (default), removes unnecessary trailing
  /// zeros (e.g. `1.50` → `1.5`, `2.00` → `2`).
  static String formatNumber(
    double amount, {
    int decimal = 2,
    bool trimTrailingZeros = true,
  }) {
    final fixed = amount.toStringAsFixed(decimal);
    if (!trimTrailingZeros) return fixed;

    final normalized = fixed.contains('.')
        ? fixed
            .replaceFirst(RegExp(r'\.0+$'), '')
            .replaceFirstMapped(RegExp(r'(\.\d*?)0+$'), (m) => m[1]!)
        : fixed;

    return normalized == '-0' ? '0' : normalized;
  }

  /// Formats [amount] as a currency string.
  ///
  /// - [symbol]  Currency symbol prepended after the sign (required).
  /// - [decimal] Decimal places (default 2).
  /// - [trimTrailingZeros] Strip trailing zeros (default true).
  /// - [positivePrefix] Prefix for positive amounts (default `''`).
  /// - [negativePrefix] Prefix for negative amounts (default `'-'`).
  ///
  /// The symbol belongs to the caller's display context, so this formatter
  /// deliberately has no default: a missing argument is a compile error
  /// instead of a silently wrong glyph.
  ///
  /// Example:
  /// ```dart
  /// CurrencyFormatter.formatCurrency(1234.5, symbol: '¥'); // '¥1234.5'
  /// CurrencyFormatter.formatCurrency(-99.0, symbol: '\$'); // '-\$99'
  /// ```
  static String formatCurrency(
    double amount, {
    required String symbol,
    int decimal = 2,
    bool trimTrailingZeros = true,
    String positivePrefix = '',
    String negativePrefix = '-',
  }) {
    final prefix = amount < 0 ? negativePrefix : positivePrefix;
    final formattedNumber = formatNumber(
      amount.abs(),
      decimal: decimal,
      trimTrailingZeros: trimTrailingZeros,
    );
    return '$prefix$symbol$formattedNumber';
  }
}
