import 'package:flutter_test/flutter_test.dart';
import 'package:framework/framework.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

void main() {
  test('availability timeout stays short and product query waits longer', () {
    expect(IapService.availabilityTimeout, const Duration(seconds: 10));
    expect(IapService.productQueryTimeout, const Duration(seconds: 25));
  });

  test('partial catalog keeps the products that were returned', () {
    final kept = ProductDetails(
      id: 'vip.monthly',
      title: 'Monthly',
      description: 'Monthly membership',
      price: r'$1.99',
      rawPrice: 1.99,
      currencyCode: 'USD',
    );

    final products = IapService.productsFromQueryResponse(
      ProductDetailsResponse(
        productDetails: [kept],
        notFoundIDs: const ['vip.yearly'],
      ),
    );

    expect(products, [kept]);
  });

  test('empty catalog throws instead of looking like a store outage', () {
    expect(
      () => IapService.productsFromQueryResponse(
        ProductDetailsResponse(
          productDetails: const [],
          notFoundIDs: const ['vip.monthly', 'vip.yearly'],
        ),
      ),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          contains('vip.monthly'),
        ),
      ),
    );
  });
}
