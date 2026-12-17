import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework_core.dart';

void main() {
  group('CurrencyFormatter.formatCompact', () {
    test('values below 1k render as-is', () {
      expect(CurrencyFormatter.formatCompact(0), '0.00');
      expect(CurrencyFormatter.formatCompact(999.99), '999.99');
    });

    test('values ≥ 1k use k suffix', () {
      expect(CurrencyFormatter.formatCompact(1000), '1.00k');
      expect(CurrencyFormatter.formatCompact(1500), '1.50k');
      expect(CurrencyFormatter.formatCompact(999999), '1000.00k');
    });

    test('values ≥ 1M use M suffix', () {
      expect(CurrencyFormatter.formatCompact(1000000), '1.00M');
      expect(CurrencyFormatter.formatCompact(2500000), '2.50M');
    });

    test('values ≥ 1B use B suffix', () {
      expect(CurrencyFormatter.formatCompact(1000000000), '1.00B');
      expect(CurrencyFormatter.formatCompact(3750000000), '3.75B');
    });

    test('negative values preserve sign', () {
      expect(CurrencyFormatter.formatCompact(-500), '-500.00');
      expect(CurrencyFormatter.formatCompact(-2500), '-2.50k');
      expect(CurrencyFormatter.formatCompact(-1500000), '-1.50M');
      expect(CurrencyFormatter.formatCompact(-2000000000), '-2.00B');
    });
  });

  group('CurrencyFormatter.formatNumber', () {
    test('fixed decimal places', () {
      expect(CurrencyFormatter.formatNumber(1.5, decimal: 2), '1.5');
      expect(CurrencyFormatter.formatNumber(1.5, decimal: 4), '1.5');
    });

    test('trimTrailingZeros = false keeps all places', () {
      expect(CurrencyFormatter.formatNumber(1.5, decimal: 4, trimTrailingZeros: false), '1.5000');
    });

    test('negative zero normalised to zero', () {
      expect(CurrencyFormatter.formatNumber(-0.0), '0');
    });
  });

  group('CurrencyFormatter.formatCurrency', () {
    test('positive amount prepends symbol', () {
      expect(CurrencyFormatter.formatCurrency(1234.5, symbol: '¥'), '¥1234.5');
    });

    test('non-yuan symbol is honoured', () {
      expect(
        CurrencyFormatter.formatCurrency(1234.5, symbol: '\$', decimal: 0),
        '\$1235',
      );
    });

    test('negative shows sign before symbol', () {
      expect(CurrencyFormatter.formatCurrency(-99.0, symbol: r'$'), r'-$99');
    });

    test('custom positivePrefix', () {
      expect(CurrencyFormatter.formatCurrency(50.0, symbol: '¥', positivePrefix: '+'), '+¥50');
    });
  });
}
